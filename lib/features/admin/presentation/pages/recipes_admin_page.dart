import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../products/presentation/bloc/products_bloc.dart';
import '../../../recipes/domain/recipe_domain.dart';
import '../../../recipes/presentation/widgets/recipe_card.dart';
import '../../domain/admin_domain.dart';
import '../admin_cubits.dart';
import '../admin_ui.dart';
import '../widgets/admin_widgets.dart';
import 'products_admin_page.dart';

class RecipesAdminPage extends StatelessWidget {
  const RecipesAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminRecipesCubit>().state;
    final products = context.watch<ProductsBloc>().state.products;
    final recipes = state.items;

    return AdminPage(
      title: context.tr('Recipes', 'الوصفات'),
      subtitle: context.tr('Each recipe promotes one of your oils.', 'كل وصفة تروّج لأحد زيوتك.'),
      actions: [
        FilledButton.icon(
          icon: const Icon(Icons.add_rounded),
          label: Text(context.tr('Add recipe', 'إضافة وصفة')),
          onPressed: () => context.go('/admin/recipes/new'),
        ),
      ],
      children: [
        if (state.loading)
          const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
        else if (recipes.isEmpty)
          const PublishStarterCard()
        else
          Card(
            child: Column(children: [
              for (var i = 0; i < recipes.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(width: 56, height: 56, child: RecipeArt(recipe: recipes[i], iconSize: 22)),
                  ),
                  title: Text(recipes[i].title.of(context), style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    '${recipes[i].minutes} ${context.tr('min', 'دقيقة')} · '
                    '${products.where((p) => p.id == recipes[i].productId).firstOrNull?.name.of(context) ?? '—'}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/admin/recipes/${recipes[i].id}'),
                ),
              ],
            ]),
          ),
      ],
    );
  }
}

const _artColors = [0xFF55692B, 0xFFC9A227, 0xFF8C4A2F, 0xFF2F5D50, 0xFFB5651D, 0xFF6E8B1E, 0xFF7A3E48, 0xFF3B6E8F];

class RecipeEditorPage extends StatelessWidget {
  const RecipeEditorPage({super.key, this.recipeId});
  final String? recipeId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminRecipesCubit>().state;
    if (recipeId != null && state.loading) return const Center(child: CircularProgressIndicator());
    final existing = recipeId == null ? null : state.items.where((r) => r.id == recipeId).firstOrNull;
    if (recipeId != null && existing == null) {
      return AdminPage(
        title: context.tr('Recipe', 'الوصفة'),
        children: [AdminEmpty(icon: Icons.search_off_rounded, message: context.tr('Recipe not found.', 'الوصفة غير موجودة.'))],
      );
    }
    final nextSort = state.items.isEmpty ? 0 : state.items.map((r) => r.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    return _RecipeForm(key: ValueKey(recipeId ?? 'new'), recipe: existing, nextSortOrder: nextSort);
  }
}

class _RecipeForm extends StatefulWidget {
  const _RecipeForm({super.key, required this.recipe, required this.nextSortOrder});
  final Recipe? recipe;
  final int nextSortOrder;
  @override
  State<_RecipeForm> createState() => _RecipeFormState();
}

