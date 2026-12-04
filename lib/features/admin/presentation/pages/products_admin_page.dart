import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/localized_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/admin_domain.dart';
import '../admin_cubits.dart';
import '../admin_ui.dart';
import '../widgets/admin_widgets.dart';

class ProductsAdminPage extends StatelessWidget {
  const ProductsAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminProductsCubit>().state;
    final products = state.items;

    return AdminPage(
      title: context.tr('Products', 'المنتجات'),
      subtitle: context.tr('Changes appear in the app and website instantly.', 'التعديلات تظهر في التطبيق والموقع فورًا.'),
      actions: [
        FilledButton.icon(
          icon: const Icon(Icons.add_rounded),
          label: Text(context.tr('Add product', 'إضافة منتج')),
          onPressed: () => context.go('/admin/products/new'),
        ),
      ],
      children: [
        if (state.loading)
          const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
        else if (products.isEmpty)
          const PublishStarterCard()
        else
          Card(
            child: Column(children: [
              for (var i = 0; i < products.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _ProductRow(product: products[i]),
              ],
            ]),
          ),
      ],
    );
  }
}

/// Shown while the database has no catalogue: the store is using the
/// built-in starter products, which the owner can copy in to edit.
class PublishStarterCard extends StatefulWidget {
  const PublishStarterCard({super.key});
  @override
  State<PublishStarterCard> createState() => _PublishStarterCardState();
}

