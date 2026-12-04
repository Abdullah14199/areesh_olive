import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/voucher.dart';

abstract final class VoucherMapper {
  static Voucher fromJson(String code, Map<String, dynamic> j) => Voucher(
        code: code,
        type: VoucherType.values.firstWhere(
          (t) => t.name == j['type'],
          orElse: () => VoucherType.percent,
        ),
        value: (j['value'] as num? ?? 0).toDouble(),
        minSubtotal: (j['minSubtotal'] as num? ?? 0).toDouble(),
        maxDiscount: (j['maxDiscount'] as num? ?? 0).toDouble(),
        maxUses: (j['maxUses'] as num? ?? 0).toInt(),
        usedCount: (j['usedCount'] as num? ?? 0).toInt(),
        oncePerCustomer: j['oncePerCustomer'] as bool? ?? true,
        active: j['active'] as bool? ?? true,
        expiresAt: (j['expiresAt'] as Timestamp?)?.toDate(),
        createdAt: (j['createdAt'] as Timestamp?)?.toDate(),
      );

  /// Fields the owner edits. `usedCount` is only ever incremented by orders.
  static Map<String, dynamic> toJson(Voucher v) => {
        'type': v.type.name,
        'value': v.value,
        'minSubtotal': v.minSubtotal,
        'maxDiscount': v.maxDiscount,
        'maxUses': v.maxUses,
        'oncePerCustomer': v.oncePerCustomer,
        'active': v.active,
        'expiresAt': v.expiresAt == null ? null : Timestamp.fromDate(v.expiresAt!),
      };

  static VoucherRedemption redemptionFromJson(Map<String, dynamic> j) => VoucherRedemption(
        userId: (j['userId'] ?? '') as String,
        orderId: (j['orderId'] ?? '') as String,
        discount: (j['discount'] as num? ?? 0).toDouble(),
        email: (j['email'] ?? '') as String,
        name: (j['name'] ?? '') as String,
        at: (j['at'] as Timestamp?)?.toDate(),
      );
}
