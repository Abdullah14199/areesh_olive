import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../store/domain/store_settings.dart';
import '../../../store/presentation/announcement_bar.dart';
import '../../../store/presentation/store_settings_cubit.dart';
import '../../domain/admin_domain.dart';
import '../admin_ui.dart';
import '../widgets/admin_widgets.dart';

/// Customise the website and app: ordering, delivery pricing, announcement
/// bar, home headline and contact links. Changes go live immediately.
class StoreSettingsPage extends StatelessWidget {
  const StoreSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<StoreSettingsCubit>().state;
    // Rebuild the form whenever the saved settings change elsewhere.
    return _SettingsForm(key: ValueKey(settings), settings: settings);
  }
}

class _SettingsForm extends StatefulWidget {
  const _SettingsForm({super.key, required this.settings});
  final StoreSettings settings;
  @override
  State<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<_SettingsForm> {
  final _form = GlobalKey<FormState>();
  late final s = widget.settings;
  late bool _accepting = s.acceptingOrders;
  late bool _announce = s.announcementEnabled;
  late final _fee = TextEditingController(text: _num(s.deliveryFee));
  late final _free = TextEditingController(text: _num(s.freeDeliveryThreshold));
  late final _announcement = LocalizedControllers(s.announcement);
  late final _heroTitle = LocalizedControllers(s.heroTitle);
  late final _heroSubtitle = LocalizedControllers(s.heroSubtitle);
  late final _phone = TextEditingController(text: s.contactPhone);
  late final _whatsapp = TextEditingController(text: s.whatsapp);
  late final _instagram = TextEditingController(text: s.instagram);
  late final _facebook = TextEditingController(text: s.facebook);
  bool _saving = false;
  bool _dirty = false;

  static String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    for (final c in [_announcement, _heroTitle, _heroSubtitle]) {
      c.dispose();
    }
    for (final c in [_fee, _free, _phone, _whatsapp, _instagram, _facebook]) {
      c.dispose();
    }
    super.dispose();
  }

  StoreSettings _build() => s.copyWith(
        acceptingOrders: _accepting,
        deliveryFee: double.tryParse(_fee.text) ?? 0,
        freeDeliveryThreshold: double.tryParse(_free.text) ?? 0,
        announcementEnabled: _announce,
        announcement: _announcement.value,
        heroTitle: _heroTitle.value,
        heroSubtitle: _heroSubtitle.value,
        contactPhone: _phone.text.trim(),
        whatsapp: _whatsapp.text.trim(),
        instagram: _instagram.text.trim(),
        facebook: _facebook.text.trim(),
      );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    await context.runAdmin(
      sl<AdminRepository>().saveStoreSettings(_build()),
      success: context.tr('Saved — the store is updated', 'تم الحفظ — تم تحديث المتجر'),
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    final digits = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];
    final preview = _build();

    return AdminPage(
      title: context.tr('Store settings', 'إعدادات المتجر'),
      subtitle: context.tr('Customise the website and the mobile app.', 'خصّص الموقع وتطبيق الموبايل.'),
      maxWidth: 900,
      actions: [
        FilledButton.icon(
          icon: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.save_rounded),
          label: Text(context.tr('Save changes', 'حفظ التغييرات')),
          onPressed: _saving || !_dirty ? null : _save,
        ),
      ],
      children: [
        Form(
          key: _form,
          onChanged: () => setState(() => _dirty = true),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                FormSection(context.tr('Ordering', 'الطلبات'), icon: Icons.storefront_rounded),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('Accepting orders', 'استقبال الطلبات')),
                  subtitle: Text(context.tr(
                    'Turn off to pause checkout (holidays, out of stock…). Customers can still browse.',
                    'أوقفه لإيقاف الطلبات مؤقتًا (إجازة، نفاد المخزون…). يمكن للعملاء التصفح.',
                  )),
                  value: _accepting,
                  onChanged: (v) => setState(() {
                    _accepting = v;
                    _dirty = true;
                  }),
                ),
                gap,
                Wrap(spacing: 12, runSpacing: 12, children: [
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      controller: _fee,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: digits,
                      decoration: InputDecoration(
                        labelText: context.tr('Delivery fee (EGP)', 'رسوم التوصيل (ج.م)'),
                        helperText: context.tr('0 = always free', '٠ = مجاني دائمًا'),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: TextFormField(
                      controller: _free,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: digits,
                      decoration: InputDecoration(
                        labelText: context.tr('Free delivery from (EGP)', 'توصيل مجاني من (ج.م)'),
                        helperText: context.tr('0 = no free-delivery offer', '٠ = بدون عرض توصيل مجاني'),
                      ),
                    ),
                  ),
                ]),
              ]),
            ),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                FormSection(context.tr('Announcement bar', 'شريط الإعلانات'), icon: Icons.campaign_rounded),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('Show at the top of every page', 'إظهاره أعلى كل صفحة')),
                  value: _announce,
                  onChanged: (v) => setState(() {
                    _announce = v;
                    _dirty = true;
                  }),
                ),
                BilingualField(
                  label: context.tr('Message', 'الرسالة'),
                  en: _announcement.en,
                  ar: _announcement.ar,
                  hint: 'Use code WELCOME10 for 10% off your first order',
                ),
                if (preview.showAnnouncement) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: AnnouncementBar(text: preview.announcement.of(context)),
                  ),
                ],
              ]),
            ),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                FormSection(context.tr('Home page headline', 'عنوان الصفحة الرئيسية'), icon: Icons.home_rounded),
                Text(
                  context.tr('Leave empty to use the built-in text.', 'اتركه فارغًا لاستخدام النص الافتراضي.'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                gap,
                BilingualField(label: context.tr('Title', 'العنوان'), en: _heroTitle.en, ar: _heroTitle.ar, maxLines: 2),
                gap,
                BilingualField(label: context.tr('Subtitle', 'العنوان الفرعي'), en: _heroSubtitle.en, ar: _heroSubtitle.ar, maxLines: 3),
              ]),
            ),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                FormSection(context.tr('Contact & social', 'التواصل والسوشيال'), icon: Icons.contact_phone_rounded),
                Text(
                  context.tr('Shown on the "Our Story" page.', 'تظهر في صفحة "قصتنا".'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                gap,
                Wrap(spacing: 12, runSpacing: 12, children: [
                  for (final (c, label, icon) in [
                    (_phone, context.tr('Phone', 'الهاتف'), Icons.phone_rounded),
                    (_whatsapp, 'WhatsApp', Icons.chat_rounded),
                    (_instagram, 'Instagram', Icons.camera_alt_rounded),
                    (_facebook, 'Facebook', Icons.facebook_rounded),
                  ])
                    SizedBox(
                      width: 260,
                      child: TextFormField(
                        controller: c,
                        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
                      ),
                    ),
                ]),
              ]),
            ),
          ]),
        ),
      ],
    );
  }
}
