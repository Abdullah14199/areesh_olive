import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';

enum VoucherType { percent, fixed, freeDelivery }

/// A discount code the owner creates in the dashboard (`vouchers/{CODE}`).
class Voucher extends Equatable {
  const Voucher({
    required this.code,
    required this.type,
    required this.value,
    this.minSubtotal = 0,
    this.maxDiscount = 0,
    this.maxUses = 0,
    this.usedCount = 0,
    this.oncePerCustomer = true,
    this.active = true,
    this.expiresAt,
    this.createdAt,
  });

  /// Upper-case code customers type, also the document id.
  final String code;
  final VoucherType type;

  /// Percent (1–100) for [VoucherType.percent], EGP for [VoucherType.fixed].
  final double value;

  /// Minimum cart subtotal for the code to apply. 0 = no minimum.
  final double minSubtotal;

  /// Cap for percentage discounts in EGP. 0 = no cap.
  final double maxDiscount;

  /// Total redemptions allowed across all customers. 0 = unlimited.
  final int maxUses;
  final int usedCount;
  final bool oncePerCustomer;
  final bool active;
  final DateTime? expiresAt;
  final DateTime? createdAt;

  static String normalize(String code) => code.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  bool get isExhausted => maxUses > 0 && usedCount >= maxUses;
  bool get isUsable => active && !isExpired && !isExhausted;

  /// Discount in EGP for a cart. Never more than the subtotal (or the
  /// delivery fee for free-delivery codes).
  double discountFor({required double subtotal, required double delivery}) {
    if (subtotal < minSubtotal) return 0;
    final raw = switch (type) {
      VoucherType.percent => subtotal * value.clamp(0, 100) / 100,
      VoucherType.fixed => value,
      VoucherType.freeDelivery => delivery,
    };
    final capped = (type == VoucherType.percent && maxDiscount > 0) ? raw.clamp(0, maxDiscount) : raw;
    final ceiling = type == VoucherType.freeDelivery ? delivery : subtotal;
    return capped.clamp(0, ceiling).roundToDouble();
  }

  /// Checks everything that can be known before the order is placed.
  /// Failure codes are translated in the UI.
  Failure? validate({required double subtotal}) {
    if (!active) return const Failure('voucher-inactive');
    if (isExpired) return const Failure('voucher-expired');
    if (isExhausted) return const Failure('voucher-exhausted');
    if (subtotal < minSubtotal) return Failure('voucher-min-order', minSubtotal.toStringAsFixed(0));
    return null;
  }

  Voucher copyWith({
    String? code,
    VoucherType? type,
    double? value,
    double? minSubtotal,
    double? maxDiscount,
    int? maxUses,
    bool? oncePerCustomer,
    bool? active,
    DateTime? Function()? expiresAt,
  }) =>
      Voucher(
        code: code ?? this.code,
        type: type ?? this.type,
        value: value ?? this.value,
        minSubtotal: minSubtotal ?? this.minSubtotal,
        maxDiscount: maxDiscount ?? this.maxDiscount,
        maxUses: maxUses ?? this.maxUses,
        usedCount: usedCount,
        oncePerCustomer: oncePerCustomer ?? this.oncePerCustomer,
        active: active ?? this.active,
        expiresAt: expiresAt != null ? expiresAt() : this.expiresAt,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props =>
      [code, type, value, minSubtotal, maxDiscount, maxUses, usedCount, oncePerCustomer, active, expiresAt];
}

/// One use of a voucher by a customer (`vouchers/{CODE}/redemptions/{id}`).
class VoucherRedemption extends Equatable {
  const VoucherRedemption({
    required this.userId,
    required this.orderId,
    required this.discount,
    this.email = '',
    this.name = '',
    this.at,
  });

  final String userId;
  final String orderId;
  final double discount;
  final String email;
  final String name;
  final DateTime? at;

  @override
  List<Object?> get props => [userId, orderId];
}

abstract interface class VoucherRepository {
  /// Looks up a code for [userId] and checks it can be used right now.
  Future<Result<Voucher>> redeemable({
    required String code,
    required String userId,
    required double subtotal,
  });
}
