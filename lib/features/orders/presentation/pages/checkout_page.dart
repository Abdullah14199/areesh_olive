import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../store/presentation/store_settings_cubit.dart';
import '../../domain/order_domain.dart';
import '../bloc/checkout_bloc.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthBloc>().state.user;
    return BlocProvider(
      create: (_) {
        final bloc = sl<CheckoutBloc>();
        if (user != null) bloc.add(CheckoutStarted(user.uid));
        return bloc;
      },
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView();
  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  final _voucher = TextEditingController();

  /// Egyptian mobile: 01[0,1,2,5] + 8 digits, optional +20 / 0020 prefix.
  static final _phoneRe = RegExp(r'^(\+20|0020)?0?1[0125]\d{8}$');

  @override
  void initState() {
    super.initState();
    _name.text = context.read<AuthBloc>().state.user?.displayName ?? '';
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _city, _address, _notes, _voucher]) {
      c.dispose();
    }
    super.dispose();
  }

  void _prefill(ShippingAddress a) {
    if (_phone.text.isEmpty) _phone.text = a.phone;
    if (_city.text.isEmpty) _city.text = a.city;
    if (_address.text.isEmpty) _address.text = a.address;
    if (_name.text.isEmpty) _name.text = a.fullName;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final user = context.read<AuthBloc>().state.user;
    final cart = context.read<CartBloc>().state;
    if (user == null || cart.isEmpty) return;
    if (!context.read<StoreSettingsCubit>().state.acceptingOrders) {
      context.showSnack(context.l10n.ordersPaused, icon: Icons.storefront_rounded);
      return;
    }
    context.read<CheckoutBloc>().add(CheckoutSubmitted(
          user: user,
          items: cart.items,
          rules: cart.rules,
          localeCode: context.langCode,
          shipping: ShippingAddress(
            fullName: _name.text.trim(),
            phone: _phone.text.replaceAll(' ', ''),
            city: _city.text.trim(),
            address: _address.text.trim(),
            notes: _notes.text.trim(),
          ),
        ));
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? context.l10n.fieldRequired : null;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cart = context.watch<CartBloc>().state;

    return BlocListener<CheckoutBloc, CheckoutState>(
      listener: (context, state) {
        if (state.savedAddress != null) _prefill(state.savedAddress!);
        if (state.status == CheckoutStatus.success) {
          context.read<CartBloc>().add(const CartCleared());
          context.go('/order-success/${state.orderId}');
        } else if (state.status == CheckoutStatus.failure) {
          context.showSnack(context.failureText(state.failure), icon: Icons.error_outline_rounded);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.checkoutTitle)),
        body: cart.isEmpty
            ? EmptyView(
                icon: Icons.shopping_bag_outlined,
                title: l.cartEmpty,
                actionLabel: l.shopNow,
                onAction: () => context.go('/shop'),
              )
            : Builder(builder: (context) {
                final submitting =
                    context.select((CheckoutBloc b) => b.state.status == CheckoutStatus.submitting);
                final form = _buildForm(context);
                final checkout = context.watch<CheckoutBloc>().state;
                final accepting = context.select((StoreSettingsCubit c) => c.state.acceptingOrders);
                final discount = checkout.discountFor(cart.subtotal, cart.delivery);
                final total = (cart.total - discount).clamp(0, double.infinity);
                final summary = Column(children: [
                  if (!accepting) ...[
                    _Notice(text: l.ordersPaused),
                    const SizedBox(height: 12),
                  ],
                  OrderSummaryCard(
                    cart: cart,
                    discount: discount,
                    voucherCode: checkout.voucher?.code,
                    voucherField: _VoucherField(controller: _voucher),
                    buttonLabel: '${l.placeOrder} · ${context.money(total)}',
                    loading: submitting,
                    onPressed: accepting ? _submit : null,
                  ),
                ]);
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(vertical: context.gutter),
                  child: ResponsiveCenter(
                    child: context.isWide
                        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Expanded(flex: 3, child: form),
                            const SizedBox(width: 32),
                            Expanded(flex: 2, child: summary),
                          ])
                        : Column(children: [form, const SizedBox(height: 16), summary]),
                  ),
                );
              }),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    const gap = SizedBox(height: 14);
    var i = 0;
    Widget r(Widget w) => w.reveal(index: i++);

    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            r(Text(l.deliveryDetails, style: t.titleLarge)),
            const SizedBox(height: 16),
            r(TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(labelText: l.fullName, prefixIcon: const Icon(Icons.person_outline)),
              validator: _required,
            )),
            gap,
            r(TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d+ ]'))],
              decoration: InputDecoration(
                labelText: l.phone,
                hintText: '01X XXXX XXXX',
                prefixIcon: const Icon(Icons.phone_iphone_rounded),
              ),
              validator: (v) {
                if (_required(v) != null) return _required(v);
                return _phoneRe.hasMatch(v!.replaceAll(' ', '')) ? null : l.invalidPhone;
              },
            )),
            gap,
            r(TextFormField(
              controller: _city,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.addressCity],
              decoration: InputDecoration(labelText: l.city, prefixIcon: const Icon(Icons.location_city_rounded)),
              validator: _required,
            )),
            gap,
            r(TextFormField(
              controller: _address,
              minLines: 2,
              maxLines: 3,
              autofillHints: const [AutofillHints.fullStreetAddress],
              decoration: InputDecoration(labelText: l.address, prefixIcon: const Icon(Icons.home_outlined)),
              validator: _required,
            )),
            gap,
            r(TextFormField(
              controller: _notes,
              maxLines: 2,
              decoration: InputDecoration(labelText: l.notes, prefixIcon: const Icon(Icons.notes_rounded)),
            )),
            const SizedBox(height: 28),
            r(Text(l.paymentMethod, style: t.titleLarge)),
            const SizedBox(height: 12),
            r(Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
                color: Theme.of(context).colorScheme.primary.withValues(alpha: .06),
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                  child: const Icon(Icons.payments_rounded, color: AppColors.ink),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.cashOnDelivery, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(l.codDescription, style: t.bodySmall),
                  ]),
                ),
                Icon(Icons.radio_button_checked_rounded, color: Theme.of(context).colorScheme.primary),
              ]),
            )),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Icon(Icons.storefront_rounded, color: scheme.onErrorContainer),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: TextStyle(color: scheme.onErrorContainer))),
      ]),
    );
  }
}