class _PublishStarterCardState extends State<PublishStarterCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(children: [
          const Icon(Icons.cloud_upload_outlined, size: 48, color: AppColors.gold),
          const SizedBox(height: 12),
          Text(
            context.tr('Your store is showing the starter catalogue', 'متجرك يعرض الكتالوج المبدئي'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr(
              'Publish the 5 starter oils and 6 recipes to the database to edit prices, stock and text — or start from scratch with "Add".',
              'انشر الزيوت الخمسة والوصفات الست المبدئية في قاعدة البيانات لتعديل الأسعار والمخزون والنصوص — أو ابدأ من الصفر بزر "إضافة".',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: _busy
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.publish_rounded),
            label: Text(context.tr('Publish starter catalogue', 'نشر الكتالوج المبدئي')),
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    await context.runAdmin(
                      sl<AdminRepository>().publishStarterCatalogue(),
                      success: context.tr('Catalogue published', 'تم نشر الكتالوج'),
                    );
                    if (mounted) setState(() => _busy = false);
                  },
          ),
        ]),
      );
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product});
  final Product product;

  Product _with({bool? inStock, bool? featured}) => Product(
        id: product.id,
        name: product.name,
        shortDescription: product.shortDescription,
        description: product.description,
        tastingNotes: product.tastingNotes,
        highlights: product.highlights,
        category: product.category,
        categoryId: product.categoryId,
        price: product.price,
        compareAtPrice: product.compareAtPrice,
        volumeMl: product.volumeMl,
        accentColor: product.accentColor,
        imageUrl: product.imageUrl,
        inStock: inStock ?? product.inStock,
        featured: featured ?? product.featured,
        sortOrder: product.sortOrder,
      );

  @override
  Widget build(BuildContext context) {
    final p = product;
    final t = Theme.of(context).textTheme;
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final repo = sl<AdminRepository>();

    return InkWell(
      onTap: () => context.go('/admin/products/${p.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          SizedBox(width: 56, height: 68, child: ProductImage(product: p, borderRadius: 10)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name.of(context), maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text('${p.volumeMl} ml · ${p.category.of(context)}', style: t.bodySmall),
              const SizedBox(height: 4),
              Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(context.money(p.price), style: t.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800)),
                if (p.onSale)
                  Text(context.money(p.compareAtPrice!),
                      style: t.bodySmall?.copyWith(decoration: TextDecoration.lineThrough)),
                if (!p.inStock)
                  Text(context.tr('· Sold out', '· نفد'), style: t.bodySmall?.copyWith(color: Colors.red.shade400, fontWeight: FontWeight.w700)),
              ]),
            ]),
          ),
          IconButton(
            tooltip: context.tr('Featured on home page', 'مميز في الصفحة الرئيسية'),
            icon: Icon(p.featured ? Icons.star_rounded : Icons.star_outline_rounded, color: p.featured ? AppColors.gold : null),
            onPressed: () => context.runAdmin(
              repo.saveProduct(_with(featured: !p.featured)),
              success: p.featured
                  ? context.tr('Removed from home page', 'أزيل من الصفحة الرئيسية')
                  : context.tr('Featured on home page', 'أصبح مميزًا في الرئيسية'),
            ),
          ),
          if (!narrow) ...[
            Text(context.tr('In stock', 'متوفر'), style: t.bodySmall),
            const SizedBox(width: 4),
          ],
          Switch(
            value: p.inStock,
            onChanged: (v) => context.runAdmin(
              repo.saveProduct(_with(inStock: v)),
              success: v ? context.tr('Back in stock', 'عاد للمخزون') : context.tr('Marked sold out', 'تم تحديده كنافد'),
            ),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Editor
// ---------------------------------------------------------------------------

/// Oil colours for the bottle illustration (used when there is no photo).
const _oilColors = [0xFFC9A227, 0xFF9DB33C, 0xFF6E8B1E, 0xFFE0B83E, 0xFF55692B, 0xFFB5651D, 0xFF8FA31E, 0xFFD4A017];

class ProductEditorPage extends StatelessWidget {
  const ProductEditorPage({super.key, this.productId});

  /// Null for a new product.
  final String? productId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminProductsCubit>().state;
    if (productId != null && state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final existing = productId == null ? null : state.items.where((p) => p.id == productId).firstOrNull;
    if (productId != null && existing == null) {
      return AdminPage(
        title: context.tr('Product', 'المنتج'),
        children: [AdminEmpty(icon: Icons.search_off_rounded, message: context.tr('Product not found.', 'المنتج غير موجود.'))],
      );
    }
    final nextSort = state.items.isEmpty ? 0 : state.items.map((p) => p.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    return _ProductForm(key: ValueKey(productId ?? 'new'), product: existing, nextSortOrder: nextSort);
  }
}

class _ProductForm extends StatefulWidget {
  const _ProductForm({super.key, required this.product, required this.nextSortOrder});
  final Product? product;
  final int nextSortOrder;

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  final _form = GlobalKey<FormState>();
  late final _name = LocalizedControllers(widget.product?.name);
  late final _short = LocalizedControllers(widget.product?.shortDescription);
  late final _desc = LocalizedControllers(widget.product?.description);
  late final _notes = LocalizedControllers(widget.product?.tastingNotes);
  late final _highlights = LocalizedControllers.fromLines(widget.product?.highlights ?? const []);
  late final _category = LocalizedControllers(widget.product?.category ?? const LocalizedText('Extra Virgin', 'بكر ممتاز'));
  late final _price = TextEditingController(text: _num(widget.product?.price));
  late final _compare = TextEditingController(text: _num(widget.product?.compareAtPrice));
  late final _volume = TextEditingController(text: _num(widget.product?.volumeMl ?? 500));
  late final _image = TextEditingController(text: widget.product?.imageUrl ?? '');
  late final _sort = TextEditingController(text: '${widget.product?.sortOrder ?? widget.nextSortOrder}');
  late int _color = widget.product?.accentColor ?? _oilColors.first;
  late bool _inStock = widget.product?.inStock ?? true;
  late bool _featured = widget.product?.featured ?? false;
  bool _saving = false;

  static String _num(num? v) => v == null ? '' : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

  @override
  void dispose() {
    for (final c in [_name, _short, _desc, _notes, _highlights, _category]) {
      c.dispose();
    }
    for (final c in [_price, _compare, _volume, _image, _sort]) {
      c.dispose();
    }
    super.dispose();
  }

  Product _build() {
    final cat = _category.value;
    final catId = cat.en.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
    final compare = double.tryParse(_compare.text.trim());
    return Product(
      id: widget.product?.id ?? '',
      name: _name.value,
      shortDescription: _short.value,
      description: _desc.value,
      tastingNotes: _notes.value,
      highlights: _highlights.lines,
      category: cat,
      categoryId: catId.isEmpty ? 'oil' : catId,
      price: double.tryParse(_price.text.trim()) ?? 0,
      compareAtPrice: (compare == null || compare <= 0) ? null : compare,
      volumeMl: int.tryParse(_volume.text.trim()) ?? 0,
      accentColor: _color,
      imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
      inStock: _inStock,
      featured: _featured,
      sortOrder: int.tryParse(_sort.text.trim()) ?? 0,
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await context.runAdmin(
      sl<AdminRepository>().saveProduct(_build()),
      success: context.tr('Product saved', 'تم حفظ المنتج'),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) context.go('/admin/products');
  }

  Future<void> _delete() async {
    final p = widget.product!;
    final yes = await context.confirm(
      title: context.tr('Delete ${p.name.en}?', 'حذف ${p.name.ar}؟'),
      message: context.tr(
        'It disappears from the store. Past orders keep their details. Tip: switch "In stock" off to hide it temporarily instead.',
        'سيختفي من المتجر، وتبقى الطلبات السابقة كما هي. نصيحة: أوقف "متوفر" لإخفائه مؤقتًا بدلاً من الحذف.',
      ),
    );
    if (!yes || !mounted) return;
    final ok = await context.runAdmin(sl<AdminRepository>().deleteProduct(p.id), success: context.tr('Product deleted', 'تم حذف المنتج'));
    if (ok && mounted) context.go('/admin/products');
  }

  String? _requiredNumber(String? v, {bool allowEmpty = false}) {
    if ((v ?? '').trim().isEmpty) return allowEmpty ? null : context.tr('Required', 'مطلوب');
    final n = double.tryParse(v!.trim());
    if (n == null || n < 0) return context.tr('Enter a valid number', 'أدخل رقمًا صحيحًا');
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.product == null;
    const gap = SizedBox(height: 14);
    final numbers = [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
    ];
    final preview = _build();
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    final form = Form(
      key: _form,
      onChanged: () => setState(() {}),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FormSection(context.tr('Basics', 'الأساسيات'), icon: Icons.info_outline_rounded),
            BilingualField(label: context.tr('Name', 'الاسم'), en: _name.en, ar: _name.ar, required: true),
            gap,
            BilingualField(label: context.tr('Category', 'الفئة'), en: _category.en, ar: _category.ar, required: true),
            gap,
            BilingualField(label: context.tr('Short description', 'وصف قصير'), en: _short.en, ar: _short.ar, maxLines: 2),
          ]),
        ),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FormSection(context.tr('Price & stock', 'السعر والمخزون'), icon: Icons.sell_outlined),
            Wrap(spacing: 12, runSpacing: 12, children: [
              SizedBox(
                width: 160,
                child: TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: numbers,
                  validator: (v) => _requiredNumber(v),
                  decoration: InputDecoration(labelText: context.tr('Price (EGP)', 'السعر (ج.م)')),
                ),
              ),
              SizedBox(
                width: 200,
                child: TextFormField(
                  controller: _compare,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: numbers,
                  validator: (v) => _requiredNumber(v, allowEmpty: true),
                  decoration: InputDecoration(
                    labelText: context.tr('Was price (optional)', 'السعر قبل الخصم (اختياري)'),
                    helperText: context.tr('Shows a sale badge', 'يظهر شارة خصم'),
                  ),
                ),
              ),
              SizedBox(
                width: 140,
                child: TextFormField(
                  controller: _volume,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) => _requiredNumber(v),
                  decoration: InputDecoration(labelText: context.tr('Size (ml)', 'الحجم (مل)')),
                ),
              ),
              SizedBox(
                width: 140,
                child: TextFormField(
                  controller: _sort,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: context.tr('Display order', 'ترتيب العرض'),
                    helperText: context.tr('Lower shows first', 'الأقل يظهر أولاً'),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('In stock', 'متوفر')),
              subtitle: Text(context.tr('Off = customers see "Sold out"', 'عند الإيقاف يرى العملاء "نفد"')),
              value: _inStock,
              onChanged: (v) => setState(() => _inStock = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Featured on home page', 'مميز في الصفحة الرئيسية')),
              value: _featured,
              onChanged: (v) => setState(() => _featured = v),
            ),
          ]),
        ),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FormSection(context.tr('Details page', 'صفحة التفاصيل'), icon: Icons.article_outlined),
            BilingualField(label: context.tr('Description', 'الوصف'), en: _desc.en, ar: _desc.ar, maxLines: 5),
            gap,
            BilingualField(label: context.tr('Tasting notes', 'ملاحظات التذوق'), en: _notes.en, ar: _notes.ar, maxLines: 2),
            gap,
            BilingualField(
              label: context.tr('Highlights (one per line)', 'المميزات (سطر لكل ميزة)'),
              en: _highlights.en,
              ar: _highlights.ar,
              maxLines: 5,
            ),
          ]),
        ),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FormSection(context.tr('Look', 'الشكل'), icon: Icons.palette_outlined),
            TextFormField(
              controller: _image,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: context.tr('Photo URL (optional)', 'رابط الصورة (اختياري)'),
                helperText: context.tr(
                  'Paste a link to a photo (https://…). Without one, a bottle illustration is drawn.',
                  'الصق رابط صورة (https://…). بدونها تُرسم زجاجة توضيحية.',
                ),
                helperMaxLines: 2,
              ),
            ),
            const SizedBox(height: 16),
            Text(context.tr('Bottle colour', 'لون الزجاجة')),
            const SizedBox(height: 8),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final c in _oilColors)
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _color = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: _color == c ? 3 : 1,
                        color: _color == c ? Theme.of(context).colorScheme.onSurface : Colors.black12,
                      ),
                    ),
                    child: _color == c ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
                  ),
                ),
            ]),
          ]),
        ),
      ]),
    );

    final previewCard = Panel(
      title: context.tr('Preview', 'معاينة'),
      child: AspectRatio(
        aspectRatio: .8,
        child: ClipRRect(borderRadius: BorderRadius.circular(16), child: ProductImage(product: preview, borderRadius: 16)),
      ),
    );

    return AdminPage(
      title: isNew ? context.tr('New product', 'منتج جديد') : preview.name.of(context),
      actions: [
        if (!isNew)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(context.tr('Delete', 'حذف')),
            onPressed: _delete,
          ),
        OutlinedButton(
          onPressed: () => context.go('/admin/products'),
          child: Text(context.tr('Cancel', 'إلغاء')),
        ),
        FilledButton.icon(
          icon: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.save_rounded),
          label: Text(context.tr('Save', 'حفظ')),
          onPressed: _saving ? null : _save,
        ),
      ],
      children: [
        wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: form),
                const SizedBox(width: 16),
                Expanded(child: previewCard),
              ])
            : form,
      ],
    );
  }
}
