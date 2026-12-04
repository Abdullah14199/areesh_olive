import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/error/failures.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../orders/domain/order_domain.dart';
import '../../vouchers/domain/voucher.dart';

/// The dashboard is for the store team only, so its labels live here as
/// English/Arabic pairs instead of in the customer-facing ARB files.
extension AdminTr on BuildContext {
  bool get isArabic => langCode == 'ar';
  String tr(String en, String ar) => isArabic ? ar : en;

  String orderStatusLabel(OrderStatus s) => switch (s) {
        OrderStatus.pending => tr('New', 'جديد'),
        OrderStatus.confirmed => tr('Confirmed', 'مؤكد'),
        OrderStatus.shipped => tr('Out for delivery', 'جاري التوصيل'),
        OrderStatus.delivered => tr('Delivered', 'تم التسليم'),
        OrderStatus.cancelled => tr('Cancelled', 'ملغي'),
      };

  String voucherTypeLabel(VoucherType t) => switch (t) {
        VoucherType.percent => tr('Percentage off', 'نسبة خصم'),
        VoucherType.fixed => tr('Fixed amount off', 'مبلغ ثابت'),
        VoucherType.freeDelivery => tr('Free delivery', 'توصيل مجاني'),
      };

  String voucherValueLabel(Voucher v) => switch (v.type) {
        VoucherType.percent => '${amount(v.value)}%',
        VoucherType.fixed => money(v.value),
        VoucherType.freeDelivery => tr('Free delivery', 'توصيل مجاني'),
      };

  /// Dates always use Western digits to match prices.
  String shortDate(DateTime d) => DateFormat('d MMM yyyy', 'en').format(d);
  String dateTime(DateTime d) => DateFormat('d MMM yyyy · HH:mm', 'en').format(d);

  /// Runs a dashboard write and reports the outcome in a snack bar.
  Future<bool> runAdmin(Future<Result<Object?>> action, {required String success}) async {
    final r = await action;
    if (!mounted) return false;
    return r.when(
      ok: (_) {
        showSnack(success);
        return true;
      },
      err: (f) {
        showSnack(adminFailureText(f), icon: Icons.error_outline_rounded);
        return false;
      },
    );
  }

  String adminFailureText(Failure f) => switch (f.code) {
        'voucher-exists' => tr('A voucher with this code already exists.', 'يوجد كوبون بنفس الكود بالفعل.'),
        'voucher-code-required' => tr('Enter a code.', 'أدخل الكود.'),
        'permission-denied' => tr(
            'Permission denied. Make sure this account is an admin.',
            'تم رفض الإذن. تأكد أن هذا الحساب مسؤول.',
          ),
        _ => failureText(f),
      };

  Future<bool> confirm({required String title, required String message, String? action, bool danger = true}) async {
    final ok = await showDialog<bool>(
      context: this,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Cancel', 'إلغاء'))),
          FilledButton(
            style: danger ? FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error) : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action ?? tr('Delete', 'حذف')),
          ),
        ],
      ),
    );
    return ok ?? false;
  }
}

Color orderStatusColor(OrderStatus s) => switch (s) {
      OrderStatus.pending => const Color(0xFFE08E2B),
      OrderStatus.confirmed => const Color(0xFF3D7DCA),
      OrderStatus.shipped => const Color(0xFF8A5CC2),
      OrderStatus.delivered => AppColors.olive,
      OrderStatus.cancelled => const Color(0xFFC0473A),
    };

IconData orderStatusIcon(OrderStatus s) => switch (s) {
      OrderStatus.pending => Icons.fiber_new_rounded,
      OrderStatus.confirmed => Icons.task_alt_rounded,
      OrderStatus.shipped => Icons.local_shipping_rounded,
      OrderStatus.delivered => Icons.inventory_2_rounded,
      OrderStatus.cancelled => Icons.cancel_rounded,
    };

// ---------------------------------------------------------------------------
// Live list state shared by every dashboard section.
// ---------------------------------------------------------------------------

class LiveList<T> {
  const LiveList({this.items = const [], this.loading = true, this.error});
  final List<T> items;
  final bool loading;
  final Object? error;
}

/// Keeps a Firestore stream open while the dashboard is visible.
class LiveListCubit<T> extends Cubit<LiveList<T>> {
  LiveListCubit(Stream<List<T>> source) : super(LiveList<T>()) {
    _sub = source.listen(
      (items) => emit(LiveList<T>(items: items, loading: false)),
      onError: (Object e) => emit(LiveList<T>(items: state.items, loading: false, error: e)),
    );
  }
  late final StreamSubscription<List<T>> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
