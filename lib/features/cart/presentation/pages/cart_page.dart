import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/cart_domain.dart';
import '../bloc/cart_bloc.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.cartTitle)),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, cart) {
          if (cart.isEmpty) {
            return EmptyView(
              icon: Icons.shopping_bag_outlined,
              title: l.cartEmpty,
              subtitle: l.cartEmptySubtitle,
              actionLabel: l.shopNow,
              onAction: () => context.go('/shop'),
            );
          }
          final list = ListView.separated(
            padding: EdgeInsets.all(context.gutter),
            itemCount: cart.items.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              if (i == 0) return const FreeDeliveryProgress();
              final item = cart.items[i - 1];
              return _CartLine(key: ValueKey(item.product.id), item: item).reveal(index: i);
            },
          );
          final summary = OrderSummaryCard(
            cart: cart,
            buttonLabel: l.checkout,
            onPressed: () => context.push('/checkout'),
          );

          if (context.isWide) {
            return ResponsiveCenter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: list),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 2,
                    child: Padding(padding: const EdgeInsets.only(top: 16), child: summary),
                  ),
                ],
              ),
            );
          }
          return Column(
            children: [
              Expanded(child: list),
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(context.gutter, 0, context.gutter, 12),
                  child: summary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({super.key, required this.item});
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    final t = Theme.of(context).textTheme;
    final bloc = context.read<CartBloc>();
    return Dismissible(
      key: ValueKey('dismiss-${p.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => bloc.add(CartItemRemoved(p.id)),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(width: 72, height: 92, child: ProductImage(product: p, borderRadius: 14)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name.of(context),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text(context.l10n.volume(p.volumeMl), style: t.bodySmall),
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        QuantityStepper(
                          value: item.quantity,
                          max: CartPricing.maxQuantityPerItem,
                          onChanged: (q) => bloc.add(CartQuantityChanged(p.id, q)),
                        ),
                        Text(context.money(item.lineTotal),
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: context.l10n.remove,
                onPressed: () => bloc.add(CartItemRemoved(p.id)),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FreeDeliveryProgress extends StatelessWidget {
  const FreeDeliveryProgress({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartBloc>().state;
    if (!cart.rules.hasFreeDeliveryThreshold) return const SizedBox.shrink();
    final progress = (cart.subtotal / cart.rules.freeDeliveryThreshold).clamp(0.0, 1.0);
    final unlocked = cart.remainingForFreeDelivery == 0;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(unlocked ? Icons.celebration_rounded : Icons.local_shipping_outlined, color: AppColors.gold),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                unlocked
                    ? context.l10n.freeDeliveryUnlocked
                    : context.l10n.freeDeliveryHint(context.amount(cart.remainingForFreeDelivery)),
                style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: 600.ms,
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 8,
                color: AppColors.gold,
                backgroundColor: AppColors.gold.withValues(alpha: .2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({
    super.key,
    required this.cart,
    required this.buttonLabel,
    required this.onPressed,
    this.loading = false,
    this.discount = 0,
    this.voucherCode,
    this.voucherField,
  });
  final CartState cart;
  final String buttonLabel;
  final VoidCallback? onPressed;
  final bool loading;
  final double discount;
  final String? voucherCode;

  /// Optional voucher input shown above the totals (checkout only).
  final Widget? voucherField;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    Widget row(String a, String b, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Text(a, style: bold ? t.titleMedium?.copyWith(fontWeight: FontWeight.w800) : t.bodyLarge)),
            AnimatedSwitcher(
              duration: 250.ms,
              child: Text(b,
                  key: ValueKey(b),
                  style: bold
                      ? t.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)
                      : t.bodyLarge),
            ),
          ]),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (voucherField != null) ...[voucherField!, const SizedBox(height: 12)],
            row('${l.subtotal} (${l.itemsCount(cart.count)})', context.money(cart.subtotal)),
            row(l.deliveryFee, cart.delivery == 0 ? l.free : context.money(cart.delivery)),
            if (discount > 0)
              row('${l.discount}${voucherCode == null ? '' : ' ($voucherCode)'}', '− ${context.money(discount)}'),
            const Divider(height: 20),
            row(l.total, context.money((cart.total - discount).clamp(0, double.infinity)), bold: true),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: loading ? null : onPressed,
                child: AnimatedSwitcher(
                  duration: 200.ms,
                  child: loading
                      ? const SizedBox(
                          width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : Text(buttonLabel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
