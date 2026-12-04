import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/localization/localized_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../orders/domain/order_domain.dart';
import '../../domain/sales_analytics.dart';
import '../admin_ui.dart';

/// Scrollable dashboard page with a title row and optional actions.
class AdminPage extends StatelessWidget {
  const AdminPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
    this.floatingActionButton,
    this.maxWidth = 1200,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;
  final Widget? floatingActionButton;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final pad = MediaQuery.sizeOf(context).width < 600 ? 16.0 : 28.0;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: floatingActionButton,
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 0),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 12,
                    spacing: 12,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        Text(title, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(subtitle!, style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        ],
                      ]),
                      if (actions.isNotEmpty) Wrap(spacing: 8, runSpacing: 8, children: actions),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, 20, pad, pad + 72),
            sliver: SliverList.list(
              children: [
                for (final c in children)
                  Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: c)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Titled card used for every dashboard block.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.title, this.trailing, this.padding = const EdgeInsets.all(16)});
  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Row(children: [
                Expanded(
                  child: Text(title!, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                ),
                if (trailing != null) trailing!,
              ]),
              const SizedBox(height: 12),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color = AppColors.olive,
    this.footnote,
    this.footnoteColor,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String? footnote;
  final Color? footnoteColor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ),
            ]),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(value, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            ),
            if (footnote != null) ...[
              const SizedBox(height: 4),
              Text(footnote!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(
                    color: footnoteColor ?? Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

/// Responsive grid of fixed-height tiles (stat cards).
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.children, this.minTileWidth = 200, this.spacing = 12});
  final List<Widget> children;
  final double minTileWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = math.max(2, (c.maxWidth / minTileWidth).floor());
      final w = (c.maxWidth - spacing * (cols - 1)) / cols;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [for (final child in children) SizedBox(width: w, child: child)],
      );
    });
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.dense = false});
  final OrderStatus status;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = orderStatusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 10, vertical: dense ? 3 : 5),
      decoration: BoxDecoration(color: c.withValues(alpha: .14), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(orderStatusIcon(status), size: dense ? 13 : 15, color: c),
        const SizedBox(width: 5),
        Text(context.orderStatusLabel(status),
            style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: dense ? 11.5 : 12.5)),
      ]),
    );
  }
}

/// Bar chart of revenue per day / month with tap-to-inspect tooltips.
class RevenueChart extends StatelessWidget {
  const RevenueChart({super.key, required this.points, required this.byMonth, this.height = 220});
  final List<RevenuePoint> points;
  final bool byMonth;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    if (points.isEmpty) return SizedBox(height: height);
    final maxRevenue = points.map((p) => p.revenue).fold<double>(0, math.max);
    final fmt = DateFormat(byMonth ? 'MMM yy' : 'd MMM', 'en');
    final labelEvery = math.max(1, (points.length / 6).ceil());

    return SizedBox(
      height: height,
      child: Column(children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < points.length; i++)
                Expanded(
                  child: Tooltip(
                    triggerMode: TooltipTriggerMode.tap,
                    message: '${fmt.format(points[i].start)}\n'
                        '${context.money(points[i].revenue)} · ${points[i].orders} ${context.tr('orders', 'طلب')}',
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: points.length > 40 ? .5 : 2),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: maxRevenue == 0 ? .01 : math.max(.01, points[i].revenue / maxRevenue),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [scheme.primary, AppColors.gold],
                              ),
                            ),
                          ),
                        )
                            .animate(delay: (8 * i).ms)
                            .scaleY(begin: 0, end: 1, alignment: Alignment.bottomCenter, duration: 500.ms, curve: Curves.easeOutCubic),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        const SizedBox(height: 6),
        Row(children: [
          for (var i = 0; i < points.length; i++)
            Expanded(
              child: i % labelEvery == 0
                  ? Text(fmt.format(points[i].start),
                      maxLines: 1,
                      overflow: TextOverflow.visible,
                      softWrap: false,
                      style: t.labelSmall?.copyWith(color: scheme.onSurfaceVariant))
                  : const SizedBox.shrink(),
            ),
        ]),
      ]),
    );
  }
}

/// Horizontal share bar: "label ───── value".
class ShareBar extends StatelessWidget {
  const ShareBar({super.key, required this.label, required this.value, required this.fraction, this.color, this.leading});
  final String label;
  final String value;
  final double fraction;
  final Color? color;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: fraction.clamp(0, 1)),
            duration: 600.ms,
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => LinearProgressIndicator(
              value: v,
              minHeight: 8,
              color: c,
              backgroundColor: c.withValues(alpha: .12),
            ),
          ),
        ),
      ]),
    );
  }
}

/// English + Arabic text inputs for one piece of content.
class BilingualField extends StatelessWidget {
  const BilingualField({
    super.key,
    required this.label,
    required this.en,
    required this.ar,
    this.maxLines = 1,
    this.required = false,
    this.hint,
  });
  final String label;
  final TextEditingController en;
  final TextEditingController ar;
  final int maxLines;
  final bool required;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    String? validator(String? v) =>
        required && (v == null || v.trim().isEmpty) ? context.tr('Required', 'مطلوب') : null;
    final enField = TextFormField(
      controller: en,
      maxLines: maxLines,
      minLines: 1,
      textDirection: TextDirection.ltr,
      validator: validator,
      decoration: InputDecoration(labelText: '$label · English', hintText: hint, alignLabelWithHint: true),
    );
    final arField = TextFormField(
      controller: ar,
      maxLines: maxLines,
      minLines: 1,
      textDirection: TextDirection.rtl,
      validator: validator,
      decoration: InputDecoration(labelText: '$label · العربية', alignLabelWithHint: true),
    );
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 560) {
        return Column(children: [enField, const SizedBox(height: 10), arField]);
      }
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: enField),
        const SizedBox(width: 12),
        Expanded(child: arField),
      ]);
    });
  }
}

/// Controllers for a [LocalizedText] field.
class LocalizedControllers {
  LocalizedControllers([LocalizedText? v])
      : en = TextEditingController(text: v?.en ?? ''),
        ar = TextEditingController(text: v?.ar ?? '');
  final TextEditingController en;
  final TextEditingController ar;

  LocalizedText get value {
    final e = en.text.trim(), a = ar.text.trim();
    return LocalizedText(e.isEmpty ? a : e, a.isEmpty ? e : a);
  }

  /// One item per line, e.g. highlights / ingredients / steps.
  List<LocalizedText> get lines {
    final e = en.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    final a = ar.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    final n = math.max(e.length, a.length);
    return [
      for (var i = 0; i < n; i++)
        LocalizedText(i < e.length ? e[i] : a[i], i < a.length ? a[i] : e[i]),
    ];
  }

  static LocalizedControllers fromLines(List<LocalizedText> items) => LocalizedControllers(
        LocalizedText(items.map((i) => i.en).join('\n'), items.map((i) => i.ar).join('\n')),
      );

  void dispose() {
    en.dispose();
    ar.dispose();
  }
}

/// Section heading inside an editor form.
class FormSection extends StatelessWidget {
  const FormSection(this.title, {super.key, this.icon});
  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: Row(children: [
          if (icon != null) ...[Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8)],
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        ]),
      );
}

/// Shown when a list has nothing yet.
class AdminEmpty extends StatelessWidget {
  const AdminEmpty({super.key, required this.icon, required this.message, this.action});
  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ]),
      );
}
