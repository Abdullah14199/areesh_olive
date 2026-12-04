import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/bottle_art.dart';
import '../../core/widgets/common_widgets.dart';
import '../content/content_data.dart';
import '../content/content_widgets.dart';
import '../products/presentation/bloc/products_bloc.dart';
import '../products/presentation/widgets/product_card.dart';
import '../recipes/presentation/bloc/recipes_bloc.dart';
import '../recipes/presentation/widgets/recipe_card.dart';
import '../store/presentation/store_settings_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<ProductsBloc>().add(const ProductsRequested());
          context.read<RecipesBloc>().add(const RecipesRequested());
        },
        child: CustomScrollView(
          slivers: [
            const PageAppBar(showLogo: true),
            SliverToBoxAdapter(
              child: ResponsiveCenter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: context.useTopNav ? 24 : 8),
                    const _Hero(),
                    const SizedBox(height: 20),
                    const _TrustBadges(),
                    const SizedBox(height: 40),
                    SectionHeader(
                      title: l.featuredProducts,
                      action: l.viewAll,
                      onAction: () => context.go('/shop'),
                    ),
                    const _FeaturedProducts(),
                    const SizedBox(height: 40),
                    const _BenefitsTeaser(),
                    const SizedBox(height: 40),
                    SectionHeader(
                      title: l.latestRecipes,
                      subtitle: l.recipesSubtitle,
                      action: l.viewAll,
                      onAction: () => context.go('/recipes'),
                    ),
                    const _RecipesStrip(),
                    const SizedBox(height: 40),
                    const _StoryTeaser(),
                    if (context.useTopNav) const AppFooter() else const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final compact = context.isCompact;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: .2),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(l.tagline,
              style: t.labelLarge?.copyWith(color: AppColors.goldLight, fontWeight: FontWeight.w700)),
        ).reveal(),
        const SizedBox(height: 16),
        Text(
          _or(context.select((StoreSettingsCubit c) => c.state.heroTitle.of(context)), l.heroTitle),
          style: (compact ? t.headlineMedium : t.displaySmall)?.copyWith(color: Colors.white, height: 1.2),
        ).reveal(index: 1),
        const SizedBox(height: 12),
        Text(_or(context.select((StoreSettingsCubit c) => c.state.heroSubtitle.of(context)), l.heroSubtitle), style: t.titleMedium?.copyWith(color: Colors.white70, height: 1.5)).reveal(index: 2),
        const SizedBox(height: 24),
        Wrap(spacing: 12, runSpacing: 12, children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.ink),
            onPressed: () => context.go('/shop'),
            icon: const Icon(Icons.shopping_bag_rounded),
            label: Text(l.shopNow),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
            ),
            onPressed: () => context.go('/benefits'),
            child: Text(l.discoverBenefits),
          ),
        ]).reveal(index: 3),
      ],
    );

    final bottle = SizedBox(
      height: compact ? 170 : 320,
      child: const BottleArt(oilColor: Color(0xFF9AA33A), label: 'AREESH'),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: -6, end: 6, duration: 2600.ms, curve: Curves.easeInOut)
        .animate()
        .fadeIn(duration: 600.ms)
        .scale(begin: const Offset(.85, .85), curve: Curves.easeOutBack, duration: 700.ms);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(gradient: AppColors.oliveGradient, borderRadius: BorderRadius.circular(32)),
      child: Stack(
        children: [
          PositionedDirectional(
            top: -10,
            end: compact ? -40 : 40,
            width: compact ? 200 : 360,
            height: compact ? 160 : 280,
            child: CustomPaint(painter: OliveBranchPainter(color: Colors.white.withValues(alpha: .08), leaves: 9))
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .rotate(begin: -.015, end: .015, duration: 4.seconds, curve: Curves.easeInOut),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 22 : 48),
            child: compact
                ? Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(child: text),
                    const SizedBox(width: 8),
                    bottle,
                  ])
                : Row(children: [
                    Expanded(flex: 3, child: text),
                    Expanded(flex: 2, child: Center(child: bottle)),
                  ]),
          ),
        ],
      ),
    );
  }
}

