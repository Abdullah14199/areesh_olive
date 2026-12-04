import 'package:flutter_bloc/flutter_bloc.dart';

import '../../orders/domain/order_domain.dart';
import '../../products/domain/entities/product.dart';
import '../../recipes/domain/recipe_domain.dart';
import '../../vouchers/domain/voucher.dart';
import '../domain/admin_domain.dart';
import '../domain/sales_analytics.dart';
import 'admin_ui.dart';

class AdminOrdersCubit extends LiveListCubit<Order> {
  AdminOrdersCubit(AdminRepository repo) : super(repo.watchAllOrders());
}

class AdminProductsCubit extends LiveListCubit<Product> {
  AdminProductsCubit(AdminRepository repo) : super(repo.watchProducts());
}

class AdminRecipesCubit extends LiveListCubit<Recipe> {
  AdminRecipesCubit(AdminRepository repo) : super(repo.watchRecipes());
}

class AdminVouchersCubit extends LiveListCubit<Voucher> {
  AdminVouchersCubit(AdminRepository repo) : super(repo.watchVouchers());
}

class AdminCustomersCubit extends LiveListCubit<CustomerProfile> {
  AdminCustomersCubit(AdminRepository repo) : super(repo.watchCustomers());
}

/// Selected period on the overview page.
class AnalyticsRangeCubit extends Cubit<AnalyticsRange> {
  AnalyticsRangeCubit() : super(AnalyticsRange.days30);
  void select(AnalyticsRange r) => emit(r);
}
