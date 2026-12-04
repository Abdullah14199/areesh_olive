import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../orders/domain/order_domain.dart';
import '../../domain/admin_domain.dart';
import '../admin_cubits.dart';
import '../admin_ui.dart';
import '../widgets/admin_widgets.dart';

class OrdersAdminPage extends StatefulWidget {
  const OrdersAdminPage({super.key, this.initialStatus});
  final String? initialStatus;

  @override
  State<OrdersAdminPage> createState() => _OrdersAdminPageState();
}

class _OrdersAdminPageState extends State<OrdersAdminPage> {
  OrderStatus? _status;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _status = OrderStatus.values.where((s) => s.name == widget.initialStatus).firstOrNull;
  }

  @override
  void didUpdateWidget(covariant OrdersAdminPage old) {
    super.didUpdateWidget(old);
    if (old.initialStatus != widget.initialStatus) {
      _status = OrderStatus.values.where((s) => s.name == widget.initialStatus).firstOrNull;
    }
  }

  bool _matches(Order o) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return o.reference.toLowerCase().contains(q) ||
        o.shipping.fullName.toLowerCase().contains(q) ||
        o.shipping.phone.contains(q) ||
        o.shipping.city.toLowerCase().contains(q) ||
        o.userEmail.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminOrdersCubit>().state;
    final all = state.items;
    final counts = {for (final s in OrderStatus.values) s: all.where((o) => o.status == s).length};
    final visible = all.where((o) => (_status == null || o.status == _status) && _matches(o)).toList();

    return AdminPage(
      title: context.tr('Orders', 'الطلبات'),
      subtitle: context.tr('Cash on delivery · newest first', 'الدفع عند الاستلام · الأحدث أولاً'),
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: context.tr('Search by order #, name, phone, city or email', 'ابحث برقم الطلب أو الاسم أو الهاتف أو المدينة'),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text('${context.tr('All', 'الكل')} (${all.length})'),
                selected: _status == null,
                onSelected: (_) => setState(() => _status = null),
              ),
            ),
            for (final s in OrderStatus.values)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  avatar: Icon(orderStatusIcon(s), size: 16, color: orderStatusColor(s)),
                  label: Text('${context.orderStatusLabel(s)} (${counts[s]})'),
                  selected: _status == s,
                  onSelected: (_) => setState(() => _status = _status == s ? null : s),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        if (state.loading)
          const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
        else if (visible.isEmpty)
          AdminEmpty(icon: Icons.receipt_long_outlined, message: context.tr('No orders here yet.', 'لا توجد طلبات هنا بعد.'))
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Column(children: [
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  AdminOrderTile(order: visible[i], showQuickAction: true),
                ],
              ]),
            ),
          ),
      ],
    );
  }
}

/// One order row: reference, customer, total, status and (optionally) a
/// one-tap button to move it to the next status.
class AdminOrderTile extends StatelessWidget {
  const AdminOrderTile({super.key, required this.order, this.showQuickAction = false});
  final Order order;
  final bool showQuickAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final next = nextStatus(order.status);
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.go('/admin/orders/${order.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: orderStatusColor(order.status).withValues(alpha: .14),
            child: Icon(orderStatusIcon(order.status), color: orderStatusColor(order.status), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('#${order.reference}', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Flexible(child: StatusChip(order.status, dense: true)),
              ]),
              const SizedBox(height: 4),
              Text(
                '${order.shipping.fullName} · ${order.shipping.city}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodyMedium,
              ),
              Text(
                '${context.dateTime(order.createdAt)} · ${order.itemCount} ${context.tr('items', 'منتج')}'
                '${order.voucherCode != null ? ' · ${order.voucherCode}' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(context.money(order.total), style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            if (showQuickAction && next != null && !narrow) ...[
              const SizedBox(height: 6),
              _QuickAdvance(order: order, next: next),
            ],
          ]),
        ]),
      ),
    );
  }
}

class _QuickAdvance extends StatelessWidget {
  const _QuickAdvance({required this.order, required this.next});
  final Order order;
  final OrderStatus next;

  @override
  Widget build(BuildContext context) => FilledButton.tonalIcon(
        style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
        icon: Icon(orderStatusIcon(next), size: 16),
        label: Text(context.orderStatusLabel(next)),
        onPressed: () => context.runAdmin(
          sl<AdminRepository>().updateOrderStatus(order.id, next),
          success: context.tr('Order #${order.reference} → ${context.orderStatusLabel(next)}',
              'الطلب #${order.reference} ← ${context.orderStatusLabel(next)}'),
        ),
      );
}

// ---------------------------------------------------------------------------
// Order details
// ---------------------------------------------------------------------------

