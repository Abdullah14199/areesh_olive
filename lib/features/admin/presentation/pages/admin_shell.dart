import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../orders/domain/order_domain.dart';
import '../admin_cubits.dart';
import '../admin_ui.dart';

class _Section {
  const _Section(this.path, this.icon, this.selectedIcon, this.en, this.ar);
  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String en;
  final String ar;
}

const _sections = [
  _Section('/admin', Icons.insights_outlined, Icons.insights_rounded, 'Overview', 'نظرة عامة'),
  _Section('/admin/orders', Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Orders', 'الطلبات'),
  _Section('/admin/products', Icons.inventory_2_outlined, Icons.inventory_2_rounded, 'Products', 'المنتجات'),
  _Section('/admin/vouchers', Icons.local_offer_outlined, Icons.local_offer_rounded, 'Vouchers', 'الكوبونات'),
  _Section('/admin/customers', Icons.people_outline_rounded, Icons.people_rounded, 'Customers', 'العملاء'),
  _Section('/admin/recipes', Icons.restaurant_menu_outlined, Icons.restaurant_menu_rounded, 'Recipes', 'الوصفات'),
  _Section('/admin/settings', Icons.tune_outlined, Icons.tune_rounded, 'Store settings', 'إعدادات المتجر'),
];

/// Number of sections shown in the phone bottom bar (the rest are in "More").
const _bottomCount = 4;

/// Layout + live data for every dashboard page.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.location, required this.child});
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc b) => b.state.user);
    if (user == null || !user.isAdmin) return const _NotAllowed();

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AdminOrdersCubit(sl())),
        BlocProvider(create: (_) => AdminProductsCubit(sl())),
        BlocProvider(create: (_) => AdminRecipesCubit(sl())),
        BlocProvider(create: (_) => AdminVouchersCubit(sl())),
        BlocProvider(create: (_) => AdminCustomersCubit(sl())),
        BlocProvider(create: (_) => AnalyticsRangeCubit()),
      ],
      child: _AdminLayout(location: location, child: child),
    );
  }
}

class _AdminLayout extends StatelessWidget {
  const _AdminLayout({required this.location, required this.child});
  final String location;
  final Widget child;

  int get _index {
    var best = 0;
    for (var i = 0; i < _sections.length; i++) {
      final p = _sections[i].path;
      if (location == p || location.startsWith('$p/')) {
        if (p.length > _sections[best].path.length || best == 0) best = i;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pending = context.select(
      (AdminOrdersCubit c) => c.state.items.where((o) => o.status == OrderStatus.pending).length,
    );
    final scheme = Theme.of(context).colorScheme;
    final bg = Color.alphaBlend(scheme.primary.withValues(alpha: .03), scheme.surface);

    Widget icon(int i, {bool selected = false}) {
      final s = _sections[i];
      final ic = Icon(selected ? s.selectedIcon : s.icon);
      if (i == 1 && pending > 0) return Badge(label: Text('$pending'), child: ic);
      return ic;
    }

    if (width >= 720) {
      final extended = width >= 1100;
      return Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Row(children: [
            NavigationRail(
              extended: extended,
              minExtendedWidth: 230,
              selectedIndex: _index,
              onDestinationSelected: (i) => context.go(_sections[i].path),
              labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: extended
                    ? const BrandLogo()
                    : const BrandLogo(compact: true),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _RailFooter(extended: extended),
                  ),
                ),
              ),
              destinations: [
                for (var i = 0; i < _sections.length; i++)
                  NavigationRailDestination(
                    icon: icon(i),
                    selectedIcon: icon(i, selected: true),
                    label: Text(context.tr(_sections[i].en, _sections[i].ar)),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ]),
        ),
      );
    }

    // Phones: app bar + bottom bar for the main sections, the rest in "More".
    final idx = _index;
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(context.tr(_sections[idx].en, _sections[idx].ar)),
        actions: const [LanguageToggle(), SizedBox(width: 4)],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(children: [
            const Padding(padding: EdgeInsets.all(20), child: BrandLogo()),
            for (var i = 0; i < _sections.length; i++)
              ListTile(
                leading: icon(i, selected: i == idx),
                title: Text(context.tr(_sections[i].en, _sections[i].ar)),
                selected: i == idx,
                onTap: () {
                  Navigator.pop(context);
                  context.go(_sections[i].path);
                },
              ),
            const Divider(),
            const _RailFooter(extended: true, inDrawer: true),
          ]),
        ),
      ),
      body: child,
      bottomNavigationBar: Builder(
        builder: (context) => NavigationBar(
        selectedIndex: idx < _bottomCount ? idx : _bottomCount,
        onDestinationSelected: (i) {
          if (i == _bottomCount) {
            Scaffold.of(context).openDrawer();
          } else {
            context.go(_sections[i].path);
          }
        },
        destinations: [
          for (var i = 0; i < _bottomCount; i++)
            NavigationDestination(
              icon: icon(i),
              selectedIcon: icon(i, selected: true),
              label: context.tr(_sections[i].en, _sections[i].ar),
            ),
          NavigationDestination(icon: const Icon(Icons.menu_rounded), label: context.tr('More', 'المزيد')),
        ],
        ),
      ),
    );
  }
}

class _RailFooter extends StatelessWidget {
  const _RailFooter({required this.extended, this.inDrawer = false});
  final bool extended;
  final bool inDrawer;

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.storefront_rounded, context.tr('View store', 'عرض المتجر'), () => context.go('/')),
      (Icons.logout_rounded, context.tr('Sign out', 'تسجيل الخروج'), () {
        context.read<AuthBloc>().add(const AuthSignOutRequested());
        context.go('/');
      }),
    ];
    if (extended) {
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (!inDrawer) const Padding(padding: EdgeInsetsDirectional.only(start: 12), child: LanguageToggle()),
        for (final (ic, label, onTap) in items)
          SizedBox(
            width: inDrawer ? null : 230,
            child: ListTile(leading: Icon(ic), title: Text(label), onTap: onTap, dense: true),
          ),
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      const LanguageToggle(),
      for (final (ic, label, onTap) in items) IconButton(tooltip: label, icon: Icon(ic), onPressed: onTap),
    ]);
  }
}

class _NotAllowed extends StatelessWidget {
  const _NotAllowed();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: EmptyView(
          icon: Icons.lock_outline_rounded,
          title: context.tr(
            'This area is for the store owner only.',
            'هذه المنطقة لمالك المتجر فقط.',
          ),
          actionLabel: context.tr('Back to store', 'العودة للمتجر'),
          onAction: () => context.go('/'),
        ),
      );
}
