import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/cart/domain/cart_domain.dart';
import 'features/cart/presentation/bloc/cart_bloc.dart';
import 'features/products/presentation/bloc/products_bloc.dart';
import 'features/recipes/presentation/bloc/recipes_bloc.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/store/domain/store_settings.dart';
import 'features/store/presentation/store_settings_cubit.dart';
import 'l10n/app_localizations.dart';

class AreeshApp extends StatelessWidget {
  const AreeshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SettingsCubit>()),
        BlocProvider(create: (_) => sl<StoreSettingsCubit>()),
        BlocProvider(create: (_) => sl<AuthBloc>()..add(const AuthSubscriptionRequested())),
        BlocProvider(create: (_) => sl<ProductsBloc>()..add(const ProductsRequested())),
        BlocProvider(create: (_) => sl<RecipesBloc>()..add(const RecipesRequested())),
        BlocProvider(create: (_) => sl<CartBloc>()..add(const CartStarted())),
      ],
      // Keep the cart in sync with the owner's live pricing and catalogue.
      child: MultiBlocListener(
        listeners: [
          BlocListener<StoreSettingsCubit, StoreSettings>(
            listener: (context, s) => context.read<CartBloc>().add(CartPricingChanged(PricingRules(
                  deliveryFee: s.deliveryFee,
                  freeDeliveryThreshold: s.freeDeliveryThreshold,
                ))),
          ),
          BlocListener<ProductsBloc, ProductsState>(
            listenWhen: (a, b) => a.products != b.products && b.products.isNotEmpty,
            listener: (context, s) => context.read<CartBloc>().add(CartCatalogueChanged(s.products)),
          ),
        ],
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();
  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  late final GoRouter _router = createRouter(context.read<AuthBloc>());

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    return MaterialApp.router(
      title: 'Areesh Olive',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: settings.themeMode,
      theme: AppTheme.light(settings.locale),
      darkTheme: AppTheme.dark(settings.locale),
      themeAnimationDuration: const Duration(milliseconds: 350),
      // Keep text readable but stop extreme system font scaling from breaking layouts.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.3)),
          child: child!,
        );
      },
    );
  }
}
