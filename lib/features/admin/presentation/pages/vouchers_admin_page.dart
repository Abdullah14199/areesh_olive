import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../vouchers/domain/voucher.dart';
import '../../domain/admin_domain.dart';
import '../admin_cubits.dart';
import '../admin_ui.dart';
import '../widgets/admin_widgets.dart';

class VouchersAdminPage extends StatelessWidget {
  const VouchersAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminVouchersCubit>().state;
    final vouchers = state.items;
    return AdminPage(
      title: context.tr('Vouchers', 'الكوبونات'),
      subtitle: context.tr('Discount codes customers enter at checkout.', 'أكواد خصم يكتبها العملاء عند إتمام الطلب.'),
      actions: [
        FilledButton.icon(
          icon: const Icon(Icons.add_rounded),
          label: Text(context.tr('New voucher', 'كوبون جديد')),
          onPressed: () => context.go('/admin/vouchers/new'),
        ),
      ],
      children: [
        if (state.loading)
          const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
        else if (vouchers.isEmpty)
          AdminEmpty(
            icon: Icons.local_offer_outlined,
            message: context.tr('No vouchers yet. Create one like WELCOME10.', 'لا توجد كوبونات بعد. أنشئ كوبونًا مثل WELCOME10.'),
          )
        else
          TileGrid(minTileWidth: 300, children: [for (final v in vouchers) _VoucherCard(voucher: v)]),
      ],
    );
  }
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard({required this.voucher});
  final Voucher voucher;

  @override
  Widget build(BuildContext context) {
    final v = voucher;
    final t = Theme.of(context).textTheme;
    final (label, color) = !v.active
        ? (context.tr('Paused', 'متوقف'), Colors.grey)
        : v.isExpired
            ? (context.tr('Expired', 'منتهي'), Colors.red.shade400)
            : v.isExhausted
                ? (context.tr('Used up', 'مستنفد'), Colors.red.shade400)
                : (context.tr('Active', 'فعّال'), AppColors.olive);
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go('/admin/vouchers/${v.code}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.local_offer_rounded, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(v.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(20)),
                child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ]),
            const SizedBox(height: 10),
            Text(context.voucherValueLabel(v), style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              [
                if (v.minSubtotal > 0) '${context.tr('Min.', 'حد أدنى')} ${context.money(v.minSubtotal)}',
                if (v.expiresAt != null) '${context.tr('Until', 'حتى')} ${context.shortDate(v.expiresAt!)}',
                if (v.oncePerCustomer) context.tr('Once per customer', 'مرة لكل عميل'),
              ].join(' · '),
              style: t.bodySmall,
            ),
            const SizedBox(height: 12),
            if (v.maxUses > 0) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (v.usedCount / v.maxUses).clamp(0, 1),
                  minHeight: 6,
                  color: AppColors.gold,
                  backgroundColor: AppColors.gold.withValues(alpha: .15),
                ),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              v.maxUses > 0
                  ? '${v.usedCount} / ${v.maxUses} ${context.tr('used', 'مستخدم')}'
                  : '${v.usedCount} ${context.tr('uses', 'استخدام')}',
              style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Editor
// ---------------------------------------------------------------------------

class VoucherEditorPage extends StatelessWidget {
  const VoucherEditorPage({super.key, this.code});
  final String? code;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminVouchersCubit>().state;
    if (code != null && state.loading) return const Center(child: CircularProgressIndicator());
    final existing = code == null ? null : state.items.where((v) => v.code == code).firstOrNull;
    if (code != null && existing == null) {
      return AdminPage(
        title: context.tr('Voucher', 'الكوبون'),
        children: [AdminEmpty(icon: Icons.search_off_rounded, message: context.tr('Voucher not found.', 'الكوبون غير موجود.'))],
      );
    }
    return _VoucherForm(key: ValueKey(code ?? 'new'), voucher: existing);
  }
}

class _VoucherForm extends StatefulWidget {
  const _VoucherForm({super.key, required this.voucher});
  final Voucher? voucher;
  @override
  State<_VoucherForm> createState() => _VoucherFormState();
}

