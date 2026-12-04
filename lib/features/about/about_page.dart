import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/common_widgets.dart';
import '../content/content_data.dart';
import '../content/content_widgets.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: context.useTopNav ? null : AppBar(title: Text(l.navAbout), actions: const [LanguageToggle(), CartButton()]),
      body: SingleChildScrollView(
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: context.useTopNav ? 24 : 8),
              ContentHero(
                title: ContentData.storyTitle.of(context),
                subtitle: l.storyTeaser,
                icon: Icons.auto_stories_rounded,
              ),
              const SizedBox(height: 32),
              SectionHeader(title: l.aboutTitle),
              for (final (i, p) in ContentData.storyBody.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(p.of(context), style: t.bodyLarge?.copyWith(height: 1.75)),
                ).reveal(index: i),
              const SizedBox(height: 32),
              SectionHeader(title: l.ourValues),
              const ContentGrid(items: ContentData.values, minTileWidth: 260),
              const SizedBox(height: 48),
              SectionHeader(title: l.ourJourney),
              const JourneyTimeline(steps: ContentData.journey),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(children: [
                  Text(l.tagline, style: t.headlineSmall, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
                    FilledButton(onPressed: () => context.go('/shop'), child: Text(l.shopNow)),
                    OutlinedButton(onPressed: () => context.go('/recipes'), child: Text(l.navRecipes)),
                  ]),
                ]),
              ).reveal(),
              if (context.useTopNav) const AppFooter() else const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
