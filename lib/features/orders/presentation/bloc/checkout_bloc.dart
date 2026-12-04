import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/auth_domain.dart';
import '../../../cart/domain/cart_domain.dart';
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

final class CheckoutSubmitted extends CheckoutEvent {
  const CheckoutSubmitted({
    required this.user,
    required this.items,
    required this.shipping,
    required this.localeCode,
  });
  final AppUser user;
  final List<CartItem> items;
  final ShippingAddress shipping;
  final String localeCode;
  @override
  List<Object?> get props => [user, items, shipping];
}

// ---------- State ----------
enum CheckoutStatus { editing, submitting, success, failure }

class CheckoutState extends Equatable {
  const CheckoutState({
    this.status = CheckoutStatus.editing,
    this.savedAddress,
    this.orderId,
    this.failure,
  });

  final CheckoutStatus status;
  final ShippingAddress? savedAddress;
  final String? orderId;
  final Failure? failure;

  CheckoutState copyWith({
    CheckoutStatus? status,
    ShippingAddress? savedAddress,
    String? orderId,
    Failure? failure,
  }) =>
      CheckoutState(
        status: status ?? this.status,
        savedAddress: savedAddress ?? this.savedAddress,
        orderId: orderId ?? this.orderId,
        failure: failure,
      );

  @override
  List<Object?> get props => [status, savedAddress, orderId, failure];
}

// ---------- Bloc ----------
class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc(this._placeOrder, this._lastAddress) : super(const CheckoutState()) {
    on<CheckoutStarted>(_onStarted);
    on<CheckoutSubmitted>(_onSubmitted);
  }

  final PlaceCodOrder _placeOrder;
  final GetLastShippingAddress _lastAddress;

  Future<void> _onStarted(CheckoutStarted e, Emitter<CheckoutState> emit) async {
    final address = await _lastAddress(e.userId);
    if (address != null) emit(state.copyWith(savedAddress: address));
  }

  Future<void> _onSubmitted(CheckoutSubmitted e, Emitter<CheckoutState> emit) async {
    if (state.status == CheckoutStatus.submitting) return;
    emit(state.copyWith(status: CheckoutStatus.submitting));
    final r = await _placeOrder(
      user: e.user,
      items: e.items,
      shipping: e.shipping,
      localeCode: e.localeCode,
    );
    r.when(
      ok: (id) => emit(state.copyWith(status: CheckoutStatus.success, orderId: id)),
      err: (f) => emit(state.copyWith(status: CheckoutStatus.failure, failure: f)),
    );
  }
}
