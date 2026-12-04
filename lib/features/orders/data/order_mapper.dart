import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../../core/localization/localized_text.dart';
import '../domain/order_domain.dart';

/// Firestore `orders/{id}` ⇄ [Order]. Shared by the store and the dashboard.
abstract final class OrderMapper {
  static Map<String, dynamic> shippingToJson(ShippingAddress s) => {
        'fullName': s.fullName,
        'phone': s.phone,
        'city': s.city,
        'address': s.address,
        'notes': s.notes,
      };

  static ShippingAddress shippingFromJson(Map<String, dynamic> j) => ShippingAddress(
        fullName: (j['fullName'] ?? '') as String,
        phone: (j['phone'] ?? '') as String,
        city: (j['city'] ?? '') as String,
        address: (j['address'] ?? '') as String,
        notes: (j['notes'] ?? '') as String,
      );

  static Map<String, dynamic> lineToJson(OrderLine l) => {
        'productId': l.productId,
        'name': l.name.toJson(),
        'unitPrice': l.unitPrice,
        'quantity': l.quantity,
        'volumeMl': l.volumeMl,
        'lineTotal': l.lineTotal,
      };

  static OrderStatus statusFrom(Object? s) => OrderStatus.values.firstWhere(
        (v) => v.name == s,
        orElse: () => OrderStatus.pending,
      );

  static Order fromJson(String id, Map<String, dynamic> j) {
    // createdAt is null in the local snapshot until the server confirms.
    final createdAt = (j['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    return Order(
      id: id,
      userId: (j['userId'] ?? '') as String,
      userEmail: (j['userEmail'] ?? '') as String,
      lines: (j['lines'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map((l) => OrderLine(
                productId: (l['productId'] ?? '') as String,
                name: LocalizedText.fromJson(l['name']),
                unitPrice: (l['unitPrice'] as num? ?? 0).toDouble(),
                quantity: (l['quantity'] as num? ?? 0).toInt(),
                volumeMl: (l['volumeMl'] as num? ?? 0).toInt(),
              ))
          .toList(),
      subtotal: (j['subtotal'] as num? ?? 0).toDouble(),
      deliveryFee: (j['deliveryFee'] as num? ?? 0).toDouble(),
      discount: (j['discount'] as num? ?? 0).toDouble(),
      voucherCode: j['voucherCode'] as String?,
      total: (j['total'] as num? ?? 0).toDouble(),
      status: statusFrom(j['status']),
      statusHistory: (j['statusHistory'] as List? ?? const [])
          .whereType<Map>()
          .map((h) => OrderStatusChange(
                statusFrom(h['status']),
                (h['at'] as Timestamp?)?.toDate() ?? createdAt,
              ))
          .toList(),
      shipping: shippingFromJson((j['shipping'] as Map?)?.cast<String, dynamic>() ?? const {}),
      createdAt: createdAt,
    );
  }
}
