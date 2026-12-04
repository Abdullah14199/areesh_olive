import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../orders/domain/order_domain.dart';
import '../../domain/sales_analytics.dart';
import '../admin_cubits.dart';
import '../admin_ui.dart';
import '../widgets/admin_widgets.dart';
import 'orders_admin_page.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AdminOrdersCubit>().state;
    final profiles = context.watch<AdminCustomersCubit>().state.items;
    final range = context.watch<AnalyticsRangeCubit>().state;
    final a = SalesAnalytics.compute(orders.items, range: range, profiles: profiles);
    final user = context.tr('Welcome back', 'أهلاً بعودتك');

    String rangeLabel(AnalyticsRange r) => switch (r) {
          AnalyticsRange.days7 => context.tr('7 days', '٧ أيام'),
          AnalyticsRange.days30 => context.tr('30 days', '٣٠ يوم'),
          AnalyticsRange.days90 => context.tr('90 days', '٩٠ يوم'),
          AnalyticsRange.year => context.tr('12 months', '١٢ شهر'),
          AnalyticsRange.all => context.tr('All time', 'كل الوقت'),
        };

    final growth = a.growth;
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return AdminPage(
      title: context.tr('Sales overview', 'نظرة عامة على المبيعات'),
      subtitle: user,
      actions: [
        SegmentedButton<AnalyticsRange>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: [
            for (final r in AnalyticsRange.values) ButtonSegment(value: r, label: Text(rangeLabel(r))),
          ],
          selected: {range},
          onSelectionChanged: (s) => context.read<AnalyticsRangeCubit>().select(s.first),
        ),
      ],
      children: [
        if (orders.loading)
          const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
        else ...[
          if (a.pendingOrders > 0) _PendingBanner(count: a.pendingOrders),
          TileGrid(children: [
            StatCard(
              icon: Icons.payments_rounded,
              label: context.tr('Revenue', 'الإيرادات'),
              value: context.money(a.revenue),
              color: AppColors.olive,
              footnote: growth == null
                  ? null
                  : '${growth >= 0 ? '▲' : '▼'} ${(growth.abs() * 100).toStringAsFixed(0)}% '
                      '${context.tr('vs previous period', 'عن الفترة السابقة')}',
              footnoteColor: growth == null ? null : (growth >= 0 ? AppColors.olive : Colors.red.shade400),
            ),
            StatCard(
              icon: Icons.receipt_long_rounded,
              label: context.tr('Orders', 'الطلبات'),
              value: context.amount(a.orders),
              color: const Color(0xFF3D7DCA),
              footnote: a.cancelled > 0 ? '${a.cancelled} ${context.tr('cancelled', 'ملغي')}' : null,
            ),
            StatCard(
              icon: Icons.shopping_basket_rounded,
              label: context.tr('Average order', 'متوسط الطلب'),
              value: context.money(a.averageOrder),
              color: AppColors.gold,
            ),
            StatCard(
              icon: Icons.water_drop_rounded,
              label: context.tr('Bottles sold', 'زجاجات مباعة'),
              value: context.amount(a.itemsSold),
              color: const Color(0xFF8A5CC2),
            ),
            StatCard(
              icon: Icons.people_alt_rounded,
              label: context.tr('Customers', 'العملاء'),
              value: context.amount(a.customers),
              color: AppColors.terracotta,
              footnote: '${a.repeatCustomers} ${context.tr('returning', 'عائدون')}',
            ),
            StatCard(
              icon: Icons.local_offer_rounded,
              label: context.tr('Discounts given', 'خصومات ممنوحة'),
              value: context.money(a.discounts),
              color: const Color(0xFFC0473A),
            ),
          ]),
          const SizedBox(height: 16),
          Panel(
            title: context.tr('Revenue', 'الإيرادات'),
            trailing: Text(
              a.chartByMonth ? context.tr('by month', 'شهريًا') : context.tr('by day', 'يوميًا'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            child: RevenueChart(points: a.chart, byMonth: a.chartByMonth),
          ),
          _TwoColumns(
            wide: wide,
            left: _TopProducts(a: a),
            right: _TopCustomers(a: a),
          ),
          _TwoColumns(
            wide: wide,
            left: _StatusBreakdown(a: a),
            right: _VoucherPerformance(a: a),
          ),
          _RecentOrders(orders: orders.items.take(6).toList()),
        ],
      ],
    );
  }
}

class _TwoColumns extends StatelessWidget {
  const _TwoColumns({required this.wide, required this.left, required this.right});
  final bool wide;
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => wide
      ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: left),
          const SizedBox(width: 16),
          Expanded(child: right),
        ])
      : Column(children: [left, right]);
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = orderStatusColor(OrderStatus.pending);
    return Card(
      color: c.withValues(alpha: .12),
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: Icon(Icons.notifications_active_rounded, color: c),
        title: Text(
          context.tr('$count new order${count == 1 ? '' : 's'} waiting for confirmation',
              '$count طلب جديد في انتظار التأكيد'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.go('/admin/orders?status=pending'),
      ),
    );
  }
}

