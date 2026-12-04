import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../../core/error/failures.dart';
import '../../../core/localization/localized_text.dart';
import '../../auth/domain/auth_domain.dart';
import '../../cart/domain/cart_domain.dart';
import '../domain/order_domain.dart';

class FirestoreOrderRepository implements OrderRepository {
  FirestoreOrderRepository(this._db);
  final FirebaseFirestore? _db;

  static const _notConfigured = Failure('firebase-not-configured');

  @override
  Future<Result<String>> placeOrder({
    required AppUser user,
    required List<CartItem> items,
    required ShippingAddress shipping,
    required String localeCode,
  }) {
    final db = _db;
    if (db == null) return Future.value(const Err(_notConfigured));
    return guard(() async {
      final orderRef = db.collection('orders').doc();
      final lines = items.map(OrderLine.fromCart).toList();
      final shippingJson = _shippingToJson(shipping);
      final batch = db.batch()
        ..set(orderRef, {
          'userId': user.uid,
          'userEmail': user.email,
          'lines': lines
              .map((l) => {
                    'productId': l.productId,
                    'name': l.name.toJson(),
                    'unitPrice': l.unitPrice,
                    'quantity': l.quantity,
                    'volumeMl': l.volumeMl,
                    'lineTotal': l.lineTotal,
                  })
              .toList(),
          'itemCount': lines.fold<int>(0, (s, l) => s + l.quantity),
          'subtotal': CartPricing.subtotal(items),
          'deliveryFee': CartPricing.delivery(items),
          'total': CartPricing.total(items),
          'currency': 'EGP',
          'paymentMethod': 'cod',
          'status': 'pending',
          'shipping': shippingJson,
          'locale': localeCode,
          'createdAt': FieldValue.serverTimestamp(),
        })
        ..set(
          db.collection('users').doc(user.uid),
          {'shipping': shippingJson, 'phone': shipping.phone},
          SetOptions(merge: true),
        );
      await batch.commit();
      return orderRef.id;
    }, map: (e) {
      if (e is FirebaseException && e.code == 'unavailable') return Failure.network;
      return Failure('unknown', e.toString());
    });
  }

  @override
  Stream<List<Order>> watchOrders(String userId) {
    final db = _db;
    if (db == null) return Stream.value(const []);
    // Sorted on the client so no composite index is required.
    return db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((s) => s.docs.map((d) => _orderFromJson(d.id, d.data())).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  @override
  Future<ShippingAddress?> lastShippingAddress(String userId) async {
    final db = _db;
    if (db == null) return null;
    try {
      final doc = await db.collection('users').doc(userId).get();
      final s = doc.data()?['shipping'];
      return s is Map<String, dynamic> ? _shippingFromJson(s) : null;
    } catch (_) {
      return null;
    }
  }

  // ---------- mapping ----------
  static Map<String, dynamic> _shippingToJson(ShippingAddress s) => {
        'fullName': s.fullName,
        'phone': s.phone,
        'city': s.city,
        'address': s.address,
        'notes': s.notes,
      };

  static ShippingAddress _shippingFromJson(Map<String, dynamic> j) => ShippingAddress(
        fullName: (j['fullName'] ?? '') as String,
        phone: (j['phone'] ?? '') as String,
        city: (j['city'] ?? '') as String,
        address: (j['address'] ?? '') as String,
        notes: (j['notes'] ?? '') as String,
      );

  static Order _orderFromJson(String id, Map<String, dynamic> j) => Order(
        id: id,
        userId: j['userId'] as String,
        lines: (j['lines'] as List? ?? const [])
            .cast<Map<String, dynamic>>()
            .map((l) => OrderLine(
                  productId: l['productId'] as String,
                  name: LocalizedText.fromJson(l['name']),
                  unitPrice: (l['unitPrice'] as num).toDouble(),
                  quantity: (l['quantity'] as num).toInt(),
                  volumeMl: (l['volumeMl'] as num? ?? 0).toInt(),
                ))
            .toList(),
        subtotal: (j['subtotal'] as num? ?? 0).toDouble(),
        deliveryFee: (j['deliveryFee'] as num? ?? 0).toDouble(),
        total: (j['total'] as num? ?? 0).toDouble(),
        status: OrderStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => OrderStatus.pending,
        ),
        shipping: _shippingFromJson(
          (j['shipping'] as Map?)?.cast<String, dynamic>() ?? const {},
        ),
        // createdAt is null in the local snapshot until the server confirms.
        createdAt: (j['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}
