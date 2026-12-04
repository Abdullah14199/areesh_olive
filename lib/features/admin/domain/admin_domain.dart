import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../orders/domain/order_domain.dart';
import '../../products/domain/entities/product.dart';
import '../../recipes/domain/recipe_domain.dart';
import '../../store/domain/store_settings.dart';
import '../../vouchers/domain/voucher.dart';

/// A registered customer (`users/{uid}`).
class CustomerProfile extends Equatable {
  const CustomerProfile({
    required this.uid,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.city = '',
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final String city;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [uid, name, email, phone, city];
}

/// Everything the owner dashboard reads and writes.
abstract interface class AdminRepository {
  Stream<List<Order>> watchAllOrders();
  Future<Result<void>> updateOrderStatus(String orderId, OrderStatus status);

  /// Raw database catalogue (empty until the owner publishes products).
  Stream<List<Product>> watchProducts();
  Future<Result<String>> saveProduct(Product product);
  Future<Result<void>> deleteProduct(String id);

  Stream<List<Recipe>> watchRecipes();
  Future<Result<String>> saveRecipe(Recipe recipe);
  Future<Result<void>> deleteRecipe(String id);

  /// Copies the built-in starter products and recipes into the database so
  /// the owner can edit them.
  Future<Result<void>> publishStarterCatalogue();

  Stream<List<Voucher>> watchVouchers();
  Future<Result<void>> saveVoucher(Voucher voucher, {required bool isNew});
  Future<Result<void>> deleteVoucher(String code);
  Stream<List<VoucherRedemption>> watchRedemptions(String code);

  Stream<List<CustomerProfile>> watchCustomers();

  Future<Result<void>> saveStoreSettings(StoreSettings settings);
}

/// Next step in the normal order flow, or null when finished.
OrderStatus? nextStatus(OrderStatus s) => switch (s) {
      OrderStatus.pending => OrderStatus.confirmed,
      OrderStatus.confirmed => OrderStatus.shipped,
      OrderStatus.shipped => OrderStatus.delivered,
      OrderStatus.delivered || OrderStatus.cancelled => null,
    };
