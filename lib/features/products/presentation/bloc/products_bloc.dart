import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/product_usecases.dart';

// ---------- Events ----------
sealed class ProductsEvent extends Equatable {
  const ProductsEvent();
  @override
  List<Object?> get props => [];
}

final class ProductsRequested extends ProductsEvent {
  const ProductsRequested();
}

final class ProductsQueryChanged extends ProductsEvent {
  const ProductsQueryChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

final class ProductsCategorySelected extends ProductsEvent {
  const ProductsCategorySelected(this.categoryId);
  final String? categoryId;
  @override
  List<Object?> get props => [categoryId];
}

// ---------- State ----------
class ProductsState extends Equatable {
  const ProductsState({
    this.status = LoadStatus.initial,
    this.products = const [],
    this.query = '',
    this.categoryId,
    this.failure,
  });

  final LoadStatus status;
  final List<Product> products;
  final String query;
  final String? categoryId;
  final Failure? failure;

  List<Product> get featured => products.where((p) => p.featured).toList();

  /// Unique categories in catalogue order.
  List<Product> get categoryRepresentatives {
    final seen = <String>{};
    return products.where((p) => seen.add(p.categoryId)).toList();
  }

  List<Product> get visible {
    final q = query.trim().toLowerCase();
    return products.where((p) {
      final inCategory = categoryId == null || p.categoryId == categoryId;
      final matches = q.isEmpty ||
          p.name.en.toLowerCase().contains(q) ||
          p.name.ar.contains(q) ||
          p.shortDescription.en.toLowerCase().contains(q) ||
          p.shortDescription.ar.contains(q);
      return inCategory && matches;
    }).toList();
  }

  ProductsState copyWith({
    LoadStatus? status,
    List<Product>? products,
    String? query,
    String? Function()? categoryId,
    Failure? failure,
  }) =>
      ProductsState(
        status: status ?? this.status,
        products: products ?? this.products,
        query: query ?? this.query,
        categoryId: categoryId != null ? categoryId() : this.categoryId,
        failure: failure,
      );

  @override
  List<Object?> get props => [status, products, query, categoryId, failure];
}

// ---------- Bloc ----------
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc(this._getProducts, [this._watchProducts]) : super(const ProductsState()) {
    on<ProductsRequested>(_onRequested);
    on<ProductsQueryChanged>((e, emit) => emit(state.copyWith(query: e.query)));
    on<ProductsCategorySelected>(
      (e, emit) => emit(state.copyWith(categoryId: () => e.categoryId)),
    );
  }

  final GetProducts _getProducts;
  final WatchProducts? _watchProducts;

  Future<void> _onRequested(ProductsRequested e, Emitter<ProductsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading));
    final result = await _getProducts();
    result.when(
      ok: (list) => emit(state.copyWith(status: LoadStatus.success, products: list)),
      err: (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
    );
    // Then follow live changes made from the owner dashboard.
    final watch = _watchProducts;
    if (watch != null) {
      await emit.forEach<List<Product>>(
        watch(),
        onData: (list) => state.copyWith(status: LoadStatus.success, products: list),
        onError: (_, __) => state,
      );
    }
  }
}