class _TrustBadges extends StatelessWidget {
  const _TrustBadges();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final badges = [
      (Icons.payments_rounded, l.codBadge, l.codBadgeSubtitle),
      (Icons.ac_unit_rounded, l.badgeColdPressed, l.badgeColdPressedSubtitle),
      (Icons.eco_rounded, l.badgeFresh, l.badgeFreshSubtitle),
      (Icons.local_shipping_rounded, l.badgeDelivery, l.badgeDeliverySubtitle),
    ];
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 840 ? 4 : 2;
      final stacked = c.maxWidth < 600; // phones: icon above text
      const gap = 12.0;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      final t = Theme.of(context).textTheme;
      return Wrap(spacing: gap, runSpacing: gap, children: [
        for (final (i, (icon, title, sub)) in badges.indexed)
          SizedBox(
            width: w,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Flex(
                  direction: stacked ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: .18),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: AppColors.gold, size: 22),
                    ),
                    SizedBox(width: 12, height: stacked ? 10 : 0),
                    Flexible(
                      fit: stacked ? FlexFit.loose : FlexFit.tight,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                          Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: t.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ).reveal(index: i + 3),
          ),
      ]);
    });
  }
}

class _FeaturedProducts extends StatelessWidget {
  const _FeaturedProducts();

  @override
  Widget build(BuildContext context) {
    final featured = context.select((ProductsBloc b) => b.state.featured);
    if (featured.isEmpty) return const SizedBox(height: 300, child: LoadingView());

    if (context.isCompact) {
      return SizedBox(
        height: 340,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: featured.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, i) =>
              SizedBox(width: 196, child: ProductCard(product: featured[i], heroPrefix: 'home')).reveal(index: i),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: featured.length.clamp(0, context.gridColumns()),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: context.gridColumns(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: .62,
      ),
      itemBuilder: (_, i) => ProductCard(product: featured[i], heroPrefix: 'home').reveal(index: i),
    );
  }
}

class _BenefitsTeaser extends StatelessWidget {
  const _BenefitsTeaser();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l.benefitsTitle,
          subtitle: l.benefitsSubtitle,
          action: l.viewAll,
          onAction: () => context.go('/benefits'),
        ),
        ContentGrid(items: ContentData.benefits.take(3).toList(), minTileWidth: 300),
      ],
    );
  }
}

class _RecipesStrip extends StatelessWidget {
  const _RecipesStrip();

  @override
  Widget build(BuildContext context) {
    final recipes = context.select((RecipesBloc b) => b.state.recipes);
    if (recipes.isEmpty) return const SizedBox(height: 280, child: LoadingView());
    return SizedBox(
      height: 300,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: recipes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) =>
            SizedBox(width: context.isCompact ? 240 : 280, child: RecipeCard(recipe: recipes[i])).reveal(index: i),
      ),
    );
  }
}

class _StoryTeaser extends StatelessWidget {
  const _StoryTeaser();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/about'),
        child: Container(
          padding: EdgeInsets.all(context.isCompact ? 20 : 36),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.gold.withValues(alpha: .25), AppColors.gold.withValues(alpha: .05)],
            ),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.aboutTitle.toUpperCase(),
                    style: t.labelLarge?.copyWith(color: AppColors.gold, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(l.storyTeaser, style: t.headlineSmall),
                const SizedBox(height: 8),
                Text(ContentData.storyBody.first.of(context),
                    maxLines: 3, overflow: TextOverflow.ellipsis, style: t.bodyMedium?.copyWith(height: 1.5)),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: () => context.go('/about'),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(l.readOurStory),
                ),
              ]),
            ),
            if (!context.isCompact) ...[
              const SizedBox(width: 32),
              SizedBox(
                width: 200,
                height: 160,
                child: CustomPaint(painter: OliveBranchPainter(color: AppColors.olive.withValues(alpha: .6))),
              ),
            ],
          ]),
        ),
      ),
    ).reveal();
  }
}

/// Owner text from the dashboard, or the built-in fallback when empty.
String _or(String custom, String fallback) => custom.trim().isEmpty ? fallback : custom;
