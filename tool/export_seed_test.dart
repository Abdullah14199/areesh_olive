// Exports the starter catalogue + recipes to JSON for seeding Firestore.
// Run:  flutter test tool/export_seed_test.dart
// Then: node tool/seed_firestore.mjs path/to/service-account.json
import 'dart:convert';
import 'dart:io';

import 'package:areesh_olive/features/products/data/datasources/product_local_data_source.dart';
import 'package:areesh_olive/features/products/data/models/product_model.dart';
import 'package:areesh_olive/features/recipes/data/recipe_local_data_source.dart';
import 'package:areesh_olive/features/recipes/data/recipe_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('export seed json', () {
    final out = Directory('tool/seed')..createSync(recursive: true);
    const enc = JsonEncoder.withIndent('  ');
    File('${out.path}/products.json').writeAsStringSync(enc.convert({
      for (final p in ProductLocalDataSource.products) p.id: ProductModel.toJson(p),
    }));
    File('${out.path}/recipes.json').writeAsStringSync(enc.convert({
      for (final r in RecipeLocalDataSource.recipes) r.id: RecipeRepositoryImpl.toJson(r),
    }));
  });
}
