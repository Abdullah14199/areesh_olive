import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/bottle_art.dart';
import '../../core/widgets/common_widgets.dart';
import 'content_data.dart';

/// Big gradient banner used at the top of editorial pages.
class ContentHero extends StatelessWidget {
  const ContentHero({super.key, required this.title, required this.subtitle, required this.icon});
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.isCompact ? 24 : 48),
      decoration: BoxDecoration(gradient: AppColors.oliveGradient, borderRadius: BorderRadius.circular(28)),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            end: -20,
            bottom: -30,
            width: 220,
            height: 160,
            child: CustomPaint(painter: OliveBranchPainter(color: Colors.white.withValues(alpha: .12)))
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .rotate(begin: -.01, end: .01, duration: 3.seconds),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.goldLight, size: 36).animate().scale(curve: Curves.elasticOut, duration: 900.ms),
              const SizedBox(height: 16),
              Text(title,
                      style: (context.isCompact ? t.headlineMedium : t.displaySmall)
                          ?.copyWith(color: Colors.white))
                  .reveal(index: 1),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Text(subtitle, style: t.titleMedium?.copyWith(color: Colors.white70, height: 1.5)),
              ).reveal(index: 2),
            ],
          ),
        ],
      ),
    );
  }
}

/// Responsive grid of [ContentItem] cards.
class ContentGrid extends StatelessWidget {
  const ContentGrid({super.key, required this.items, this.minTileWidth = 300, this.accent});
  final List<ContentItem> items;
  final double minTileWidth;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = (c.maxWidth / minTileWidth).floor().clamp(1, 4);
      const gap = 16.0;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var i = 0; i < items.length; i++)
            SizedBox(width: w, child: ContentCard(item: items[i], accent: accent).reveal(index: i)),
        ],
      );
    });
  }
}

class ContentCard extends StatelessWidget {
  const ContentCard({super.key, required this.item, this.accent});
  final ContentItem item;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final color = accent ?? Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)),
                child: Icon(item.icon, color: color),
              ),
              const Spacer(),
              if (item.stat != null)
                Text(item.stat!.of(context),
                    style: t.headlineSmall?.copyWith(color: AppColors.gold, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 16),
            Text(item.title.of(context), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(item.body.of(context), style: t.bodyMedium?.copyWith(height: 1.55)),
          ],
        ),
      ),
    );
  }
}

/// Numbered journey / timeline: horizontal on wide screens, vertical on phones.
class JourneyTimeline extends StatelessWidget {
  const JourneyTimeline({super.key, required this.steps});
  final List<ContentItem> steps;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    Widget dot(int i) => Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(gradient: AppColors.goldGradient, shape: BoxShape.circle),
          child: Icon(steps[i].icon, color: AppColors.oliveDark),
        ).animate(delay: (150 * i).ms).scale(curve: Curves.elasticOut, duration: 800.ms);

    if (context.isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++)
            Expanded(
              child: Column(children: [
                Row(children: [
                  Expanded(child: Divider(color: i == 0 ? Colors.transparent : scheme.secondary, thickness: 2)),
                  dot(i),
                  Expanded(
                      child: Divider(
                          color: i == steps.length - 1 ? Colors.transparent : scheme.secondary, thickness: 2)),
                ]),
                const SizedBox(height: 12),
                Text(steps[i].title.of(context),
                    textAlign: TextAlign.center, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(steps[i].body.of(context), textAlign: TextAlign.center, style: t.bodySmall),
                ),
              ]).reveal(index: i),
            ),
        ],
      );
    }
    return Column(children: [
      for (var i = 0; i < steps.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Column(children: [
              dot(i),
              if (i < steps.length - 1) Expanded(child: Container(width: 2, color: scheme.secondary)),
            ]),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(steps[i].title.of(context), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(steps[i].body.of(context), style: t.bodyMedium),
                ]),
              ),
            ),
          ]),
        ).reveal(index: i),
    ]);
  }
}

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(children: [
        const BrandLogo(),
        const SizedBox(height: 8),
        Text(context.l10n.tagline, style: t.bodyMedium, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(context.l10n.footerRights(DateTime.now().year), style: t.bodySmall, textAlign: TextAlign.center),
      ]),
    );
  }
}
