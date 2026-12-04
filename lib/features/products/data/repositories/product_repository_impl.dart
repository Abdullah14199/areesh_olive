import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_data_source.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remote);

  /// Null when Firebase is not configured yet — the starter catalogue is used.
  final ProductRemoteDataSource? _remote;
  List<Product>? _cache;

  @override
  Future<Result<List<Product>>> getProducts() async {
    if (_cache != null) return Ok(_cache!);
    try {
      final remote = await _remote?.fetchAll();
      _cache = (remote == null || remote.isEmpty) ? ProductLocalDataSource.products : remote;
    } catch (e) {
      debugPrint('Products: falling back to starter catalogue ($e)');
      _cache = ProductLocalDataSource.products;
    }
    return Ok(_cache!);
  }

  /// Starter catalogue is used until the owner publishes products.
  @override
  Stream<List<Product>> watchProducts() {
    final remote = _remote;
    if (remote == null) return Stream.value(ProductLocalDataSource.products);
    return remote
        .watchAll()
        .map((list) => list.isEmpty ? ProductLocalDataSource.products : list)
        .handleError((Object e) => debugPrint('Products stream: $e'))
        .map((list) => _cache = list);
  }

  @override
  Future<Result<Product>> getProduct(String id) async {
    final all = await getProducts();
    return all.when(
      ok: (list) {
        final match = list.where((p) => p.id == id);
        return match.isEmpty ? const Err(Failure('not-found')) : Ok(match.first);
      },
      err: Err.new,
    );
  }
}
