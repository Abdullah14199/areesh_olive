import 'package:areesh_olive/core/error/failures.dart';
import 'package:areesh_olive/core/localization/localized_text.dart';
import 'package:areesh_olive/features/cart/domain/cart_domain.dart';
import 'package:areesh_olive/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:areesh_olive/features/products/data/datasources/product_local_data_source.dart';
import 'package:areesh_olive/features/products/domain/entities/product.dart';
import 'package:areesh_olive/features/products/domain/repositories/product_repository.dart';
import 'package:areesh_olive/features/products/domain/usecases/product_usecases.dart';
import 'package:areesh_olive/features/products/presentation/bloc/products_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeProducts implements ProductRepository {
  @override
  Future<Result<List<Product>>> getProducts() async => const Ok(ProductLocalDataSource.products);
  @override
  Stream<List<Product>> watchProducts() => Stream.value(ProductLocalDataSource.products);
  @override
  Future<Result<Product>> getProduct(String id) async =>
      Ok(ProductLocalDataSource.products.firstWhere((p) => p.id == id));
}

class _MemoryCart implements CartRepository {
  Map<String, int> saved = {};
  @override
  Future<Map<String, int>> load() async => saved;
  @override
  Future<void> save(Map<String, int> lines) async => saved = lines;
}

void main() {
  final evoo = ProductLocalDataSource.products.first; // 420 EGP

  group('CartPricing', () {
    test('charges delivery below the free threshold', () {
      final items = [CartItem(product: evoo, quantity: 1)];
      expect(CartPricing.subtotal(items), 420);
      expect(CartPricing.delivery(items), CartPricing.defaultDeliveryFee);
      expect(CartPricing.total(items), 420 + CartPricing.defaultDeliveryFee);
    });

    test('delivery is free at or above the threshold', () {
      final items = [CartItem(product: evoo, quantity: 3)]; // 1260
      expect(CartPricing.delivery(items), 0);
    });

    test('empty cart costs nothing', () {
      expect(CartPricing.total(const []), 0);
    });
  });

  group('CartBloc', () {
    test('adds, merges, changes quantity, removes and persists', () async {
      final repo = _MemoryCart();
      final bloc = CartBloc(repo, GetProducts(_FakeProducts()));

      bloc.add(CartItemAdded(evoo));
      bloc.add(CartItemAdded(evoo, 2));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.count, 3);
      expect(repo.saved, {evoo.id: 3});

      bloc.add(CartQuantityChanged(evoo.id, 1));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.count, 1);

      bloc.add(CartItemRemoved(evoo.id));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isEmpty, isTrue);
      expect(repo.saved, isEmpty);
      await bloc.close();
    });

    test('restores saved lines on start', () async {
      final repo = _MemoryCart()..saved = {evoo.id: 2};
      final bloc = CartBloc(repo, GetProducts(_FakeProducts()))..add(const CartStarted());
      await bloc.stream.firstWhere((s) => s.loaded);
      expect(bloc.state.quantityOf(evoo.id), 2);
      await bloc.close();
    });
  });

  group('ProductsBloc', () {
    test('filters by category and by Arabic or English search', () async {
      final bloc = ProductsBloc(GetProducts(_FakeProducts()))..add(const ProductsRequested());
      await bloc.stream.firstWhere((s) => s.products.isNotEmpty);

      bloc.add(const ProductsCategorySelected('gifts'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.visible.map((p) => p.categoryId).toSet(), {'gifts'});

      bloc
        ..add(const ProductsCategorySelected(null))
        ..add(const ProductsQueryChanged('ليمون'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.visible.single.id, 'areesh-lemon-250');

      bloc.add(const ProductsQueryChanged('lemon'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.visible.single.id, 'areesh-lemon-250');
      await bloc.close();
    });
  });

  test('LocalizedText parses Firestore maps and falls back to English', () {
    expect(LocalizedText.fromJson({'en': 'Oil', 'ar': 'زيت'}).forCode('ar'), 'زيت');
    expect(LocalizedText.fromJson({'en': 'Oil'}).forCode('ar'), 'Oil');
    expect(LocalizedText.fromJson('Plain').forCode('en'), 'Plain');
  });
}