class _VoucherFormState extends State<_VoucherForm> {
  final _form = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.voucher?.code ?? '');
  late final _value = TextEditingController(text: _num(widget.voucher?.value ?? 10));
  late final _min = TextEditingController(text: _num(widget.voucher?.minSubtotal ?? 0));
  late final _cap = TextEditingController(text: _num(widget.voucher?.maxDiscount ?? 0));
  late final _maxUses = TextEditingController(text: '${widget.voucher?.maxUses ?? 0}');
  late VoucherType _type = widget.voucher?.type ?? VoucherType.percent;
  late bool _once = widget.voucher?.oncePerCustomer ?? true;
  late bool _active = widget.voucher?.active ?? true;
  late DateTime? _expires = widget.voucher?.expiresAt;
  bool _saving = false;

  bool get _isNew => widget.voucher == null;
  static String _num(num v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    for (final c in [_code, _value, _min, _cap, _maxUses]) {
      c.dispose();
    }
    super.dispose();
  }

  Voucher _build() => Voucher(
        code: Voucher.normalize(_code.text),
        type: _type,
        value: double.tryParse(_value.text) ?? 0,
        minSubtotal: double.tryParse(_min.text) ?? 0,
        maxDiscount: double.tryParse(_cap.text) ?? 0,
        maxUses: int.tryParse(_maxUses.text) ?? 0,
        usedCount: widget.voucher?.usedCount ?? 0,
        oncePerCustomer: _once,
        active: _active,
        expiresAt: _expires,
      );

  void _generate() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    _code.text = 'AREESH${List.generate(4, (_) => chars[r.nextInt(chars.length)]).join()}';
    setState(() {});
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _expires ?? now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 3)),
    );
    if (d != null) setState(() => _expires = DateTime(d.year, d.month, d.day, 23, 59, 59));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final v = _build();
    final ok = await context.runAdmin(
      sl<AdminRepository>().saveVoucher(v, isNew: _isNew),
      success: context.tr('Voucher ${v.code} saved', 'تم حفظ الكوبون ${v.code}'),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) context.go('/admin/vouchers');
  }

  Future<void> _delete() async {
    final v = widget.voucher!;
    if (!await context.confirm(
      title: context.tr('Delete ${v.code}?', 'حذف ${v.code}؟'),
      message: context.tr(
        'Customers won\'t be able to use it any more. Past orders keep their discount. Tip: switch "Active" off to pause it instead.',
        'لن يتمكن العملاء من استخدامه بعد الآن، وتبقى الطلبات السابقة بخصمها. نصيحة: أوقف "فعّال" لإيقافه مؤقتًا.',
      ),
    )) {
      return;
    }
    if (!mounted) return;
    final ok = await context.runAdmin(sl<AdminRepository>().deleteVoucher(v.code), success: context.tr('Voucher deleted', 'تم حذف الكوبون'));
    if (ok && mounted) context.go('/admin/vouchers');
  }

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];
    const gap = SizedBox(height: 14);
    final v = _build();
    final example = v.discountFor(subtotal: 1000, delivery: 60);

    String? positive(String? s) {
      final n = double.tryParse((s ?? '').trim());
      if (n == null || n < 0) return context.tr('Enter a valid number', 'أدخل رقمًا صحيحًا');
      return null;
    }

    final form = Form(
      key: _form,
      onChanged: () => setState(() {}),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FormSection(context.tr('Code', 'الكود'), icon: Icons.local_offer_outlined),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextFormField(
                  controller: _code,
                  enabled: _isNew,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9_-]')),
                    LengthLimitingTextInputFormatter(24),
                  ],
                  style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
                  validator: (s) => (s ?? '').trim().length < 3 ? context.tr('At least 3 characters', '٣ أحرف على الأقل') : null,
                  decoration: InputDecoration(
                    labelText: context.tr('Voucher code', 'كود الكوبون'),
                    helperText: _isNew
                        ? context.tr('Letters and numbers, e.g. RAMADAN15', 'حروف وأرقام إنجليزية، مثل RAMADAN15')
                        : context.tr('The code can\'t be changed after creating it.', 'لا يمكن تغيير الكود بعد إنشائه.'),
                  ),
                ),
              ),
              if (_isNew) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: IconButton.filledTonal(
                    tooltip: context.tr('Generate', 'توليد'),
                    icon: const Icon(Icons.casino_rounded),
                    onPressed: _generate,
                  ),
                ),
              ],
            ]),
            gap,
            SegmentedButton<VoucherType>(
              showSelectedIcon: false,
              segments: [for (final t in VoucherType.values) ButtonSegment(value: t, label: Text(context.voucherTypeLabel(t)))],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            gap,
            Wrap(spacing: 12, runSpacing: 12, children: [
              if (_type != VoucherType.freeDelivery)
                SizedBox(
                  width: 170,
                  child: TextFormField(
                    controller: _value,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: digits,
                    validator: (s) {
                      final n = double.tryParse((s ?? '').trim());
                      if (n == null || n <= 0) return context.tr('Must be more than 0', 'يجب أن يكون أكبر من ٠');
                      if (_type == VoucherType.percent && n > 100) return context.tr('Max 100%', 'الحد الأقصى ١٠٠٪');
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: _type == VoucherType.percent ? context.tr('Percent off', 'نسبة الخصم %') : context.tr('Amount off (EGP)', 'قيمة الخصم (ج.م)'),
                      suffixText: _type == VoucherType.percent ? '%' : null,
                    ),
                  ),
                ),
              if (_type == VoucherType.percent)
                SizedBox(
                  width: 200,
                  child: TextFormField(
                    controller: _cap,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: digits,
                    validator: positive,
                    decoration: InputDecoration(
                      labelText: context.tr('Max discount (EGP)', 'أقصى خصم (ج.م)'),
                      helperText: context.tr('0 = no cap', '٠ = بدون حد'),
                    ),
                  ),
                ),
              SizedBox(
                width: 200,
                child: TextFormField(
                  controller: _min,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: digits,
                  validator: positive,
                  decoration: InputDecoration(
                    labelText: context.tr('Minimum order (EGP)', 'الحد الأدنى للطلب (ج.م)'),
                    helperText: context.tr('0 = any order', '٠ = أي طلب'),
                  ),
                ),
              ),
            ]),
          ]),
        ),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FormSection(context.tr('Limits', 'القيود'), icon: Icons.rule_rounded),
            SizedBox(
              width: 220,
              child: TextFormField(
                controller: _maxUses,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: context.tr('Total uses allowed', 'إجمالي مرات الاستخدام'),
                  helperText: context.tr('0 = unlimited', '٠ = غير محدود'),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Once per customer', 'مرة واحدة لكل عميل')),
              subtitle: _isNew ? null : Text(context.tr('Applies to future uses.', 'يُطبق على الاستخدامات القادمة.')),
              value: _once,
              onChanged: (b) => setState(() => _once = b),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Active', 'فعّال')),
              subtitle: Text(context.tr('Off = customers can\'t use it', 'عند الإيقاف لا يمكن استخدامه')),
              value: _active,
              onChanged: (b) => setState(() => _active = b),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_rounded),
              title: Text(context.tr('Expiry date', 'تاريخ الانتهاء')),
              subtitle: Text(_expires == null ? context.tr('Never expires', 'لا ينتهي') : context.shortDate(_expires!)),
              trailing: Wrap(children: [
                if (_expires != null)
                  IconButton(
                    tooltip: context.tr('Remove', 'إزالة'),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() => _expires = null),
                  ),
                TextButton(onPressed: _pickDate, child: Text(context.tr('Choose', 'اختر'))),
              ]),
            ),
          ]),
        ),
        Card(
          color: AppColors.gold.withValues(alpha: .12),
          child: ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: Text(context.tr('Example', 'مثال')),
            subtitle: Text(context.tr(
              'An order of ${context.money(1000)} gets ${context.money(example)} off.',
              'طلب بقيمة ${context.money(1000)} يحصل على خصم ${context.money(example)}.',
            )),
          ),
        ),
      ]),
    );

    final usage = widget.voucher == null ? null : _Redemptions(voucher: widget.voucher!);
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return AdminPage(
      title: _isNew ? context.tr('New voucher', 'كوبون جديد') : widget.voucher!.code,
      actions: [
        if (!_isNew)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(context.tr('Delete', 'حذف')),
            onPressed: _delete,
          ),
        OutlinedButton(onPressed: () => context.go('/admin/vouchers'), child: Text(context.tr('Cancel', 'إلغاء'))),
        FilledButton.icon(
          icon: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.save_rounded),
          label: Text(context.tr('Save', 'حفظ')),
          onPressed: _saving ? null : _save,
        ),
      ],
      children: [
        if (usage == null)
          form
        else if (wide)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 3, child: form),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: usage),
          ])
        else
          Column(children: [form, usage]),
      ],
    );
  }
}

