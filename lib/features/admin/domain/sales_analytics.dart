import 'package:equatable/equatable.dart';

import '../../../core/localization/localized_text.dart';
import '../../orders/domain/order_domain.dart';
import 'admin_domain.dart';

enum AnalyticsRange { days7, days30, days90, year, all }

extension AnalyticsRangeX on AnalyticsRange {
  int? get days => switch (this) {
        AnalyticsRange.days7 => 7,
        AnalyticsRange.days30 => 30,
        AnalyticsRange.days90 => 90,
        AnalyticsRange.year => 365,
        AnalyticsRange.all => null,
      };
}

class ProductStat extends Equatable {
  const ProductStat({required this.productId, required this.name, required this.quantity, required this.revenue, required this.orders});
  final String productId;
  final LocalizedText name;
  final int quantity;
  final double revenue;
  final int orders;
  @override
  List<Object?> get props => [productId, quantity, revenue, orders];
}

class CustomerStat extends Equatable {
  const CustomerStat({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.orders,
    required this.spent,
    required this.itemsBought,
    required this.firstOrder,
    required this.lastOrder,
  });
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String city;
  final int orders;
  final double spent;
  final int itemsBought;
  final DateTime firstOrder;
  final DateTime lastOrder;

  double get averageOrder => orders == 0 ? 0 : spent / orders;

  @override
  List<Object?> get props => [userId, orders, spent];
}

class VoucherStat extends Equatable {
  const VoucherStat({required this.code, required this.uses, required this.discount, required this.revenue});
  final String code;
  final int uses;
  final double discount;
  final double revenue;
  @override
  List<Object?> get props => [code, uses, discount, revenue];
}

/// One bar of the revenue chart (a day, or a month for long ranges).
class RevenuePoint extends Equatable {
  const RevenuePoint({required this.start, required this.revenue, required this.orders});
  final DateTime start;
  final double revenue;
  final int orders;
  @override
  List<Object?> get props => [start, revenue, orders];
}

/// Sales figures for the dashboard, computed from the orders list.
/// Cancelled orders are excluded from revenue, items and rankings.
class SalesAnalytics extends Equatable {
  const SalesAnalytics({
    required this.revenue,
    required this.orders,
    required this.cancelled,
    required this.itemsSold,
    required this.discounts,
    required this.deliveryFees,
    required this.customers,
    required this.repeatCustomers,
    required this.byStatus,
    required this.chart,
    required this.chartByMonth,
    required this.topProducts,
    required this.topCustomers,
    required this.vouchers,
    required this.previousRevenue,
  });

  final double revenue;
  final int orders;
  final int cancelled;
  final int itemsSold;
  final double discounts;
  final double deliveryFees;
  final int customers;
  final int repeatCustomers;
  final Map<OrderStatus, int> byStatus;
  final List<RevenuePoint> chart;
  final bool chartByMonth;
  final List<ProductStat> topProducts;
  final List<CustomerStat> topCustomers;
  final List<VoucherStat> vouchers;

  /// Revenue of the same-length period just before this one (null for "all").
  final double? previousRevenue;

  double get averageOrder => orders == 0 ? 0 : revenue / orders;

  /// Growth vs the previous period, e.g. 0.25 = +25%. Null when unknown.
  double? get growth {
    final prev = previousRevenue;
    if (prev == null || prev == 0) return null;
    return (revenue - prev) / prev;
  }

  int get pendingOrders => byStatus[OrderStatus.pending] ?? 0;