class _RecipeFormState extends State<_RecipeForm> {
  final _form = GlobalKey<FormState>();
  late final _title = LocalizedControllers(widget.recipe?.title);
  late final _summary = LocalizedControllers(widget.recipe?.summary);
  late final _tip = LocalizedControllers(widget.recipe?.tip);
  late final _ingredients = LocalizedControllers.fromLines(widget.recipe?.ingredients ?? const []);
  late final _steps = LocalizedControllers.fromLines(widget.recipe?.steps ?? const []);
  late final _minutes = TextEditingController(text: '${widget.recipe?.minutes ?? 20}');
  late final _servings = TextEditingController(text: '${widget.recipe?.servings ?? 2}');
  late final _image = TextEditingController(text: widget.recipe?.imageUrl ?? '');
  late final _sort = TextEditingController(text: '${widget.recipe?.sortOrder ?? widget.nextSortOrder}');
  late Difficulty _difficulty = widget.recipe?.difficulty ?? Difficulty.easy;
  late String? _productId = widget.recipe?.productId;
  late List<int> _colors = [...(widget.recipe?.colors ?? const [0xFF55692B, 0xFFC9A227])];
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_title, _summary, _tip, _ingredients, _steps]) {
      c.dispose();
    }
    for (final c in [_minutes, _servings, _image, _sort]) {
      c.dispose();
    }
    super.dispose();
  }

  Recipe _build() => Recipe(
        id: widget.recipe?.id ?? '',
        title: _title.value,
        summary: _summary.value,
        minutes: int.tryParse(_minutes.text) ?? 0,
        servings: int.tryParse(_servings.text) ?? 1,
        difficulty: _difficulty,
        ingredients: _ingredients.lines,
        steps: _steps.lines,
        tip: _tip.value,
        productId: _productId ?? '',
        colors: _colors.length < 2 ? [..._colors, ..._colors] : _colors,
        imageUrl: _image.text.trim().isEmpty ? null : _image.text.trim(),
        sortOrder: int.tryParse(_sort.text) ?? 0,
      );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await context.runAdmin(sl<AdminRepository>().saveRecipe(_build()), success: context.tr('Recipe saved', 'تم حفظ الوصفة'));
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) context.go('/admin/recipes');
  }

  Future<void> _delete() async {
    final r = widget.recipe!;
    if (!await context.confirm(
      title: context.tr('Delete "${r.title.en}"?', 'حذف "${r.title.ar}"؟'),
      message: context.tr('This removes it from the app and website.', 'سيتم حذفها من التطبيق والموقع.'),
    )) {
      return;
    }
    if (!mounted) return;
    final ok = await context.runAdmin(sl<AdminRepository>().deleteRecipe(r.id), success: context.tr('Recipe deleted', 'تم حذف الوصفة'));
    if (ok && mounted) context.go('/admin/recipes');
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsBloc>().state.products;
    const gap = SizedBox(height: 14);
    final isNew = widget.recipe == null;
    String diffLabel(Difficulty d) => difficultyLabel(context, d);

    return AdminPage(
      title: isNew ? context.tr('New recipe', 'وصفة جديدة') : _title.value.of(context),
      actions: [
        if (!isNew)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(context.tr('Delete', 'حذف')),
            onPressed: _delete,
          ),
        OutlinedButton(onPressed: () => context.go('/admin/recipes'), child: Text(context.tr('Cancel', 'إلغاء'))),
        FilledButton.icon(
          icon: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.save_rounded),
          label: Text(context.tr('Save', 'حفظ')),
          onPressed: _saving ? null : _save,
        ),
      ],
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                FormSection(context.tr('Recipe', 'الوصفة'), icon: Icons.restaurant_menu_rounded),
                BilingualField(label: context.tr('Title', 'العنوان'), en: _title.en, ar: _title.ar, required: true),
                gap,
                BilingualField(label: context.tr('Summary', 'نبذة'), en: _summary.en, ar: _summary.ar, maxLines: 2),
                gap,
                Wrap(spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  SizedBox(
                    width: 130,
                    child: TextFormField(
                      controller: _minutes,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(labelText: context.tr('Minutes', 'الدقائق')),
                    ),
                  ),
                  SizedBox(
                    width: 130,
                    child: TextFormField(
                      controller: _servings,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(labelText: context.tr('Servings', 'عدد الأفراد')),
                    ),
                  ),
                  SizedBox(
                    width: 130,
                    child: TextFormField(
                      controller: _sort,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(labelText: context.tr('Display order', 'ترتيب العرض')),
                    ),
                  ),
                  SegmentedButton<Difficulty>(
                    showSelectedIcon: false,
                    segments: [for (final d in Difficulty.values) ButtonSegment(value: d, label: Text(diffLabel(d)))],
                    selected: {_difficulty},
                    onSelectionChanged: (s) => setState(() => _difficulty = s.first),
                  ),
                ]),
                gap,
                DropdownButtonFormField<String>(
                  value: products.any((p) => p.id == _productId) ? _productId : null,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: context.tr('Featured oil', 'الزيت المستخدم')),
                  validator: (v) => v == null ? context.tr('Choose an oil', 'اختر زيتًا') : null,
                  items: [
                    for (final p in products) DropdownMenuItem(value: p.id, child: Text('${p.name.of(context)} · ${p.volumeMl} ml')),
                  ],
                  onChanged: (v) => setState(() => _productId = v),
                ),
              ]),
            ),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                FormSection(context.tr('Method', 'الطريقة'), icon: Icons.format_list_numbered_rounded),
                BilingualField(
                  label: context.tr('Ingredients (one per line)', 'المكونات (سطر لكل مكون)'),
                  en: _ingredients.en,
                  ar: _ingredients.ar,
                  maxLines: 8,
                ),
                gap,
                BilingualField(
                  label: context.tr('Steps (one per line)', 'الخطوات (سطر لكل خطوة)'),
                  en: _steps.en,
                  ar: _steps.ar,
                  maxLines: 8,
                ),
                gap,
                BilingualField(
                  label: context.tr('Why our oil makes it special', 'لماذا يميزها زيتنا'),
                  en: _tip.en,
                  ar: _tip.ar,
                  maxLines: 3,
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
                    helperText: context.tr('Without a photo, a coloured illustration is used.', 'بدون صورة تُستخدم رسمة ملوّنة.'),
                  ),
                ),
                const SizedBox(height: 16),
                Text(context.tr('Illustration colours (pick two)', 'ألوان الرسمة (اختر لونين)')),
                const SizedBox(height: 8),
                Wrap(spacing: 10, runSpacing: 10, children: [
                  for (final c in _artColors)
                    FilterChip(
                      avatar: CircleAvatar(backgroundColor: Color(c)),
                      label: Text(_colors.contains(c) ? '${_colors.indexOf(c) + 1}' : ' '),
                      selected: _colors.contains(c),
                      onSelected: (_) => setState(() {
                        if (_colors.contains(c)) {
                          if (_colors.length > 1) _colors.remove(c);
                        } else {
                          _colors = [..._colors, c].reversed.take(2).toList().reversed.toList();
                        }
                      }),
                    ),
                ]),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(height: 120, child: RecipeArt(recipe: _build(), iconSize: 36)),
                ),
              ]),
            ),
          ]),
        ),
      ],
    );
  }
}
