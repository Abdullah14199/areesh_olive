import 'package:areesh_olive/core/localization/localized_text.dart';
import 'package:areesh_olive/features/admin/domain/admin_domain.dart';
import 'package:areesh_olive/features/admin/domain/sales_analytics.dart';
import 'package:areesh_olive/features/cart/domain/cart_domain.dart';
import 'package:areesh_olive/features/orders/domain/order_domain.dart';
import 'package:areesh_olive/features/products/data/datasources/product_local_data_source.dart';
import 'package:areesh_olive/features/vouchers/domain/voucher.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 4, 12);

Order _order(
  String id, {
  required String user,
  required List<(String, int, double)> lines,
  int daysAgo = 0,
  OrderStatus status = OrderStatus.delivered,
  double delivery = 60,
  double discount = 0,
  String? voucher,
  String name = 'Customer',
}) {
  final ls = [
    for (final (pid, q, price) in lines)
      OrderLine(productId: pid, name: LocalizedText(pid, pid), unitPrice: price, quantity: q, volumeMl: 500),
  ];
  final subtotal = ls.fold<double>(0, (s, l) => s + l.lineTotal);
  return Order(
    id: id,
    userId: user,
    lines: ls,
    subtotal: subtotal,
    deliveryFee: delivery,
    discount: discount,
    voucherCode: voucher,
    total: subtotal + delivery - discount,
    status: status,
    shipping: ShippingAddress(fullName: name, phone: '01000000000', city: 'Al-Arish', address: 'x'),
    createdAt: _now.subtract(Duration(days: daysAgo)),
  );
}

void main() {
  group('Voucher', () {
    test('percent discount respects cap and minimum', () {
      const v = Voucher(code: 'TEN', type: VoucherType.percent, value: 10, minSubtotal: 300, maxDiscount: 50);
      expect(v.discountFor(subtotal: 200, delivery: 60), 0); // under minimum
      expect(v.discountFor(subtotal: 400, delivery: 60), 40);
      expect(v.discountFor(subtotal: 900, delivery: 60), 50); // capped
      expect(v.validate(subtotal: 200)?.code, 'voucher-min-order');
      expect(v.validate(subtotal: 400), isNull);
    });

    test('fixed discount never exceeds the subtotal; free delivery = delivery fee', () {
      const fixed = Voucher(code: 'F', type: VoucherType.fixed, value: 500);
      expect(fixed.discountFor(subtotal: 300, delivery: 60), 300);
      const ship = Voucher(code: 'S', type: VoucherType.freeDelivery, value: 0);
      expect(ship.discountFor(subtotal: 300, delivery: 60), 60);
      expect(ship.discountFor(subtotal: 1200, delivery: 0), 0);
    });

    test('inactive, expired and used-up codes are rejected', () {
      expect(const Voucher(code: 'A', type: VoucherType.fixed, value: 1, active: false).validate(subtotal: 1)?.code,
          'voucher-inactive');
      expect(Voucher(code: 'B', type: VoucherType.fixed, value: 1, expiresAt: DateTime(2020)).validate(subtotal: 1)?.code,
          'voucher-expired');
      expect(const Voucher(code: 'C', type: VoucherType.fixed, value: 1, maxUses: 2, usedCount: 2).validate(subtotal: 1)?.code,
          'voucher-exhausted');
      expect(Voucher.normalize(' welcome 10 '), 'WELCOME10');
    });
  });

  group('Store pricing', () {
    final evoo = ProductLocalDataSource.products.first; // 420 EGP
    test('owner delivery fee and threshold are applied', () {
      final items = [CartItem(product: evoo, quantity: 1)];
      const rules = PricingRules(deliveryFee: 45, freeDeliveryThreshold: 400);
      expect(CartPricing.delivery(items, rules), 0);
      const noFree = PricingRules(deliveryFee: 45, freeDeliveryThreshold: 0);
      expect(CartPricing.delivery(items, noFree), 45);
      expect(CartPricing.total(items, noFree, 100), 420 + 45 - 100);
    });
  });

  group('SalesAnalytics', () {
    final orders = [
      _order('o1', user: 'amal', name: 'Amal', lines: [('evoo', 2, 400)], daysAgo: 1),
      _order('o2', user: 'amal', name: 'Amal', lines: [('evoo', 1, 400), ('early', 1, 600)], daysAgo: 3,
          discount: 100, voucher: 'WELCOME'),
      _order('o3', user: 'omar', name: 'Omar', lines: [('early', 1, 600)], daysAgo: 5, status: OrderStatus.pending),
      _order('o4', user: 'sara', name: 'Sara', lines: [('evoo', 5, 400)], daysAgo: 2, status: OrderStatus.cancelled),
      _order('old', user: 'omar', name: 'Omar', lines: [('evoo', 1, 400)], daysAgo: 40),
    ];

    test('totals exclude cancelled orders and respect the range', () {
      final a = SalesAnalytics.compute(orders, range: AnalyticsRange.days30, now: _now);
      // o1 860 + o2 960 + o3 660 = 2480
      expect(a.revenue, 860 + 960 + 660);
      expect(a.orders, 3);
      expect(a.cancelled, 1);
      expect(a.itemsSold, 2 + 2 + 1);
      expect(a.discounts, 100);
      expect(a.pendingOrders, 1);
      expect(a.chart.length, 30);
      expect(a.chart.fold<double>(0, (s, p) => s + p.revenue), a.revenue);
      expect(a.previousRevenue, 460); // "old" order, 31–60 days ago
    });

    test('ranks best-selling products and top customers', () {
      final a = SalesAnalytics.compute(orders, range: AnalyticsRange.all, now: _now);
      expect(a.topProducts.first.productId, 'evoo');
      expect(a.topProducts.first.quantity, 2 + 1 + 1);
      expect(a.topCustomers.first.userId, 'amal');
      expect(a.topCustomers.first.orders, 2);
      expect(a.topCustomers.first.spent, 860 + 960);
      expect(a.repeatCustomers, 2); // amal and omar
      expect(a.vouchers.single.code, 'WELCOME');
      expect(a.vouchers.single.uses, 1);
      expect(a.chartByMonth, isTrue);
    });

    test('order flow moves one step at a time', () {
      expect(nextStatus(OrderStatus.pending), OrderStatus.confirmed);
      expect(nextStatus(OrderStatus.shipped), OrderStatus.delivered);
      expect(nextStatus(OrderStatus.delivered), isNull);
      expect(nextStatus(OrderStatus.cancelled), isNull);
    });
  });
}
