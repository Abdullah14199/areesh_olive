import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/sales_analytics.dart';
import '../admin_cubits.dart';
import '../admin_ui.dart';
import '../widgets/admin_widgets.dart';
import 'orders_admin_page.dart';

enum _Sort { spent, orders, recent }

class CustomersAdminPage extends StatefulWidget {
  const CustomersAdminPage({super.key});
  @override
  State<CustomersAdminPage> createState() => _CustomersAdminPageState();
}

class _CustomersAdminPageState extends State<CustomersAdminPage> {
  _Sort _sort = _Sort.spent;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AdminOrdersCubit>().state;
    final profiles = context.watch<AdminCustomersCubit>().state.items;
    final stats = SalesAnalytics.customerStats(orders.items, profiles: profiles);
    final buyers = stats.map((s) => s.userId).toSet();
    final noOrders = profiles.where((p) => !buyers.contains(p.uid)).length;

    final q = _query.trim().toLowerCase();
    final list = stats
        .where((c) =>
            q.isEmpty ||
            c.name.toLowerCase().contains(q) ||
            c.email.toLowerCase().contains(q) ||
            c.phone.contains(q) ||
            c.city.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => switch (_sort) {
            _Sort.spent => b.spent.compareTo(a.spent),
            _Sort.orders => b.orders != a.orders ? b.orders.compareTo(a.orders) : b.spent.compareTo(a.spent),
            _Sort.recent => b.lastOrder.compareTo(a.lastOrder),
          });

    final totalSpent = stats.fold<double>(0, (s, c) => s + c.spent);

    return AdminPage(
      title: context.tr('Customers', 'العملاء'),
      subtitle: context.tr('Ranked by what they bought (cancelled orders excluded).', 'مرتبون حسب مشترياتهم (بدون الطلبات الملغاة).'),
      children: [
        TileGrid(children: [
          StatCard(icon: Icons.people_alt_rounded, label: context.tr('Buying customers', 'عملاء اشتروا'), value: '${stats.length}'),
          StatCard(
            icon: Icons.repeat_rounded,
            label: context.tr('Returning', 'عائدون'),
            value: '${stats.where((c) => c.orders > 1).length}',
            color: AppColors.gold,
          ),
          StatCard(
            icon: Icons.person_add_alt_rounded,
            label: context.tr('Signed up, no order yet', 'مسجلون بدون طلبات'),
            value: '$noOrders',
            color: AppColors.terracotta,
          ),
          StatCard(
            icon: Icons.payments_rounded,
            label: context.tr('Average per customer', 'متوسط لكل عميل'),
            value: context.money(stats.isEmpty ? 0 : totalSpent / stats.length),
            color: const Color(0xFF3D7DCA),
          ),
        ]),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          SizedBox(
            width: 360,
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: context.tr('Search name, phone, email or city', 'ابحث بالاسم أو الهاتف أو البريد أو المدينة'),
              ),
            ),
          ),
          SegmentedButton<_Sort>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: _Sort.spent, label: Text(context.tr('Top spenders', 'الأعلى إنفاقًا'))),
              ButtonSegment(value: _Sort.orders, label: Text(context.tr('Most orders', 'الأكثر طلبًا'))),
              ButtonSegment(value: _Sort.recent, label: Text(context.tr('Recent', 'الأحدث'))),
            ],
            selected: {_sort},
            onSelectionChanged: (s) => setState(() => _sort = s.first),
          ),
        ]),
        const SizedBox(height: 12),
        if (orders.loading)
          const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
        else if (list.isEmpty)
          AdminEmpty(icon: Icons.people_outline_rounded, message: context.tr('No customers yet.', 'لا يوجد عملاء بعد.'))
        else
          Card(
            child: Column(children: [
              for (var i = 0; i < list.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _CustomerRow(rank: i + 1, c: list[i]),
              ],
            ]),
          ),
      ],
    );
  }
}

class _CustomerRow extends StatelessWidget {
  const _CustomerRow({required this.rank, required this.c});
  final int rank;
  final CustomerStat c;

  @override
  Widget build(BuildContext context) {
    final initials = (c.name.isEmpty ? c.email : c.name).trim().characters.take(1).toString().toUpperCase();
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: rank <= 3 ? AppColors.gold : Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Text(initials, style: TextStyle(fontWeight: FontWeight.w800, color: rank <= 3 ? AppColors.ink : null)),
      ),
      title: Text(c.name.isEmpty ? c.email : c.name, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(
        '${c.phone}${c.city.isEmpty ? '' : ' · ${c.city}'}\n'
        '${c.orders} ${context.tr('orders', 'طلبات')} · ${c.itemsBought} ${context.tr('bottles', 'زجاجة')} · '
        '${context.tr('last', 'آخر طلب')} ${context.shortDate(c.lastOrder)}',
      ),
      isThreeLine: true,
      trailing: Text(context.money(c.spent), style: const TextStyle(fontWeight: FontWeight.w800)),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => BlocProvider.value(
          value: context.read<AdminOrdersCubit>(),
          child: _CustomerSheet(c: c),
        ),
      ),
    );
  }
}

class _CustomerSheet extends StatelessWidget {
  const _CustomerSheet({required this.c});
  final CustomerStat c;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AdminOrdersCubit>().state.items.where((o) => o.userId == c.userId).toList();
    final t = Theme.of(context).textTheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .7,
      maxChildSize: .95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(c.name.isEmpty ? c.email : c.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            if (c.phone.isNotEmpty)
              ActionChip(
                avatar: const Icon(Icons.phone_rounded, size: 16),
                label: Text(c.phone),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: c.phone));
                  context.showSnack(context.tr('Phone copied', 'تم نسخ الرقم'));
                },
              ),
            if (c.email.isNotEmpty)
              ActionChip(
                avatar: const Icon(Icons.alternate_email_rounded, size: 16),
                label: Text(c.email),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: c.email));
                  context.showSnack(context.tr('Email copied', 'تم نسخ البريد'));
                },
              ),
          ]),
          const SizedBox(height: 16),
          TileGrid(minTileWidth: 150, children: [
            StatCard(icon: Icons.payments_rounded, label: context.tr('Spent', 'إجمالي الإنفاق'), value: context.money(c.spent)),
            StatCard(icon: Icons.receipt_long_rounded, label: context.tr('Orders', 'الطلبات'), value: '${c.orders}', color: const Color(0xFF3D7DCA)),
            StatCard(icon: Icons.shopping_basket_rounded, label: context.tr('Average order', 'متوسط الطلب'), value: context.money(c.averageOrder), color: AppColors.gold),
            StatCard(icon: Icons.event_rounded, label: context.tr('Customer since', 'عميل منذ'), value: context.shortDate(c.firstOrder), color: AppColors.terracotta),
          ]),
          const SizedBox(height: 16),
          Text(context.tr('Orders', 'الطلبات'), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          for (final o in orders) AdminOrderTile(order: o),
        ],
      ),
    );
  }
}
