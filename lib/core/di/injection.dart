import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/firebase_auth_repository.dart';
import '../../features/auth/domain/auth_domain.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/cart/data/cart_repository_impl.dart';
import '../../features/cart/domain/cart_domain.dart';
import '../../features/cart/presentation/bloc/cart_bloc.dart';
import '../../features/orders/data/firestore_order_repository.dart';
import '../../features/orders/domain/order_domain.dart';
import '../../features/orders/presentation/bloc/checkout_bloc.dart';
import '../../features/orders/presentation/bloc/orders_bloc.dart';
import '../../features/products/data/datasources/product_remote_data_source.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/product_usecases.dart';
import '../../features/products/presentation/bloc/products_bloc.dart';
import '../../features/recipes/data/recipe_repository_impl.dart';
import '../../features/recipes/domain/recipe_domain.dart';
import '../../features/recipes/presentation/bloc/recipes_bloc.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies({required bool firebaseReady}) async {
  // ---------- External ----------
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  final db = firebaseReady ? FirebaseFirestore.instance : null;

  // ---------- Repositories ----------
  sl
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(db == null ? null : ProductRemoteDataSource(db)),
    )
    ..registerLazySingleton<RecipeRepository>(() => RecipeRepositoryImpl(db))
    ..registerLazySingleton<AuthRepository>(
      () => firebaseReady
          ? FirebaseAuthRepository(FirebaseAuth.instance, db!)
          : UnconfiguredAuthRepository(),
    )
    ..registerLazySingleton<CartRepository>(() => CartRepositoryImpl(sl()))
    ..registerLazySingleton<OrderRepository>(() => FirestoreOrderRepository(db))

    // ---------- Use cases ----------
    ..registerLazySingleton(() => GetProducts(sl()))
    ..registerLazySingleton(() => GetProduct(sl()))
    ..registerLazySingleton(() => GetRecipes(sl()))
    ..registerLazySingleton(() => WatchAuthState(sl()))
    ..registerLazySingleton(() => SignIn(sl()))
    ..registerLazySingleton(() => SignUp(sl()))
    ..registerLazySingleton(() => SendPasswordReset(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(() => PlaceCodOrder(sl()))
    ..registerLazySingleton(() => WatchMyOrders(sl()))
    ..registerLazySingleton(() => GetLastShippingAddress(sl()))

    // ---------- Blocs ----------
    ..registerFactory(() => SettingsCubit(sl()))
    ..registerFactory(() => AuthBloc(
          watchAuthState: sl(),
          signIn: sl(),
          signUp: sl(),
          sendPasswordReset: sl(),
          signOut: sl(),
        ))
    ..registerFactory(() => ProductsBloc(sl()))
    ..registerFactory(() => RecipesBloc(sl()))
    ..registerFactory(() => CartBloc(sl(), sl()))
    ..registerFactory(() => CheckoutBloc(sl(), sl()))
    ..registerFactory(() => OrdersBloc(sl()));
}
