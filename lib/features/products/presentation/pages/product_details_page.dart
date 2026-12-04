import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../recipes/presentation/bloc/recipes_bloc.dart';
import '../../../recipes/presentation/widgets/recipe_card.dart';
import '../../domain/entities/product.dart';
import '../bloc/products_bloc.dart';

class ProductDetailsPage extends StatelessWidget {
  const ProductDetailsPage({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProductsBloc>().state;
    final match = state.products.where((p) => p.id == productId);
    if (match.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: state.status == LoadStatus.loading || state.status == LoadStatus.initial
            ? const LoadingView()
            : EmptyView(icon: Icons.search_off_rounded, title: context.l10n.noProducts),
      );
    }
    return _ProductView(product: match.first);
  }
}

class _ProductView extends StatefulWidget {
  const _ProductView({required this.product});
  final Product product;

  @override
  State<_ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<_ProductView> {
  int _qty = 1;

  void _add() {
    context.read<CartBloc>().add(CartItemAdded(widget.product, _qty));
    context.showSnack(context.l10n.addedToCart);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final wide = context.isWide;
    final image = Hero(tag: 'shop-${p.id}', child: ProductImage(product: p, borderRadius: 28));

    final details = _Details(product: p);
    final buyBar = _BuyBar(
      product: p,
      quantity: _qty,
      onQuantity: (q) => setState(() => _qty = q),
      onAdd: _add,
    );

    if (wide) {
      return Scaffold(
        appBar: AppBar(actions: [if (!context.useTopNav) const CartButton()]),
        body: SingleChildScrollView(
          child: ResponsiveCenter(
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: AspectRatio(aspectRatio: .85, child: image)),
                    const SizedBox(width: 48),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [details, const SizedBox(height: 24), buyBar],
                      ),
                    ),
                  ],
                ),
                _RelatedRecipes(productId: p.id),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: MediaQuery.sizeOf(context).height * .46,
            actions: const [CartButton()],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: image,
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.all(context.gutter),
            sliver: SliverList.list(children: [details, _RelatedRecipes(productId: p.id)]),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(padding: EdgeInsets.fromLTRB(context.gutter, 8, context.gutter, 8), child: buyBar),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    var i = 0;
    Widget r(Widget w) => w.reveal(index: i++);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        r(Wrap(spacing: 8, runSpacing: 8, children: [
          InfoPill(icon: Icons.eco_rounded, label: p.category.of(context)),
          InfoPill(icon: Icons.water_drop_rounded, label: l.volume(p.volumeMl), color: AppColors.gold),
          InfoPill(
            icon: p.inStock ? Icons.check_circle_rounded : Icons.cancel_rounded,
            label: p.inStock ? l.inStock : l.outOfStock,
            color: p.inStock ? AppColors.success : AppColors.error,
          ),
        ])),
        const SizedBox(height: 16),
        r(Text(p.name.of(context), style: t.headlineMedium)),
        const SizedBox(height: 8),
        r(Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text(context.money(p.price),
              style: t.headlineSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w800)),
          if (p.onSale) ...[
            const SizedBox(width: 12),
            Text(context.money(p.compareAtPrice!),
                style: t.titleMedium?.copyWith(
                    decoration: TextDecoration.lineThrough, color: scheme.onSurfaceVariant)),
          ],
        ])),
        const SizedBox(height: 20),
        r(Text(p.description.of(context), style: t.bodyLarge?.copyWith(height: 1.6))),
        const SizedBox(height: 24),
        r(Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.secondary.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            const Icon(Icons.local_florist_rounded, color: AppColors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.tastingNotes, style: t.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(p.tastingNotes.of(context), style: t.bodyMedium),
              ]),
            ),
          ]),
        )),
        if (p.highlights.isNotEmpty) ...[
          const SizedBox(height: 24),
          r(Text(l.highlights, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          const SizedBox(height: 8),
          for (final h in p.highlights)
            r(Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Icon(Icons.check_circle_rounded, color: scheme.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(h.of(context), style: t.bodyLarge)),
              ]),
            )),
        ],
      ],
    );
  }
}

class _BuyBar extends StatelessWidget {
  const _BuyBar({
    required this.product,
    required this.quantity,
    required this.onQuantity,
    required this.onAdd,
  });
  final Product product;
  final int quantity;
  final ValueChanged<int> onQuantity;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        QuantityStepper(value: quantity, onChanged: onQuantity),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: product.inStock ? onAdd : null,
            icon: const Icon(Icons.shopping_bag_rounded),
            label: FittedBox(
              child: Text(product.inStock
                  ? '${context.l10n.addToCart} · ${context.money(product.price * quantity)}'
                  : context.l10n.outOfStock),
            ),
          ).animate().shimmer(delay: 800.ms, duration: 1200.ms, color: AppColors.goldLight.withValues(alpha: .5)),
        ),
      ],
    );
  }
}

class _RelatedRecipes extends StatelessWidget {
  const _RelatedRecipes({required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    final recipes = context
        .watch<RecipesBloc>()
        .state
        .recipes
        .where((r) => r.productId == productId)
        .toList();
    if (recipes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: context.l10n.latestRecipes),
          SizedBox(
            height: 280,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recipes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, i) => SizedBox(width: 240, child: RecipeCard(recipe: recipes[i])),
            ),
          ),
        ],
      ),
    );
  }
}
