import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/order_domain.dart';

sealed class OrdersEvent {
  const OrdersEvent();
}

final class OrdersSubscriptionRequested extends OrdersEvent {
  const OrdersSubscriptionRequested(this.userId);
  final String userId;
}

class OrdersState extends Equatable {
  const OrdersState({this.status = LoadStatus.initial, this.orders = const []});
  final LoadStatus status;
  final List<Order> orders;
  @override
  List<Object?> get props => [status, orders];
}

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc(this._watch) : super(const OrdersState()) {
    on<OrdersSubscriptionRequested>((e, emit) async {
      emit(const OrdersState(status: LoadStatus.loading));
      await emit.forEach<List<Order>>(
        _watch(e.userId),
        onData: (orders) => OrdersState(status: LoadStatus.success, orders: orders),
        onError: (_, __) => const OrdersState(status: LoadStatus.failure),
      );
    });
  }

  final WatchMyOrders _watch;
}