  static SalesAnalytics compute(
    List<Order> all, {
    AnalyticsRange range = AnalyticsRange.days30,
    List<CustomerProfile> profiles = const [],
    DateTime? now,
  }) {
    final today = _day(now ?? DateTime.now());
    final days = range.days;
    final from = days == null ? null : today.subtract(Duration(days: days - 1));
    final inRange = from == null ? all : all.where((o) => !o.createdAt.isBefore(from)).toList();
    final sales = inRange.where((o) => o.countsAsSale).toList();

    // ---- totals ----
    var revenue = 0.0, discounts = 0.0, delivery = 0.0;
    var items = 0;
    for (final o in sales) {
      revenue += o.total;
      discounts += o.discount;
      delivery += o.deliveryFee;
      items += o.itemCount;
    }
    final byStatus = {for (final s in OrderStatus.values) s: 0};
    for (final o in inRange) {
      byStatus[o.status] = byStatus[o.status]! + 1;
    }

    double? previous;
    if (from != null) {
      final prevFrom = from.subtract(Duration(days: days!));
      previous = all
          .where((o) => o.countsAsSale && !o.createdAt.isBefore(prevFrom) && o.createdAt.isBefore(from))
          .fold<double>(0, (s, o) => s + o.total);
    }

    // ---- chart ----
    final byMonth = days == null || days > 90;
    final buckets = <DateTime, (double, int)>{};
    DateTime bucketOf(DateTime d) => byMonth ? DateTime(d.year, d.month) : _day(d);
    final chartStart = from ??
        (sales.isEmpty
            ? DateTime(today.year, today.month)
            : sales.map((o) => o.createdAt).reduce((a, b) => a.isBefore(b) ? a : b));
    // Pre-fill every bucket so the chart has no gaps.
    var cursor = bucketOf(chartStart);
    final end = bucketOf(today);
    while (!cursor.isAfter(end)) {
      buckets[cursor] = (0, 0);
      cursor = byMonth ? DateTime(cursor.year, cursor.month + 1) : DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    for (final o in sales) {
      final k = bucketOf(o.createdAt);
      final (r, n) = buckets[k] ?? (0, 0);
      buckets[k] = (r + o.total, n + 1);
    }
    final chart = buckets.entries
        .map((e) => RevenuePoint(start: e.key, revenue: e.value.$1, orders: e.value.$2))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    // ---- products ----
    final prod = <String, _ProductAcc>{};
    for (final o in sales) {
      for (final l in o.lines) {
        final acc = prod.putIfAbsent(l.productId, () => _ProductAcc(l.name));
        acc
          ..qty += l.quantity
          ..revenue += l.lineTotal
          ..orders += 1;
      }
    }
    final topProducts = prod.entries
        .map((e) => ProductStat(
              productId: e.key,
              name: e.value.name,
              quantity: e.value.qty,
              revenue: e.value.revenue,
              orders: e.value.orders,
            ))
        .toList()
      ..sort((a, b) => b.quantity != a.quantity ? b.quantity.compareTo(a.quantity) : b.revenue.compareTo(a.revenue));

    // ---- customers ----
    final topCustomers = customerStats(sales, profiles: profiles);
    final repeat = topCustomers.where((c) => c.orders > 1).length;

    // ---- vouchers ----
    final vouchers = <String, (int, double, double)>{};
    for (final o in sales) {
      final code = o.voucherCode;
      if (code == null || code.isEmpty) continue;
      final (n, d, r) = vouchers[code] ?? (0, 0.0, 0.0);
      vouchers[code] = (n + 1, d + o.discount, r + o.total);
    }
    final voucherStats = vouchers.entries
        .map((e) => VoucherStat(code: e.key, uses: e.value.$1, discount: e.value.$2, revenue: e.value.$3))
        .toList()
      ..sort((a, b) => b.uses.compareTo(a.uses));

    return SalesAnalytics(
      revenue: revenue,
      orders: sales.length,
      cancelled: byStatus[OrderStatus.cancelled]!,
      itemsSold: items,
      discounts: discounts,
      deliveryFees: delivery,
      customers: topCustomers.length,
      repeatCustomers: repeat,
      byStatus: byStatus,
      chart: chart,
      chartByMonth: byMonth,
      topProducts: topProducts,
      topCustomers: topCustomers,
      vouchers: voucherStats,
      previousRevenue: previous,
    );
  }

  /// Customers ranked by money spent (non-cancelled orders), enriched with
  /// their profile (name / phone) when available.
  static List<CustomerStat> customerStats(List<Order> orders, {List<CustomerProfile> profiles = const []}) {
    final byUid = {for (final p in profiles) p.uid: p};
    final acc = <String, List<Order>>{};
    for (final o in orders.where((o) => o.countsAsSale)) {
      acc.putIfAbsent(o.userId, () => []).add(o);
    }
    return acc.entries.map((e) {
      final list = e.value..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final last = list.last;
      final p = byUid[e.key];
      String pick(String? a, String b) => (a != null && a.trim().isNotEmpty) ? a : b;
      return CustomerStat(
        userId: e.key,
        name: pick(p?.name, last.shipping.fullName),
        email: pick(p?.email, last.userEmail),
        phone: pick(last.shipping.phone, p?.phone ?? ''),
        city: pick(last.shipping.city, p?.city ?? ''),
        orders: list.length,
        spent: list.fold(0, (s, o) => s + o.total),
        itemsBought: list.fold(0, (s, o) => s + o.itemCount),
        firstOrder: list.first.createdAt,
        lastOrder: last.createdAt,
      );
    }).toList()
      ..sort((a, b) => b.spent.compareTo(a.spent));
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  List<Object?> get props => [revenue, orders, byStatus, chart, topProducts, topCustomers, vouchers];
}

class _ProductAcc {
  _ProductAcc(this.name);
  final LocalizedText name;
  int qty = 0;
  double revenue = 0;
  int orders = 0;
}
