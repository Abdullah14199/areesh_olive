import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/store/presentation/announcement_bar.dart';
import '../../features/store/presentation/store_settings_cubit.dart';
import '../router/app_router.dart';
import '../utils/responsive.dart';
import 'common_widgets.dart';

/// Adaptive navigation: bottom bar on phones/tablets, top bar on desktop/web.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  void _go(int branch) =>
      shell.goBranch(branch, initialLocation: branch == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (context.useTopNav) {
      final items = [
        (Branch.home, l.navHome),
        (Branch.shop, l.navShop),
        (Branch.recipes, l.navRecipes),
        (Branch.benefits, l.navBenefits),
        (Branch.about, l.navAbout),
      ];
      return Scaffold(
        body: Column(
          children: [
            const _Announcement(),
            _TopNavBar(
              items: items,
              current: shell.currentIndex,
              onTap: _go,
              onAccount: () => _go(Branch.account),
              accountSelected: shell.currentIndex == Branch.account,
            ),
            Expanded(child: shell),
          ],
        ),
      );
    }

    // Phones & tablets: 5 tabs. "Our story" is reached from Home/Account.
    const tabs = [Branch.home, Branch.shop, Branch.recipes, Branch.benefits, Branch.account];
    final selected = tabs.indexOf(shell.currentIndex);
    return Scaffold(
      body: _WithAnnouncement(child: shell),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: (i) => _go(tabs[i]),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: l.navHome),
          NavigationDestination(
              icon: const Icon(Icons.storefront_outlined),
              selectedIcon: const Icon(Icons.storefront_rounded),
              label: l.navShop),
          NavigationDestination(
              icon: const Icon(Icons.restaurant_menu_outlined),
              selectedIcon: const Icon(Icons.restaurant_menu_rounded),
              label: l.navRecipes),
          NavigationDestination(
              icon: const Icon(Icons.favorite_outline_rounded),
              selectedIcon: const Icon(Icons.favorite_rounded),
              label: l.navBenefits),
          NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: l.navAccount),
        ],
      ),
    );
  }
}

class _TopNavBar extends StatelessWidget {
  const _TopNavBar({
    required this.items,
    required this.current,
    required this.onTap,
    required this.onAccount,
    required this.accountSelected,
  });

  final List<(int, String)> items;
  final int current;
  final ValueChanged<int> onTap;
  final VoidCallback onAccount;
  final bool accountSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: .5))),
        ),
        child: SafeArea(
          bottom: false,
          child: ResponsiveCenter(
            child: SizedBox(
              height: 72,
              child: Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onTap(Branch.home),
                    child: const Padding(padding: EdgeInsets.all(6), child: BrandLogo()),
                  ),
                  const SizedBox(width: 32),
                  for (final (branch, label) in items)
                    _NavLink(label: label, selected: branch == current, onTap: () => onTap(branch)),
                  const Spacer(),
                  const LanguageToggle(),
                  const CartButton(),
                  IconButton(
                    tooltip: context.l10n.navAccount,
                    onPressed: onAccount,
                    isSelected: accountSelected,
                    icon: const Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded, color: scheme.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = widget.selected || _hover;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedDefaultTextStyle(
                duration: 200.ms,
                style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: widget.selected ? FontWeight.w800 : FontWeight.w600,
                      color: active ? scheme.primary : scheme.onSurface,
                    ),
                child: Text(widget.label),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: 250.ms,
                curve: Curves.easeOutCubic,
                height: 3,
                width: widget.selected ? 24 : (_hover ? 12 : 0),
                decoration: BoxDecoration(
                  color: scheme.secondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Owner's announcement (store settings), shown above every store page.
class _Announcement extends StatelessWidget {
  const _Announcement();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<StoreSettingsCubit>().state;
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      child: settings.showAnnouncement
          ? AnnouncementBar(text: settings.announcement.of(context))
          : const SizedBox(width: double.infinity),
    );
  }
}

/// Phones: the bar sits under the status bar, and pages below it no longer
/// need their own top inset.
class _WithAnnouncement extends StatelessWidget {
  const _WithAnnouncement({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final show = context.select((StoreSettingsCubit c) => c.state.showAnnouncement);
    if (!show) return child;
    return Column(children: [
      ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: const SafeArea(bottom: false, child: _Announcement()),
      ),
      Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: child)),
    ]);
  }
}
