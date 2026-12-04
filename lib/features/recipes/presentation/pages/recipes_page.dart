import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../bloc/recipes_bloc.dart';
import '../widgets/recipe_card.dart';

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: BlocBuilder<RecipesBloc, RecipesState>(
        builder: (context, state) => CustomScrollView(
          slivers: [
            PageAppBar(title: l.recipesTitle),
            SliverResponsive(
              sliver: SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 20),
                  child: SectionHeader(title: l.recipesTitle, subtitle: l.recipesSubtitle).reveal(),
                ),
              ),
            ),
            if (state.status != LoadStatus.success && state.recipes.isEmpty)
              const SliverFillRemaining(child: LoadingView())
            else
              SliverResponsive(
                sliver: SliverGrid.builder(
                  itemCount: state.recipes.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: context.gridColumns(minTileWidth: 280).clamp(1, 4),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: context.isCompact ? .74 : .82,
                  ),
                  itemBuilder: (_, i) => RecipeCard(recipe: state.recipes[i]).reveal(index: i),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}