/// Who used this voucher, newest first.
class _Redemptions extends StatelessWidget {
  const _Redemptions({required this.voucher});
  final Voucher voucher;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LiveListCubit<VoucherRedemption>(sl<AdminRepository>().watchRedemptions(voucher.code)),
      child: BlocBuilder<LiveListCubit<VoucherRedemption>, LiveList<VoucherRedemption>>(
        builder: (context, state) {
          final total = state.items.fold<double>(0, (s, r) => s + r.discount);
          return Panel(
            title: '${context.tr('Used by', 'استخدمه')} (${state.items.length})',
            trailing: state.items.isEmpty
                ? null
                : Text('− ${context.money(total)}', style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.w800)),
            child: state.loading
                ? const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                : state.items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(context.tr('No one has used this code yet.', 'لم يستخدم أحد هذا الكود بعد.'), textAlign: TextAlign.center),
                      )
                    : Column(children: [
                        for (final r in state.items)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            leading: const CircleAvatar(child: Icon(Icons.person_rounded, size: 18)),
                            title: Text(r.name.isEmpty ? r.email : r.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text([if (r.name.isNotEmpty) r.email, if (r.at != null) context.dateTime(r.at!)].join(' · ')),
                            trailing: Text('− ${context.money(r.discount)}'),
                            onTap: r.orderId.isEmpty ? null : () => context.go('/admin/orders/${r.orderId}'),
                          ),
                      ]),
          );
        },
      ),
    );
  }
}
