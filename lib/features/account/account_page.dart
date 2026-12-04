import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/common_widgets.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import '../settings/presentation/cubit/settings_cubit.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final auth = context.watch<AuthBloc>().state;
    final settings = context.watch<SettingsCubit>().state;
    final user = auth.user;
    var i = 0;
    Widget r(Widget w) => w.reveal(index: i++);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          PageAppBar(title: l.navAccount),
          SliverToBoxAdapter(
            child: ResponsiveCenter(
              maxWidth: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  r(Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppColors.oliveGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.gold,
                        child: Text(
                          user == null ? '?' : user.firstName.characters.first.toUpperCase(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.ink),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.hello(user?.firstName ?? l.guest),
                              style: t.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          if (user != null)
                            Text(user.email, style: t.bodyMedium?.copyWith(color: Colors.white70)),
                        ]),
                      ),
                    ]),
                  )),
                  const SizedBox(height: 16),
                  if (user == null)
                    r(Row(children: [
                      Expanded(child: FilledButton(onPressed: () => context.push('/login'), child: Text(l.signIn))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: OutlinedButton(onPressed: () => context.push('/register'), child: Text(l.signUp))),
                    ])),
                  const SizedBox(height: 8),
                  if (user?.isAdmin ?? false) ...[
                    r(Card(
                      color: AppColors.gold.withValues(alpha: .18),
                      child: ListTile(
                        leading: const Icon(Icons.space_dashboard_rounded, color: AppColors.oliveDark),
                        title: Text(l.ownerDashboard, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(l.ownerDashboardSubtitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.go('/admin'),
                      ),
                    )),
                    const SizedBox(height: 8),
                  ],
                  r(_Group(children: [
                    if (user != null)
                      _Tile(icon: Icons.receipt_long_rounded, title: l.myOrders, onTap: () => context.go('/account/orders')),
                    _Tile(icon: Icons.shopping_bag_outlined, title: l.navCart, onTap: () => context.push('/cart')),
                    _Tile(icon: Icons.auto_stories_rounded, title: l.navAbout, onTap: () => context.go('/about')),
                    _Tile(icon: Icons.favorite_outline_rounded, title: l.navBenefits, onTap: () => context.go('/benefits')),
                  ])),
                  const SizedBox(height: 24),
                  r(Text(l.settings, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                  const SizedBox(height: 12),
                  r(_Group(children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.language, style: t.labelLarge),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            segments: [
                              ButtonSegment(value: 'en', label: Text(l.english)),
                              ButtonSegment(value: 'ar', label: Text(l.arabic)),
                            ],
                            selected: {settings.locale.languageCode},
                            onSelectionChanged: (s) =>
                                context.read<SettingsCubit>().setLocale(Locale(s.first)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(l.theme, style: t.labelLarge),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            segments: [
                              ButtonSegment(
                                  value: ThemeMode.light,
                                  icon: const Icon(Icons.light_mode_outlined),
                                  label: Text(l.themeLight)),
                              ButtonSegment(
                                  value: ThemeMode.system,
                                  icon: const Icon(Icons.brightness_auto_outlined),
                                  label: Text(l.themeSystem)),
                              ButtonSegment(
                                  value: ThemeMode.dark,
                                  icon: const Icon(Icons.dark_mode_outlined),
                                  label: Text(l.themeDark)),
                            ],
                            selected: {settings.themeMode},
                            onSelectionChanged: (s) => context.read<SettingsCubit>().setThemeMode(s.first),
                          ),
                        ),
                      ]),
                    ),
                  ])),
                  if (user != null) ...[
                    const SizedBox(height: 24),
                    r(OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      onPressed: () => context.read<AuthBloc>().add(const AuthSignOutRequested()),
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(l.signOut),
                    )),
                  ],
                  SizedBox(height: context.gutter * 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 56),
            children[i],
          ],
        ]),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      );
}
