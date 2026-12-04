import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/auth_domain.dart';
import '../../../cart/domain/cart_domain.dart';
import '../../../vouchers/domain/voucher.dart';
import '../../domain/order_domain.dart';

// ---------- Events ----------
sealed class CheckoutEvent extends Equatable {
  const CheckoutEvent();
  @override
  List<Object?> get props => [];
}

final class CheckoutStarted extends CheckoutEvent {
  const CheckoutStarted(this.userId);
  final String userId;
  @override
  List<Object?> get props => [userId];
}

final class CheckoutVoucherApplied extends CheckoutEvent {
  const CheckoutVoucherApplied({required this.code, required this.userId, required this.subtotal});
  final String code;
  final String userId;
  final double subtotal;
  @override
  List<Object?> get props => [code, userId, subtotal];
}

final class CheckoutVoucherRemoved extends CheckoutEvent {
  const CheckoutVoucherRemoved();
}

final class CheckoutSubmitted extends CheckoutEvent {
  const CheckoutSubmitted({
    required this.user,
    required this.items,
    required this.shipping,
    required this.localeCode,
    this.rules = const PricingRules(),
  });
  final AppUser user;
  final List<CartItem> items;
  final ShippingAddress shipping;
  final String localeCode;
  final PricingRules rules;
  @override
  List<Object?> get props => [user, items, shipping, rules];
}

// ---------- State ----------
enum CheckoutStatus { editing, submitting, success, failure }

class CheckoutState extends Equatable {
  const CheckoutState({
    this.status = CheckoutStatus.editing,
    this.savedAddress,
    this.orderId,
    this.failure,
    this.voucher,
    this.voucherChecking = false,
    this.voucherFailure,
  });

  final CheckoutStatus status;
  final ShippingAddress? savedAddress;
  final String? orderId;
  final Failure? failure;

  /// Applied voucher (validated against the subtotal when it was applied).
  final Voucher? voucher;
  final bool voucherChecking;
  final Failure? voucherFailure;

  /// Discount for the current cart; 0 if the cart dropped under the minimum.
  double discountFor(double subtotal, double delivery) =>
      voucher?.discountFor(subtotal: subtotal, delivery: delivery) ?? 0;

  CheckoutState copyWith({
    CheckoutStatus? status,
    ShippingAddress? savedAddress,
    String? orderId,
    Failure? failure,
    Voucher? Function()? voucher,
    bool? voucherChecking,
    Failure? Function()? voucherFailure,
  }) =>
      CheckoutState(
        status: status ?? this.status,
        savedAddress: savedAddress ?? this.savedAddress,
        orderId: orderId ?? this.orderId,
        failure: failure,
        voucher: voucher != null ? voucher() : this.voucher,
        voucherChecking: voucherChecking ?? this.voucherChecking,
        voucherFailure: voucherFailure != null ? voucherFailure() : this.voucherFailure,
      );

  @override
  List<Object?> get props =>
      [status, savedAddress, orderId, failure, voucher, voucherChecking, voucherFailure];
}

// ---------- Bloc ----------
class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc(this._placeOrder, this._lastAddress, this._vouchers) : super(const CheckoutState()) {
    on<CheckoutStarted>(_onStarted);
    on<CheckoutVoucherApplied>(_onVoucherApplied);
    on<CheckoutVoucherRemoved>(
      (_, emit) => emit(state.copyWith(voucher: () => null, voucherFailure: () => null)),
    );
    on<CheckoutSubmitted>(_onSubmitted);
  }

  final PlaceCodOrder _placeOrder;
  final GetLastShippingAddress _lastAddress;
  final VoucherRepository _vouchers;

  Future<void> _onStarted(CheckoutStarted e, Emitter<CheckoutState> emit) async {
    final address = await _lastAddress(e.userId);
    if (address != null) emit(state.copyWith(savedAddress: address));
  }

  Future<void> _onVoucherApplied(CheckoutVoucherApplied e, Emitter<CheckoutState> emit) async {
    if (state.voucherChecking) return;
    emit(state.copyWith(voucherChecking: true, voucherFailure: () => null));
    final r = await _vouchers.redeemable(code: e.code, userId: e.userId, subtotal: e.subtotal);
    r.when(
      ok: (v) => emit(state.copyWith(voucher: () => v, voucherChecking: false)),
      err: (f) => emit(state.copyWith(voucher: () => null, voucherChecking: false, voucherFailure: () => f)),
    );
  }

  Future<void> _onSubmitted(CheckoutSubmitted e, Emitter<CheckoutState> emit) async {
    if (state.status == CheckoutStatus.submitting) return;
    emit(state.copyWith(status: CheckoutStatus.submitting));
    // Drop a voucher whose minimum the cart no longer meets.
    final subtotal = CartPricing.subtotal(e.items);
    final voucher = state.voucher?.validate(subtotal: subtotal) == null ? state.voucher : null;
    final r = await _placeOrder(
      user: e.user,
      items: e.items,
      shipping: e.shipping,
      localeCode: e.localeCode,
      rules: e.rules,
      voucher: voucher,
    );
    r.when(
      ok: (id) => emit(state.copyWith(status: CheckoutStatus.success, orderId: id)),
      err: (f) => emit(state.copyWith(status: CheckoutStatus.failure, failure: f)),
    );
  }
}
