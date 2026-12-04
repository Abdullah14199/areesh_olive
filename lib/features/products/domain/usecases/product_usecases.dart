import '../../../../core/error/failures.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProducts {
  const GetProducts(this._repo);
  final ProductRepository _repo;
  Future<Result<List<Product>>> call() => _repo.getProducts();
}

class GetProduct {
  const GetProduct(this._repo);
  final ProductRepository _repo;
  Future<Result<Product>> call(String id) => _repo.getProduct(id);
}

class WatchProducts {
  const WatchProducts(this._repo);
  final ProductRepository _repo;
  Stream<List<Product>> call() => _repo.watchProducts();
}
