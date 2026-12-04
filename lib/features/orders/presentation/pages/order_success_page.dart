import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/order_domain.dart';

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ResponsiveCenter(
              maxWidth: 520,
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(gradient: AppColors.oliveGradient, shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, color: AppColors.goldLight, size: 72),
                  )
                      .animate()
                      .scale(begin: const Offset(0, 0), duration: 700.ms, curve: Curves.elasticOut)
                      .then()
                      .shimmer(duration: 1200.ms, color: AppColors.goldLight),
                  const SizedBox(height: 32),
                  Text(l.orderPlaced, style: t.headlineMedium, textAlign: TextAlign.center).reveal(index: 2),
                  const SizedBox(height: 12),
                  Text(
                    l.orderPlacedSubtitle(Order.shortRef(orderId)),
                    style: t.bodyLarge,
                    textAlign: TextAlign.center,
                  ).reveal(index: 3),
                  const SizedBox(height: 16),
                  InfoPill(icon: Icons.payments_rounded, label: l.cashOnDelivery, color: AppColors.gold)
                      .reveal(index: 4),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(onPressed: () => context.go('/account/orders'), child: Text(l.viewOrders)),
                  ).reveal(index: 5),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(onPressed: () => context.go('/shop'), child: Text(l.continueShopping)),
                  ).reveal(index: 6),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
