import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/bottle_art.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/recipe_domain.dart';

String difficultyLabel(BuildContext context, Difficulty d) => switch (d) {
      Difficulty.easy => context.l10n.difficultyEasy,
      Difficulty.medium => context.l10n.difficultyMedium,
      Difficulty.hard => context.l10n.difficultyHard,
    };

/// Illustrated header for a recipe (photo if provided, else artwork).
class RecipeArt extends StatelessWidget {
  const RecipeArt({super.key, required this.recipe, this.iconSize = 56});
  final Recipe recipe;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final c1 = Color(recipe.colors.first);
    final c2 = Color(recipe.colors.length > 1 ? recipe.colors[1] : recipe.colors.first);
    final art = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c1, c2], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: OliveBranchPainter(color: Colors.white.withValues(alpha: .14))),
          ),
          Center(
            child: Container(
              padding: EdgeInsets.all(iconSize * .35),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), shape: BoxShape.circle),
              child: Icon(Icons.restaurant_rounded, size: iconSize, color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (recipe.imageUrl == null) return art;
    return Image.network(recipe.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => art);
  }
}

class RecipeCard extends StatefulWidget {
  const RecipeCard({super.key, required this.recipe});
  final Recipe recipe;

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    final t = Theme.of(context).textTheme;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        duration: 200.ms,
        scale: _hover ? 1.02 : 1,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.go('/recipes/${r.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Artwork absorbs whatever height is left; the text below always
                // gets its natural height, so it can never overflow the card.
                Expanded(child: Hero(tag: 'recipe-${r.id}', child: RecipeArt(recipe: r))),
                Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.title.of(context),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.25)),
                        const SizedBox(height: 4),
                        Text(r.summary.of(context),
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: t.bodySmall),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, runSpacing: 4, children: [
                          InfoPill(icon: Icons.schedule_rounded, label: context.l10n.minutes(r.minutes)),
                          InfoPill(
                            icon: Icons.signal_cellular_alt_rounded,
                            label: difficultyLabel(context, r.difficulty),
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ]),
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
