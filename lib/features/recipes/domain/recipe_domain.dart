import 'package:equatable/equatable.dart';

import '../../../core/error/failures.dart';
import '../../../core/localization/localized_text.dart';

enum Difficulty { easy, medium, hard }

class Recipe extends Equatable {
  const Recipe({
    required this.id,
    required this.title,
    required this.summary,
    required this.minutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
    required this.tip,
    required this.productId,
    required this.colors,
    this.imageUrl,
    this.sortOrder = 0,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText summary;
  final int minutes;
  final int servings;
  final Difficulty difficulty;
  final List<LocalizedText> ingredients;
  final List<LocalizedText> steps;

  /// How our oil makes this dish special — the promotional note.
  final LocalizedText tip;

  /// The Areesh product featured in this recipe.
  final String productId;

  /// Two ARGB colours for the card artwork when there is no photo.
  final List<int> colors;
  final String? imageUrl;
  final int sortOrder;

  @override
  List<Object?> get props => [id, title];
}

abstract interface class RecipeRepository {
  Future<Result<List<Recipe>>> getRecipes();

  /// Live recipes: updates whenever the owner edits them.
  Stream<List<Recipe>> watchRecipes();
}

class GetRecipes {
  const GetRecipes(this._repo);
  final RecipeRepository _repo;
  Future<Result<List<Recipe>>> call() => _repo.getRecipes();
}

class WatchRecipes {
  const WatchRecipes(this._repo);
  final RecipeRepository _repo;
  Stream<List<Recipe>> call() => _repo.watchRecipes();
}
