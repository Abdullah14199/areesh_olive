import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../bloc/products_bloc.dart';
import '../widgets/product_card.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: BlocBuilder<ProductsBloc, ProductsState>(
        builder: (context, state) {
          final visible = state.visible;
          return CustomScrollView(
            slivers: [
              PageAppBar(title: l.navShop),
              SliverResponsive(
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (context.useTopNav) ...[
                        const SizedBox(height: 24),
                        Text(l.featuredProducts, style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 16),
                      ],
                      TextField(
                        onChanged: (q) => context.read<ProductsBloc>().add(ProductsQueryChanged(q)),
                        decoration: InputDecoration(
                          hintText: l.searchHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                        ),
                      ).reveal(),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 44,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _CategoryChip(
                              label: l.all,
                              selected: state.categoryId == null,
                              onTap: () =>
                                  context.read<ProductsBloc>().add(const ProductsCategorySelected(null)),
                            ),
                            for (final p in state.categoryRepresentatives)
                              _CategoryChip(
                                label: p.category.of(context),
                                selected: state.categoryId == p.categoryId,
                                onTap: () => context
                                    .read<ProductsBloc>()
                                    .add(ProductsCategorySelected(p.categoryId)),
                              ),
                          ],
                        ),
                      ).reveal(index: 1),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              if (state.status == LoadStatus.loading || state.status == LoadStatus.initial)
                const SliverFillRemaining(child: LoadingView())
              else if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyView(icon: Icons.search_off_rounded, title: l.noProducts),
                )
              else
                SliverResponsive(
                  sliver: SliverGrid.builder(
                    itemCount: visible.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: context.gridColumns(),
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: .58,
                    ),
                    itemBuilder: (_, i) => ProductCard(
                      key: ValueKey(visible[i].id),
                      product: visible[i],
                      heroPrefix: 'shop',
                    ).reveal(index: i),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
          showCheckmark: false,
        ),
      );
}