class _TopProducts extends StatelessWidget {
  const _TopProducts({required this.a});
  final SalesAnalytics a;

  @override
  Widget build(BuildContext context) {
    final top = a.topProducts.take(6).toList();
    final maxQty = top.isEmpty ? 1 : top.first.quantity;
    return Panel(
      title: context.tr('Best-selling products', 'المنتجات الأكثر مبيعًا'),
      child: top.isEmpty
          ? _NoData()
          : Column(children: [
              for (var i = 0; i < top.length; i++)
                ShareBar(
                  leading: _Rank(i + 1),
                  label: top[i].name.of(context),
                  value: '${top[i].quantity} · ${context.money(top[i].revenue)}',
                  fraction: top[i].quantity / maxQty,
                  color: i == 0 ? AppColors.gold : null,
                ),
            ]),
    );
  }
}

class _TopCustomers extends StatelessWidget {
  const _TopCustomers({required this.a});
  final SalesAnalytics a;

  @override
  Widget build(BuildContext context) {
    final top = a.topCustomers.take(6).toList();
    return Panel(
      title: context.tr('Top customers', 'أفضل العملاء'),
      trailing: TextButton(
        onPressed: () => context.go('/admin/customers'),
        child: Text(context.tr('All', 'الكل')),
      ),
      child: top.isEmpty
          ? _NoData()
          : Column(children: [
              for (var i = 0; i < top.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: _Rank(i + 1),
                  title: Text(top[i].name.isEmpty ? top[i].email : top[i].name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${top[i].orders} ${context.tr('orders', 'طلبات')} · ${top[i].itemsBought} ${context.tr('bottles', 'زجاجة')}',
                  ),
                  trailing: Text(context.money(top[i].spent), style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
            ]),
    );
  }
}

class _StatusBreakdown extends StatelessWidget {
  const _StatusBreakdown({required this.a});
  final SalesAnalytics a;

  @override
  Widget build(BuildContext context) {
    final total = a.byStatus.values.fold<int>(0, (s, v) => s + v);
    return Panel(
      title: context.tr('Orders by status', 'الطلبات حسب الحالة'),
      child: total == 0
          ? _NoData()
          : Column(children: [
              for (final s in OrderStatus.values)
                InkWell(
                  onTap: () => context.go('/admin/orders?status=${s.name}'),
                  child: ShareBar(
                    leading: Icon(orderStatusIcon(s), size: 18, color: orderStatusColor(s)),
                    label: context.orderStatusLabel(s),
                    value: '${a.byStatus[s]}',
                    fraction: a.byStatus[s]! / total,
                    color: orderStatusColor(s),
                  ),
                ),
            ]),
    );
  }
}

class _VoucherPerformance extends StatelessWidget {
  const _VoucherPerformance({required this.a});
  final SalesAnalytics a;

  @override
  Widget build(BuildContext context) {
    final v = a.vouchers.take(6).toList();
    return Panel(
      title: context.tr('Voucher performance', 'أداء الكوبونات'),
      trailing: TextButton(
        onPressed: () => context.go('/admin/vouchers'),
        child: Text(context.tr('Manage', 'إدارة')),
      ),
      child: v.isEmpty
          ? _NoData(text: context.tr('No vouchers used in this period.', 'لم تُستخدم كوبونات في هذه الفترة.'))
          : Column(children: [
              for (final s in v)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(Icons.local_offer_rounded, color: AppColors.gold),
                  title: Text(s.code, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
                  subtitle: Text('${s.uses} ${context.tr('uses', 'استخدام')} · '
                      '${context.tr('sales', 'مبيعات')} ${context.money(s.revenue)}'),
                  trailing: Text('− ${context.money(s.discount)}',
                      style: TextStyle(fontWeight: FontWeight.w700, color: Colors.red.shade400)),
                ),
            ]),
    );
  }
}

class _RecentOrders extends StatelessWidget {
  const _RecentOrders({required this.orders});
  final List<Order> orders;

  @override
  Widget build(BuildContext context) => Panel(
        title: context.tr('Latest orders', 'أحدث الطلبات'),
        trailing: TextButton(
          onPressed: () => context.go('/admin/orders'),
          child: Text(context.tr('All orders', 'كل الطلبات')),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: orders.isEmpty
            ? _NoData()
            : Column(children: [for (final o in orders) AdminOrderTile(order: o)]),
      );
}

class _Rank extends StatelessWidget {
  const _Rank(this.n);
  final int n;

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: 13,
        backgroundColor: n == 1 ? AppColors.gold : Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Text('$n',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: n == 1 ? AppColors.ink : Theme.of(context).colorScheme.onSurface,
            )),
      );
}

class _NoData extends StatelessWidget {
  const _NoData({this.text});
  final String? text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Text(
          text ?? context.tr('No sales in this period yet.', 'لا توجد مبيعات في هذه الفترة بعد.'),
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );
}
