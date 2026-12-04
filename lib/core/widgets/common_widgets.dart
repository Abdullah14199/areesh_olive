import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../features/cart/presentation/bloc/cart_bloc.dart';
import '../../features/products/domain/entities/product.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../error/failures.dart';
import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import 'bottle_art.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get langCode => Localizations.localeOf(this).languageCode;

  /// "1,250 EGP" / "١٬٢٥٠ ج.م"
  String money(num value) => l10n.price(amount(value));

  /// Number without currency, e.g. "1,250". Western digits in both
  /// languages (as most Egyptian stores do) so prices, sizes and times match.
  String amount(num value) {
    final f = NumberFormat.decimalPattern('en');
    f.maximumFractionDigits = 0;
    return f.format(value);
  }

  String failureText(Failure? f) => switch (f?.code) {
        'network' => l10n.errorNetwork,
        'wrong-credentials' => l10n.errorWrongCredentials,
        'email-in-use' => l10n.errorEmailInUse,
        'weak-password' => l10n.errorWeakPassword,
        'too-many-requests' => l10n.errorTooManyRequests,
        'firebase-not-configured' => l10n.errorFirebaseNotConfigured,
        'permission-denied' => l10n.errorPermission,
        'voucher-used' || 'voucher-not-found' || 'voucher-inactive' || 'voucher-expired' ||
        'voucher-exhausted' || 'voucher-min-order' =>
          voucherFailureText(f!),
        _ => l10n.errorGeneric,
      };

  String voucherFailureText(Failure f) => switch (f.code) {
        'voucher-not-found' => l10n.voucherNotFound,
        'voucher-inactive' || 'voucher-expired' => l10n.voucherExpired,
        'voucher-exhausted' => l10n.voucherExhausted,
        'voucher-used' => l10n.voucherUsed,
        'voucher-min-order' => l10n.voucherMinOrder(amount(double.tryParse(f.details ?? '') ?? 0)),
        _ => failureText(f),
      };

  void showSnack(String message, {IconData icon = Icons.check_circle_rounded}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(children: [
          Icon(icon, color: Theme.of(this).colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ]),
        duration: const Duration(seconds: 2),
      ));
  }
}

/// Fade + slide entrance used throughout the app. Stagger with [index].
extension RevealX on Widget {
  Widget reveal({int index = 0, double dy = .12}) => animate(
        delay: Duration(milliseconds: 60 * index.clamp(0, 10)),
      ).fadeIn(duration: 450.ms, curve: Curves.easeOut).slideY(
            begin: dy,
            end: 0,
            duration: 450.ms,
            curve: Curves.easeOutCubic,
          );
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.light = false, this.compact = false});
  final bool light;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = light ? Colors.white : Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(gradient: AppColors.oliveGradient, shape: BoxShape.circle),
          child: const Icon(Icons.eco_rounded, color: AppColors.goldLight, size: 22),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          Text(
            context.l10n.appName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
          ),
        ],
      ],
    );
  }
}

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select((CartBloc b) => b.state.count);
    return IconButton(
      tooltip: context.l10n.navCart,
      onPressed: () => context.push('/cart'),
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: AppColors.gold,
        textColor: AppColors.ink,
        label: Text('$count')
            .animate(key: ValueKey(count))
            .scale(begin: const Offset(.4, .4), curve: Curves.elasticOut, duration: 600.ms),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.select((SettingsCubit c) => c.state.isArabic);
    return TextButton(
      onPressed: () => context.read<SettingsCubit>().toggleLocale(),
      style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
      child: AnimatedSwitcher(
        duration: 250.ms,
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: Text(
          isAr ? 'EN' : 'ع',
          key: ValueKey(isAr),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
    );
  }
}

/// App bar for tab pages. Hidden on desktop where the top nav is shown.
class PageAppBar extends StatelessWidget {
  const PageAppBar({super.key, this.title, this.showLogo = false});
  final String? title;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    if (context.useTopNav) return const SliverToBoxAdapter(child: SizedBox(height: 8));
    return SliverAppBar(
      floating: true,
      snap: true,
      title: showLogo ? const BrandLogo() : Text(title ?? ''),
      actions: const [LanguageToggle(), CartButton(), SizedBox(width: 4)],
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.action, this.onAction});
  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.isCompact ? t.headlineSmall : t.headlineMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: t.bodyMedium?.copyWith(color: t.bodySmall?.color)),
                ],
              ],
            ),
          ),
          if (action != null)
            TextButton.icon(
              onPressed: onAction,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(action!),
            ),
        ],
      ),
    );
  }
}

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.product, this.borderRadius = 20});
  final Product product;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final oil = Color(product.accentColor);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final art = Padding(
      padding: const EdgeInsets.all(18),
      child: Center(child: BottleArt(oilColor: oil, label: product.volumeMl >= 1000 ? '1L' : '${product.volumeMl}')),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -.2),
            radius: 1,
            colors: [
              Color.lerp(oil, dark ? AppColors.nightCard : Colors.white, .7)!,
              dark ? AppColors.nightCard : AppColors.sandDark,
            ],
          ),
        ),
        child: product.imageUrl == null
            ? art
            : Image.network(
                product.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => art,
                loadingBuilder: (c, child, p) => p == null ? child : art,
              ),
      ),
    );
  }
}

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 20});
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          AnimatedSwitcher(
            duration: 200.ms,
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: SizedBox(
              key: ValueKey(value),
              width: 28,
              child: Text('$value',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator()),
      );
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: scheme.secondary.withValues(alpha: .18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: scheme.primary),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(begin: -4, end: 4, duration: 1600.ms, curve: Curves.easeInOut),
            const SizedBox(height: 24),
            Text(title, style: t.titleLarge, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, style: t.bodyMedium, textAlign: TextAlign.center),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ).reveal(),
      ),
    );
  }
}

/// Small pill used for meta info (time, servings, status …).
class InfoPill extends StatelessWidget {
  const InfoPill({super.key, required this.icon, required this.label, this.color});
  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: c),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    );
  }
}