class OrderAdminDetailsPage extends StatelessWidget {
  const OrderAdminDetailsPage({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminOrdersCubit>().state;
    final order = state.items.where((o) => o.id == orderId).firstOrNull;
    if (order == null) {
      return AdminPage(
        title: context.tr('Order', 'الطلب'),
        children: [
          state.loading
              ? const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
              : AdminEmpty(icon: Icons.search_off_rounded, message: context.tr('Order not found.', 'الطلب غير موجود.')),
        ],
      );
    }

    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final left = Column(children: [_StatusPanel(order: order), _ItemsPanel(order: order)]);
    final right = Column(children: [_CustomerPanel(order: order), _HistoryPanel(order: order)]);

    return AdminPage(
      title: '${context.tr('Order', 'الطلب')} #${order.reference}',
      subtitle: context.dateTime(order.createdAt),
      actions: [
        OutlinedButton.icon(
          icon: const Icon(Icons.arrow_back_rounded),
          label: Text(context.tr('All orders', 'كل الطلبات')),
          onPressed: () => context.go('/admin/orders'),
        ),
      ],
      children: [
        wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: left),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: right),
              ])
            : Column(children: [left, right]),
      ],
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.order});
  final Order order;

  Future<void> _set(BuildContext context, OrderStatus s) async {
    if (s == order.status) return;
    if (s == OrderStatus.cancelled &&
        !await context.confirm(
          title: context.tr('Cancel this order?', 'إلغاء هذا الطلب؟'),
          message: context.tr(
            'The customer will see the order as cancelled. It won\'t count in revenue.',
            'سيرى العميل أن الطلب ملغي، ولن يُحتسب في الإيرادات.',
          ),
          action: context.tr('Cancel order', 'إلغاء الطلب'),
        )) {
      return;
    }
    if (!context.mounted) return;
    await context.runAdmin(
      sl<AdminRepository>().updateOrderStatus(order.id, s),
      success: context.tr('Status updated', 'تم تحديث الحالة'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final next = nextStatus(order.status);
    final flow = [OrderStatus.pending, OrderStatus.confirmed, OrderStatus.shipped, OrderStatus.delivered];
    final reached = order.status == OrderStatus.cancelled ? -1 : flow.indexOf(order.status);

    return Panel(
      title: context.tr('Status', 'الحالة'),
      trailing: StatusChip(order.status),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Progress steps
        Row(children: [
          for (var i = 0; i < flow.length; i++) ...[
            Expanded(
              child: Column(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= reached ? orderStatusColor(flow[i]) : Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  child: Icon(orderStatusIcon(flow[i]), size: 18, color: i <= reached ? Colors.white : null),
                ),
                const SizedBox(height: 6),
                Text(context.orderStatusLabel(flow[i]),
                    textAlign: TextAlign.center, maxLines: 2, style: Theme.of(context).textTheme.labelSmall),
              ]),
            ),
          ],
        ]),
        const SizedBox(height: 16),
        if (next != null)
          FilledButton.icon(
            icon: Icon(orderStatusIcon(next)),
            label: Text('${context.tr('Mark as', 'تحويل إلى')} ${context.orderStatusLabel(next)}'),
            onPressed: () => _set(context, next),
          ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in OrderStatus.values)
            if (s != order.status && s != next)
              OutlinedButton(
                style: s == OrderStatus.cancelled
                    ? OutlinedButton.styleFrom(foregroundColor: orderStatusColor(s))
                    : null,
                onPressed: () => _set(context, s),
                child: Text(context.orderStatusLabel(s)),
              ),
        ]),
      ]),
    );
  }
}

class _ItemsPanel extends StatelessWidget {
  const _ItemsPanel({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget row(String a, String b, {bool bold = false, Color? color}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(a, style: bold ? t.titleMedium?.copyWith(fontWeight: FontWeight.w800) : null)),
            Text(b,
                style: (bold ? t.titleMedium?.copyWith(fontWeight: FontWeight.w800) : t.bodyMedium)?.copyWith(color: color)),
          ]),
        );
    return Panel(
      title: context.tr('Items', 'المنتجات'),
      child: Column(children: [
        for (final l in order.lines)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: AppColors.gold.withValues(alpha: .2),
              child: Text('${l.quantity}×', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
            ),
            title: Text(l.name.of(context), style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${l.volumeMl} ml · ${context.money(l.unitPrice)}'),
            trailing: Text(context.money(l.lineTotal), style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        const Divider(),
        row(context.tr('Subtotal', 'المجموع الفرعي'), context.money(order.subtotal)),
        row(context.tr('Delivery', 'التوصيل'), order.deliveryFee == 0 ? context.tr('Free', 'مجاني') : context.money(order.deliveryFee)),
        if (order.discount > 0)
          row('${context.tr('Discount', 'الخصم')} (${order.voucherCode ?? ''})', '− ${context.money(order.discount)}',
              color: Colors.red.shade400),
        const Divider(),
        row(context.tr('Collect on delivery', 'المبلغ المطلوب تحصيله'), context.money(order.total), bold: true),
      ]),
    );
  }
}

class _CustomerPanel extends StatelessWidget {
  const _CustomerPanel({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final s = order.shipping;
    Widget line(IconData icon, String text, {bool copy = false}) => ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          leading: Icon(icon, size: 20),
          title: SelectableText(text),
          trailing: copy
              ? IconButton(
                  tooltip: context.tr('Copy', 'نسخ'),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: text));
                    context.showSnack(context.tr('Copied', 'تم النسخ'));
                  },
                )
              : null,
        );
    return Panel(
      title: context.tr('Customer & delivery', 'العميل والتوصيل'),
      child: Column(children: [
        line(Icons.person_outline_rounded, s.fullName),
        line(Icons.phone_rounded, s.phone, copy: true),
        if (order.userEmail.isNotEmpty) line(Icons.alternate_email_rounded, order.userEmail, copy: true),
        line(Icons.location_city_rounded, s.city),
        line(Icons.home_outlined, s.address, copy: true),
        if (s.notes.isNotEmpty) line(Icons.sticky_note_2_outlined, s.notes),
        line(Icons.payments_outlined, context.tr('Cash on delivery', 'الدفع عند الاستلام')),
      ]),
    );
  }
}

class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final history = order.statusHistory.isEmpty
        ? [OrderStatusChange(OrderStatus.pending, order.createdAt)]
        : ([...order.statusHistory]..sort((a, b) => b.at.compareTo(a.at)));
    return Panel(
      title: context.tr('History', 'السجل'),
      child: Column(children: [
        for (final h in history)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: Icon(orderStatusIcon(h.status), color: orderStatusColor(h.status)),
            title: Text(context.orderStatusLabel(h.status), style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(context.dateTime(h.at)),
          ),
      ]),
    );
  }
}
