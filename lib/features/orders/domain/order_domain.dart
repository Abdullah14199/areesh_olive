import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../core/localization/localized_text.dart';
import '../../auth/domain/auth_domain.dart';
import '../../cart/domain/cart_domain.dart';

enum OrderStatus { pending, confirmed, shipped, delivered, cancelled }

enum PaymentMethod { cod }

class ShippingAddress extends Equatable {
  const ShippingAddress({
    required this.fullName,
    required this.phone,
    required this.city,
    required this.address,
    this.notes = '',
  });

  final String fullName;
  final String phone;
  final String city;
  final String address;
  final String notes;

  @override
  List<Object?> get props => [fullName, phone, city, address, notes];
}

class OrderLine extends Equatable {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.volumeMl,
  });

  final String productId;
  final LocalizedText name;
  final double unitPrice;
  final int quantity;
  final int volumeMl;

  double get lineTotal => unitPrice * quantity;

  factory OrderLine.fromCart(CartItem i) => OrderLine(
        productId: i.product.id,
        name: i.product.name,
        unitPrice: i.product.price,
        quantity: i.quantity,
        volumeMl: i.product.volumeMl,
      );

  @override
  List<Object?> get props => [productId, quantity, unitPrice];
}

class Order extends Equatable {
  const Order({
    required this.id,
    required this.userId,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.shipping,
    required this.createdAt,
    this.paymentMethod = PaymentMethod.cod,
  });

  final String id;
  final String userId;
  final List<OrderLine> lines;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final ShippingAddress shipping;
  final DateTime createdAt;

  /// Short human-friendly reference, e.g. "A1B2C3".
  String get reference => shortRef(id);
  static String shortRef(String id) =>
      id.length <= 6 ? id.toUpperCase() : id.substring(0, 6).toUpperCase();

  int get itemCount => lines.fold(0, (s, l) => s + l.quantity);

  @override
  List<Object?> get props => [id, status, total, lines];
}

// ---------- Repository contract ----------
abstract interface class OrderRepository {
  Future<Result<String>> placeOrder({
    required AppUser user,
    required List<CartItem> items,
    required ShippingAddress shipping,
    required String localeCode,
  });
  Stream<List<Order>> watchOrders(String userId);
  Future<ShippingAddress?> lastShippingAddress(String userId);
}

// ---------- Use cases ----------
class PlaceCodOrder {
  const PlaceCodOrder(this._repo);
  final OrderRepository _repo;

  Future<Result<String>> call({
    required AppUser user,
    required List<CartItem> items,
    required ShippingAddress shipping,
    required String localeCode,
  }) async {
    if (items.isEmpty) return const Err(Failure('empty-cart'));
    return _repo.placeOrder(
      user: user,
      items: items,
      shipping: shipping,
      localeCode: localeCode,
    );
  }
}

class WatchMyOrders {
  const WatchMyOrders(this._repo);
  final OrderRepository _repo;
  Stream<List<Order>> call(String userId) => _repo.watchOrders(userId);
}

class GetLastShippingAddress {
  const GetLastShippingAddress(this._repo);
  final OrderRepository _repo;
  Future<ShippingAddress?> call(String userId) => _repo.lastShippingAddress(userId);
}
