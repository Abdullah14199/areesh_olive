import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/error/failures.dart';
import '../../../core/localization/localized_text.dart';
import '../domain/recipe_domain.dart';
import 'recipe_local_data_source.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  RecipeRepositoryImpl(this._db);
  final FirebaseFirestore? _db;
  List<Recipe>? _cache;

  @override
  Future<Result<List<Recipe>>> getRecipes() async {
    if (_cache != null) return Ok(_cache!);
    try {
      final snap = await _db?.collection('recipes').get();
      final remote = snap?.docs.map((d) => fromJson(d.id, d.data())).toList()
        ?..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      _cache = (remote == null || remote.isEmpty) ? RecipeLocalDataSource.recipes : remote;
    } catch (e) {
      debugPrint('Recipes: falling back to starter recipes ($e)');
      _cache = RecipeLocalDataSource.recipes;
    }
    return Ok(_cache!);
  }

  @override
  Stream<List<Recipe>> watchRecipes() {
    final db = _db;
    if (db == null) return Stream.value(RecipeLocalDataSource.recipes);
    return db
        .collection('recipes')
        .snapshots()
        .map((s) {
          final list = s.docs.map((d) => fromJson(d.id, d.data())).toList()
            ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          return list.isEmpty ? RecipeLocalDataSource.recipes : list;
        })
        .handleError((Object e) => debugPrint('Recipes stream: $e'))
        .map((list) => _cache = list);
  }

  static Recipe fromJson(String id, Map<String, dynamic> j) => Recipe(
        id: id,
        title: LocalizedText.fromJson(j['title']),
        summary: LocalizedText.fromJson(j['summary']),
        minutes: (j['minutes'] as num? ?? 0).toInt(),
        servings: (j['servings'] as num? ?? 1).toInt(),
        difficulty: Difficulty.values.firstWhere(
          (d) => d.name == j['difficulty'],
          orElse: () => Difficulty.easy,
        ),
        ingredients: localizedList(j['ingredients']),
        steps: localizedList(j['steps']),
        tip: LocalizedText.fromJson(j['tip']),
        productId: (j['productId'] ?? '') as String,
        colors: (j['colors'] as List? ?? const [0xFF55692B, 0xFFC9A227])
            .map((c) => (c as num).toInt())
            .toList(),
        imageUrl: j['imageUrl'] as String?,
        sortOrder: (j['sortOrder'] as num? ?? 0).toInt(),
      );

  static Map<String, dynamic> toJson(Recipe r) => {
        'title': r.title.toJson(),
        'summary': r.summary.toJson(),
        'minutes': r.minutes,
        'servings': r.servings,
        'difficulty': r.difficulty.name,
        'ingredients': r.ingredients.map((e) => e.toJson()).toList(),
        'steps': r.steps.map((e) => e.toJson()).toList(),
        'tip': r.tip.toJson(),
        'productId': r.productId,
        'colors': r.colors,
        if (r.imageUrl != null) 'imageUrl': r.imageUrl,
        'sortOrder': r.sortOrder,
      };
}
