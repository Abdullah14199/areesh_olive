import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../../core/error/failures.dart';
import '../../auth/domain/auth_domain.dart';
import '../../cart/domain/cart_domain.dart';
import '../../vouchers/domain/voucher.dart';
import '../domain/order_domain.dart';
import 'order_mapper.dart';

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
    PricingRules rules = const PricingRules(),
    Voucher? voucher,
  }) {
    final db = _db;
    if (db == null) return Future.value(const Err(_notConfigured));
    return guard(() async {
      final orderRef = db.collection('orders').doc();
      final lines = items.map(OrderLine.fromCart).toList();
      final shippingJson = OrderMapper.shippingToJson(shipping);
      final subtotal = CartPricing.subtotal(items);
      final delivery = CartPricing.delivery(items, rules);
      final discount = voucher?.discountFor(subtotal: subtotal, delivery: delivery) ?? 0;

      final batch = db.batch()
        ..set(orderRef, {
          'userId': user.uid,
          'userEmail': user.email,
          'lines': lines.map(OrderMapper.lineToJson).toList(),
          'itemCount': lines.fold<int>(0, (s, l) => s + l.quantity),
          'subtotal': subtotal,
          'deliveryFee': delivery,
          'discount': discount,
          if (voucher != null) 'voucherCode': voucher.code,
          'total': CartPricing.total(items, rules, discount),
          'currency': 'EGP',
          'paymentMethod': 'cod',
          'status': 'pending',
          'statusHistory': [
            {'status': 'pending', 'at': Timestamp.now()},
          ],
          'shipping': shippingJson,
          'locale': localeCode,
          'createdAt': FieldValue.serverTimestamp(),
        })
        ..set(
          db.collection('users').doc(user.uid),
          {
            'shipping': shippingJson,
            'phone': shipping.phone,
            'name': shipping.fullName,
            'email': user.email,
          },
          SetOptions(merge: true),
        );

      if (voucher != null) {
        final voucherRef = db.collection('vouchers').doc(voucher.code);
        // Once-per-customer codes are keyed by the customer so a second use
        // is rejected by the security rules; others are keyed by order.
        final redemptionId = voucher.oncePerCustomer ? user.uid : orderRef.id;
        batch
          ..update(voucherRef, {'usedCount': FieldValue.increment(1)})
          ..set(voucherRef.collection('redemptions').doc(redemptionId), {
            'userId': user.uid,
            'orderId': orderRef.id,
            'email': user.email,
            'name': shipping.fullName,
            'discount': discount,
            'at': FieldValue.serverTimestamp(),
          });
      }

      await batch.commit();
      return orderRef.id;
    }, map: (e) {
      if (e is FirebaseException && e.code == 'unavailable') return Failure.network;
      if (e is FirebaseException && e.code == 'permission-denied' && voucher != null) {
        return const Failure('voucher-used');
      }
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
        .map((s) => s.docs.map((d) => OrderMapper.fromJson(d.id, d.data())).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  @override
  Future<ShippingAddress?> lastShippingAddress(String userId) async {
    final db = _db;
    if (db == null) return null;
    try {
      final doc = await db.collection('users').doc(userId).get();
      final s = doc.data()?['shipping'];
      return s is Map<String, dynamic> ? OrderMapper.shippingFromJson(s) : null;
    } catch (_) {
      return null;
    }
  }
}
