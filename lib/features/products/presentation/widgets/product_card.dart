import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../domain/entities/product.dart';

class ProductCard extends StatefulWidget {
  const ProductCard({super.key, required this.product, this.heroPrefix = 'p'});
  final Product product;
  final String heroPrefix;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _hover = false;

  void _add() {
    context.read<CartBloc>().add(CartItemAdded(widget.product));
    context.showSnack(context.l10n.addedToCart);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.02 : 1,
        duration: 200.ms,
        curve: Curves.easeOut,
        child: Card(
          clipBehavior: Clip.antiAlias,
          elevation: _hover ? 6 : 0,
          shadowColor: AppColors.oliveDark.withValues(alpha: .25),
          child: InkWell(
            onTap: () => context.go('/shop/product/${p.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: '${widget.heroPrefix}-${p.id}',
                        child: ProductImage(product: p, borderRadius: 0),
                      ),
                      if (p.onSale)
                        PositionedDirectional(
                          top: 10,
                          start: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.terracotta,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '-${(100 - p.price / p.compareAtPrice! * 100).round()}%',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                          ),
                        ),
                      if (!p.inStock)
                        Container(
                          color: Colors.black45,
                          alignment: Alignment.center,
                          child: Text(context.l10n.outOfStock,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name.of(context),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
                      ),
                      const SizedBox(height: 2),
                      Text(context.l10n.volume(p.volumeMl),
                          style: t.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(
                                    context.money(p.price),
                                    style: t.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ),
                                if (p.onSale)
                                  Text(
                                    context.money(p.compareAtPrice!),
                                    style: t.bodySmall?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton.filled(
                            tooltip: context.l10n.addToCart,
                            onPressed: p.inStock ? _add : null,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.ink,
                            ),
                            icon: const Icon(Icons.add_shopping_cart_rounded, size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
