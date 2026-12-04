import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/order_domain.dart';
import '../bloc/orders_bloc.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthBloc>().state.user?.uid;
    return BlocProvider(
      create: (_) {
        final b = sl<OrdersBloc>();
        if (uid != null) b.add(OrdersSubscriptionRequested(uid));
        return b;
      },
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.myOrders)),
        body: BlocBuilder<OrdersBloc, OrdersState>(
          builder: (context, state) {
            if (state.status == LoadStatus.loading || state.status == LoadStatus.initial) {
              return const LoadingView();
            }
            if (state.status == LoadStatus.failure) {
              return EmptyView(icon: Icons.cloud_off_rounded, title: context.l10n.errorGeneric);
            }
            if (state.orders.isEmpty) {
              return EmptyView(
                icon: Icons.receipt_long_outlined,
                title: context.l10n.noOrders,
                actionLabel: context.l10n.shopNow,
                onAction: () => context.go('/shop'),
              );
            }
            return ResponsiveCenter(
              maxWidth: 760,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(vertical: context.gutter),
                itemCount: state.orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _OrderCard(order: state.orders[i]).reveal(index: i),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Order order;

  (String, Color, IconData) _status(BuildContext context) {
    final l = context.l10n;
    return switch (order.status) {
      OrderStatus.pending => (l.statusPending, AppColors.gold, Icons.hourglass_top_rounded),
      OrderStatus.confirmed => (l.statusConfirmed, AppColors.sea, Icons.thumb_up_alt_rounded),
      OrderStatus.shipped => (l.statusShipped, AppColors.olive, Icons.local_shipping_rounded),
      OrderStatus.delivered => (l.statusDelivered, AppColors.success, Icons.check_circle_rounded),
      OrderStatus.cancelled => (l.statusCancelled, AppColors.error, Icons.cancel_rounded),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final (label, color, icon) = _status(context);
    final date = DateFormat.yMMMd(context.langCode).add_jm().format(order.createdAt);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: Text(l.orderNumber(order.reference), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            InfoPill(icon: icon, label: label, color: color),
            Text('$date · ${l.itemsCount(order.itemCount)}', style: t.bodySmall),
          ]),
        ),
        trailing: Text(context.money(order.total),
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Divider(),
          for (final line in order.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Text('${line.quantity}×  ', style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                Expanded(child: Text(line.name.of(context), style: t.bodyMedium)),
                Text(context.money(line.lineTotal), style: t.bodyMedium),
              ]),
            ),
          const Divider(),
          Row(children: [
            Expanded(child: Text(l.deliveryFee)),
            Text(order.deliveryFee == 0 ? l.free : context.money(order.deliveryFee)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.location_on_outlined, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text('${order.shipping.address}, ${order.shipping.city}',
                  style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.payments_outlined, size: 18),
            const SizedBox(width: 6),
            Text(l.cashOnDelivery, style: t.bodySmall),
          ]),
        ],
      ),
    );
  }
}
