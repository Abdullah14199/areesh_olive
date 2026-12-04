import '../../../../core/error/failures.dart';
import '../entities/product.dart';

abstract interface class ProductRepository {
  Future<Result<List<Product>>> getProducts();
  Future<Result<Product>> getProduct(String id);

  /// Live catalogue: updates whenever the owner edits products.
  Stream<List<Product>> watchProducts();
}
