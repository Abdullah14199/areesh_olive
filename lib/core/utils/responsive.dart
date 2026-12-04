import 'package:flutter/material.dart';

enum ScreenSize { compact, medium, expanded, large }

/// Breakpoints follow Material 3 window size classes.
extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  ScreenSize get screenSize {
    final w = screenWidth;
    if (w < 600) return ScreenSize.compact;
    if (w < 840) return ScreenSize.medium;
    if (w < 1200) return ScreenSize.expanded;
    return ScreenSize.large;
  }

  bool get isCompact => screenSize == ScreenSize.compact;
  bool get isWide => screenWidth >= 840;

  /// Desktop/web layout with a top navigation bar instead of bottom tabs.
  bool get useTopNav => screenWidth >= 1024;

  /// Horizontal page gutter that grows with the screen.
  double get gutter => switch (screenSize) {
        ScreenSize.compact => 16,
        ScreenSize.medium => 24,
        ScreenSize.expanded => 32,
        ScreenSize.large => 48,
      };

  /// Number of grid columns for product / recipe cards.
  int gridColumns({double minTileWidth = 220}) {
    final usable = (screenWidth.clamp(0, maxContentWidth)) - gutter * 2;
    return (usable / minTileWidth).floor().clamp(2, 6);
  }

  static const maxContentWidth = 1280.0;
}

/// Centers content and caps its width on large screens (web/tablet).
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveContext.maxContentWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: context.gutter),
          child: child,
        ),
      ),
    );
  }
}

/// Sliver version of [ResponsiveCenter].
class SliverResponsive extends StatelessWidget {
  const SliverResponsive({super.key, required this.sliver});
  final Widget sliver;

  @override
  Widget build(BuildContext context) {
    final w = context.screenWidth;
    final extra = ((w - ResponsiveContext.maxContentWidth) / 2).clamp(0.0, double.infinity);
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: context.gutter + extra),
      sliver: sliver,
    );
  }
}
