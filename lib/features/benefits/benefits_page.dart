import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/common_widgets.dart';
import '../content/content_data.dart';
import '../content/content_widgets.dart';

class BenefitsPage extends StatelessWidget {
  const BenefitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          PageAppBar(title: l.navBenefits),
          SliverToBoxAdapter(
            child: ResponsiveCenter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  ContentHero(
                    title: l.benefitsTitle,
                    subtitle: l.benefitsSubtitle,
                    icon: Icons.favorite_rounded,
                  ),
                  const SizedBox(height: 32),
                  const ContentGrid(items: ContentData.benefits),
                  const SizedBox(height: 40),
                  SectionHeader(title: ContentData.storageTitle.of(context)),
                  const ContentGrid(items: ContentData.storageTips, minTileWidth: 260, accent: AppColors.gold),
                  const SizedBox(height: 24),
                  Row(children: [
                    Icon(Icons.info_outline_rounded, size: 18, color: t.bodySmall?.color),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l.healthNote, style: t.bodySmall)),
                  ]),
                  const SizedBox(height: 32),
                  Center(
                    child: FilledButton.icon(
                      onPressed: () => context.go('/shop'),
                      icon: const Icon(Icons.storefront_rounded),
                      label: Text(l.shopNow),
                    ),
                  ),
                  if (context.useTopNav) const AppFooter() else const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
