import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/about/about_page.dart';
import '../../features/admin/presentation/pages/admin_shell.dart';
import '../../features/admin/presentation/pages/customers_admin_page.dart';
import '../../features/admin/presentation/pages/orders_admin_page.dart';
import '../../features/admin/presentation/pages/overview_page.dart';
import '../../features/admin/presentation/pages/products_admin_page.dart';
import '../../features/admin/presentation/pages/recipes_admin_page.dart';
import '../../features/admin/presentation/pages/store_settings_page.dart';
import '../../features/admin/presentation/pages/vouchers_admin_page.dart';
import '../../features/account/account_page.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/auth_page.dart';
import '../../features/benefits/benefits_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/home/home_page.dart';
import '../../features/orders/presentation/pages/checkout_page.dart';
import '../../features/orders/presentation/pages/order_success_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/products/presentation/pages/product_details_page.dart';
import '../../features/products/presentation/pages/shop_page.dart';
import '../../features/recipes/presentation/pages/recipe_details_page.dart';
import '../../features/recipes/presentation/pages/recipes_page.dart';
import '../widgets/app_shell.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Branch order used by [AppShell].
abstract final class Branch {
  static const home = 0, shop = 1, recipes = 2, benefits = 3, about = 4, account = 5;
}

const _protected = ['/checkout', '/account/orders', '/admin'];

GoRouter createRouter(AuthBloc auth) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    refreshListenable: _BlocRefresh(auth.stream.map((s) => s.status).distinct()),
    redirect: (context, state) {
      final loggedIn = auth.state.isAuthenticated;
      final loc = state.matchedLocation;
      if (!loggedIn && _protected.any(loc.startsWith)) {
        return Uri(path: '/login', queryParameters: {'from': state.uri.toString()}).toString();
      }
      // The dashboard is for admins only (admins/{uid} or `admin` claim).
      if (loggedIn && loc.startsWith('/admin') && !(auth.state.user?.isAdmin ?? false)) {
        return '/account';
      }
      if (loggedIn && (loc == '/login' || loc == '/register')) {
        return state.uri.queryParameters['from'] ?? '/account';
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/', builder: (_, __) => const HomePage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/shop',
              builder: (_, __) => const ShopPage(),
              routes: [
                GoRoute(
                  path: 'product/:id',
                  builder: (_, s) => ProductDetailsPage(productId: s.pathParameters['id']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/recipes',
              builder: (_, __) => const RecipesPage(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, s) => RecipeDetailsPage(recipeId: s.pathParameters['id']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/benefits', builder: (_, __) => const BenefitsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/about', builder: (_, __) => const AboutPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/account',
              builder: (_, __) => const AccountPage(),
              routes: [
                GoRoute(path: 'orders', builder: (_, __) => const OrdersPage()),
              ],
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/cart',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const CartPage(),
      ),
      GoRoute(
        path: '/checkout',
        parentNavigatorKey: _rootKey,
        builder: (_, __) => const CheckoutPage(),
      ),
      GoRoute(
        path: '/order-success/:id',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => OrderSuccessPage(orderId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => AuthPage(signUp: false, from: s.uri.queryParameters['from']),
      ),
      ShellRoute(
        parentNavigatorKey: _rootKey,
        builder: (_, s, child) => AdminShell(location: s.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/admin',
            builder: (_, __) => const OverviewPage(),
            routes: [
              GoRoute(
                path: 'orders',
                builder: (_, s) => OrdersAdminPage(initialStatus: s.uri.queryParameters['status']),
                routes: [
                  GoRoute(path: ':id', builder: (_, s) => OrderAdminDetailsPage(orderId: s.pathParameters['id']!)),
                ],
              ),
              GoRoute(
                path: 'products',
                builder: (_, __) => const ProductsAdminPage(),
                routes: [
                  GoRoute(path: 'new', builder: (_, __) => const ProductEditorPage()),
                  GoRoute(path: ':id', builder: (_, s) => ProductEditorPage(productId: s.pathParameters['id'])),
                ],
              ),
              GoRoute(
                path: 'recipes',
                builder: (_, __) => const RecipesAdminPage(),
                routes: [
                  GoRoute(path: 'new', builder: (_, __) => const RecipeEditorPage()),
                  GoRoute(path: ':id', builder: (_, s) => RecipeEditorPage(recipeId: s.pathParameters['id'])),
                ],
              ),
              GoRoute(
                path: 'vouchers',
                builder: (_, __) => const VouchersAdminPage(),
                routes: [
                  GoRoute(path: 'new', builder: (_, __) => const VoucherEditorPage()),
                  GoRoute(path: ':code', builder: (_, s) => VoucherEditorPage(code: s.pathParameters['code'])),
                ],
              ),
              GoRoute(path: 'customers', builder: (_, __) => const CustomersAdminPage()),
              GoRoute(path: 'settings', builder: (_, __) => const StoreSettingsPage()),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => AuthPage(signUp: true, from: s.uri.queryParameters['from']),
      ),
    ],
  );
}

class _BlocRefresh extends ChangeNotifier {
  _BlocRefresh(Stream<Object?> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
