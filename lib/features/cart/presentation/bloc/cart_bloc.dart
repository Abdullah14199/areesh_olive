import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../products/domain/entities/product.dart';
import '../../../products/domain/usecases/product_usecases.dart';
import '../../domain/cart_domain.dart';

// ---------- Events ----------
sealed class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

final class CartStarted extends CartEvent {
  const CartStarted();
}

final class CartItemAdded extends CartEvent {
  const CartItemAdded(this.product, [this.quantity = 1]);
  final Product product;
  final int quantity;
  @override
  List<Object?> get props => [product.id, quantity];
}

final class CartQuantityChanged extends CartEvent {
  const CartQuantityChanged(this.productId, this.quantity);
  final String productId;
  final int quantity;
  @override
  List<Object?> get props => [productId, quantity];
}

final class CartItemRemoved extends CartEvent {
  const CartItemRemoved(this.productId);
  final String productId;
  @override
  List<Object?> get props => [productId];
}

final class CartCleared extends CartEvent {
  const CartCleared();
}

// ---------- State ----------
class CartState extends Equatable {
  const CartState({this.items = const [], this.loaded = false});

  final List<CartItem> items;
  final bool loaded;

  int get count => items.fold(0, (s, i) => s + i.quantity);
  bool get isEmpty => items.isEmpty;
  double get subtotal => CartPricing.subtotal(items);
  double get delivery => CartPricing.delivery(items);
  double get total => CartPricing.total(items);
  double get remainingForFreeDelivery =>
      (CartPricing.freeDeliveryThreshold - subtotal).clamp(0, double.infinity);

  int quantityOf(String productId) =>
      items.where((i) => i.product.id == productId).fold(0, (s, i) => s + i.quantity);

  @override
  List<Object?> get props => [items, loaded];
}

// ---------- Bloc ----------
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._repo, this._getProducts) : super(const CartState()) {
    on<CartStarted>(_onStarted);
    on<CartItemAdded>(_onAdded);
    on<CartQuantityChanged>(_onQuantityChanged);
    on<CartItemRemoved>(_onRemoved);
    on<CartCleared>((_, emit) => _persist(emit, const []));
  }

  final CartRepository _repo;
  final GetProducts _getProducts;

  Future<void> _onStarted(CartStarted e, Emitter<CartState> emit) async {
    final lines = await _repo.load();
    final products = await _getProducts();
    final items = products.when(
      ok: (list) => [
        for (final p in list)
          if (lines.containsKey(p.id) && p.inStock)
            CartItem(product: p, quantity: lines[p.id]!),
      ],
      err: (_) => <CartItem>[],
    );
    emit(CartState(items: items, loaded: true));
  }

  void _onAdded(CartItemAdded e, Emitter<CartState> emit) {
    final items = [...state.items];
    final i = items.indexWhere((it) => it.product.id == e.product.id);
    if (i >= 0) {
      final q = (items[i].quantity + e.quantity).clamp(1, CartPricing.maxQuantityPerItem);
      items[i] = items[i].copyWith(quantity: q);
    } else {
      items.add(CartItem(product: e.product, quantity: e.quantity));
    }
    _persist(emit, items);
  }

  void _onQuantityChanged(CartQuantityChanged e, Emitter<CartState> emit) {
    if (e.quantity <= 0) return _onRemoved(CartItemRemoved(e.productId), emit);
    final q = e.quantity.clamp(1, CartPricing.maxQuantityPerItem);
    _persist(emit, [
      for (final it in state.items) it.product.id == e.productId ? it.copyWith(quantity: q) : it,
    ]);
  }

  void _onRemoved(CartItemRemoved e, Emitter<CartState> emit) =>
      _persist(emit, state.items.where((i) => i.product.id != e.productId).toList());

  void _persist(Emitter<CartState> emit, List<CartItem> items) {
    emit(CartState(items: items, loaded: true));
    _repo.save({for (final i in items) i.product.id: i.quantity});
  }
}