/// "Have a voucher?" input. Validation happens in [CheckoutBloc].
class _VoucherField extends StatelessWidget {
  const _VoucherField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = context.watch<CheckoutBloc>().state;
    final cart = context.watch<CartBloc>().state;
    final voucher = state.voucher;

    if (voucher != null) {
      final problem = voucher.validate(subtotal: cart.subtotal);
      return Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: .15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          const Icon(Icons.local_offer_rounded, color: AppColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              problem == null ? l.voucherApplied(voucher.code) : context.voucherFailureText(problem),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () {
              controller.clear();
              context.read<CheckoutBloc>().add(const CheckoutVoucherRemoved());
            },
            child: Text(l.voucherRemove),
          ),
        ]),
      );
    }

    void apply() {
      final user = context.read<AuthBloc>().state.user;
      if (user == null || controller.text.trim().isEmpty) return;
      FocusScope.of(context).unfocus();
      context.read<CheckoutBloc>().add(CheckoutVoucherApplied(
            code: controller.text,
            userId: user.uid,
            subtotal: cart.subtotal,
          ));
    }

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => apply(),
          decoration: InputDecoration(
            isDense: true,
            labelText: l.voucherLabel,
            prefixIcon: const Icon(Icons.local_offer_outlined),
            errorText: state.voucherFailure == null ? null : context.voucherFailureText(state.voucherFailure!),
            errorMaxLines: 2,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: OutlinedButton(
          onPressed: state.voucherChecking ? null : apply,
          child: state.voucherChecking
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l.voucherApply),
        ),
      ),
    ]);
  }
}
