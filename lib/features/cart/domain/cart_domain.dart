import 'package:equatable/equatable.dart';

import '../../products/domain/entities/product.dart';

class CartItem extends Equatable {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity, Product? product}) =>
      CartItem(product: product ?? this.product, quantity: quantity ?? this.quantity);

  @override
  List<Object?> get props => [product, quantity];
}

/// Delivery pricing the owner controls from the dashboard (store settings).
class PricingRules extends Equatable {
  const PricingRules({
    this.deliveryFee = CartPricing.defaultDeliveryFee,
    this.freeDeliveryThreshold = CartPricing.defaultFreeDeliveryThreshold,
  });

  final double deliveryFee;

  /// 0 disables the free-delivery threshold.
  final double freeDeliveryThreshold;

  bool get hasFreeDeliveryThreshold => freeDeliveryThreshold > 0 && deliveryFee > 0;

  @override
  List<Object?> get props => [deliveryFee, freeDeliveryThreshold];
}

/// Pricing rules live in the domain so the cart and the order agree.
abstract final class CartPricing {
  static const double defaultDeliveryFee = 60;
  static const double defaultFreeDeliveryThreshold = 1000;
  static const int maxQuantityPerItem = 20;

  static double subtotal(List<CartItem> items) =>
      items.fold(0, (sum, i) => sum + i.lineTotal);

  static double delivery(List<CartItem> items, [PricingRules rules = const PricingRules()]) {
    if (items.isEmpty) return 0;
    if (rules.hasFreeDeliveryThreshold && subtotal(items) >= rules.freeDeliveryThreshold) return 0;
    return rules.deliveryFee;
  }

  /// Total after an optional [discount] (never below zero).
  static double total(
    List<CartItem> items, [
    PricingRules rules = const PricingRules(),
    double discount = 0,
  ]) =>
      (subtotal(items) + delivery(items, rules) - discount).clamp(0, double.infinity);
}

/// Persists product id → quantity pairs on the device.
abstract interface class CartRepository {
  Future<Map<String, int>> load();
  Future<void> save(Map<String, int> lines);
}
