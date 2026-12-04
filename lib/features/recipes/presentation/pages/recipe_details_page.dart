import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/presentation/bloc/products_bloc.dart';
import '../../domain/recipe_domain.dart';
import '../bloc/recipes_bloc.dart';
import '../widgets/recipe_card.dart';

class RecipeDetailsPage extends StatelessWidget {
  const RecipeDetailsPage({super.key, required this.recipeId});
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final recipe = context.watch<RecipesBloc>().state.byId(recipeId);
    if (recipe == null) return Scaffold(appBar: AppBar(), body: const LoadingView());
    final products = context.watch<ProductsBloc>().state.products.where((p) => p.id == recipe.productId);
    final product = products.isEmpty ? null : products.first;

    final body = _RecipeBody(recipe: recipe, product: product);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: context.isCompact ? 260 : 340,
            actions: [if (!context.useTopNav) const CartButton()],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Hero(tag: 'recipe-${recipe.id}', child: RecipeArt(recipe: recipe, iconSize: 72)),
            ),
          ),
          SliverToBoxAdapter(
            child: ResponsiveCenter(maxWidth: 1000, child: body),
          ),
        ],
      ),
    );
  }
}

class _RecipeBody extends StatelessWidget {
  const _RecipeBody({required this.recipe, required this.product});
  final Recipe recipe;
  final Product? product;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(recipe.title.of(context), style: t.headlineMedium).reveal(),
        const SizedBox(height: 8),
        Text(recipe.summary.of(context), style: t.bodyLarge).reveal(index: 1),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          InfoPill(icon: Icons.schedule_rounded, label: l.minutes(recipe.minutes)),
          InfoPill(icon: Icons.people_alt_rounded, label: l.servings(recipe.servings), color: AppColors.gold),
          InfoPill(
            icon: Icons.signal_cellular_alt_rounded,
            label: difficultyLabel(context, recipe.difficulty),
            color: Theme.of(context).colorScheme.tertiary,
          ),
        ]).reveal(index: 2),
      ],
    );

    final ingredients = _Ingredients(items: recipe.ingredients.map((e) => e.of(context)).toList());
    final steps = _Steps(steps: recipe.steps.map((e) => e.of(context)).toList());
    final tip = _TipCard(text: recipe.tip.of(context));
    final promo = product == null ? const SizedBox.shrink() : _MadeWithCard(product: product!);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const SizedBox(height: 24),
          if (context.isWide)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 2, child: Column(children: [promo, const SizedBox(height: 20), ingredients])),
              const SizedBox(width: 32),
              Expanded(flex: 3, child: Column(children: [steps, const SizedBox(height: 20), tip])),
            ])
          else ...[
            promo,
            const SizedBox(height: 24),
            ingredients,
            const SizedBox(height: 24),
            steps,
            const SizedBox(height: 20),
            tip,
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// The promotional block: which Areesh oil this recipe uses + quick add.
class _MadeWithCard extends StatelessWidget {
  const _MadeWithCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(gradient: AppColors.oliveGradient, borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        SizedBox(
          width: 64,
          height: 84,
          child: InkWell(
            onTap: () => context.go('/shop/product/${product.id}'),
            child: ProductImage(product: product, borderRadius: 14),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.madeWith, style: t.labelMedium?.copyWith(color: AppColors.goldLight)),
            Text(product.name.of(context),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
            Text(context.money(product.price), style: t.bodyMedium?.copyWith(color: Colors.white70)),
          ]),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.gold,
            foregroundColor: AppColors.ink,
            minimumSize: const Size(48, 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          onPressed: product.inStock
              ? () {
                  context.read<CartBloc>().add(CartItemAdded(product));
                  context.showSnack(l.addedToCart);
                }
              : null,
          child: const Icon(Icons.add_shopping_cart_rounded),
        ),
      ]),
    ).reveal(index: 3).animate(onPlay: (c) => c.repeat()).shimmer(
          delay: 3.seconds,
          duration: 1500.ms,
          color: AppColors.goldLight.withValues(alpha: .25),
        );
  }
}

class _Ingredients extends StatefulWidget {
  const _Ingredients({required this.items});
  final List<String> items;

  @override
  State<_Ingredients> createState() => _IngredientsState();
}

class _IngredientsState extends State<_Ingredients> {
  final _checked = <int>{};

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(context.l10n.ingredients, style: t.titleLarge),
          ),
          for (var i = 0; i < widget.items.length; i++)
            CheckboxListTile(
              value: _checked.contains(i),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              onChanged: (v) => setState(() => v! ? _checked.add(i) : _checked.remove(i)),
              title: AnimatedDefaultTextStyle(
                duration: 200.ms,
                style: t.bodyLarge!.copyWith(
                  decoration: _checked.contains(i) ? TextDecoration.lineThrough : null,
                  color: _checked.contains(i) ? t.bodySmall?.color : t.bodyLarge?.color,
                ),
                child: Text(widget.items[i]),
              ),
            ),
        ]),
      ),
    ).reveal(index: 4);
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.steps});
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.l10n.steps, style: t.titleLarge),
      const SizedBox(height: 12),
      for (var i = 0; i < steps.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Column(children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: scheme.primary,
                child: Text('${i + 1}',
                    style: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w800)),
              ),
              if (i < steps.length - 1)
                Expanded(child: Container(width: 2, color: scheme.primary.withValues(alpha: .25))),
            ]),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 20),
                child: Text(steps[i], style: t.bodyLarge?.copyWith(height: 1.5)),
              ),
            ),
          ]),
        ).reveal(index: 5 + i),
    ]);
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: .6), width: 1.5),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.lightbulb_rounded, color: AppColors.gold),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.l10n.areeshTip, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(text, style: t.bodyMedium?.copyWith(height: 1.5)),
          ]),
        ),
      ]),
    ).reveal(index: 9);
  }
}
