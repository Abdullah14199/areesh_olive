import 'package:equatable/equatable.dart';

import '../../products/domain/entities/product.dart';

class CartItem extends Equatable {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);

  @override
  List<Object?> get props => [product.id, quantity];
}

/// Pricing rules live in the domain so the cart and the order agree.
abstract final class CartPricing {
  static const double deliveryFee = 60;
  static const double freeDeliveryThreshold = 1000;
  static const int maxQuantityPerItem = 20;

  static double subtotal(List<CartItem> items) =>
      items.fold(0, (sum, i) => sum + i.lineTotal);

  static double delivery(List<CartItem> items) {
    if (items.isEmpty) return 0;
    return subtotal(items) >= freeDeliveryThreshold ? 0 : deliveryFee;
  }

  static double total(List<CartItem> items) => subtotal(items) + delivery(items);
}

/// Persists product id → quantity pairs on the device.
abstract interface class CartRepository {
  Future<Map<String, int>> load();
  Future<void> save(Map<String, int> lines);
}
