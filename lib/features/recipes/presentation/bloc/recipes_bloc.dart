import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/recipe_domain.dart';

sealed class RecipesEvent {
  const RecipesEvent();
}

final class RecipesRequested extends RecipesEvent {
  const RecipesRequested();
}

class RecipesState extends Equatable {
  const RecipesState({this.status = LoadStatus.initial, this.recipes = const []});
  final LoadStatus status;
  final List<Recipe> recipes;

  Recipe? byId(String id) {
    final m = recipes.where((r) => r.id == id);
    return m.isEmpty ? null : m.first;
  }

  @override
  List<Object?> get props => [status, recipes];
}

class RecipesBloc extends Bloc<RecipesEvent, RecipesState> {
  RecipesBloc(this._getRecipes, [this._watchRecipes]) : super(const RecipesState()) {
    on<RecipesRequested>((e, emit) async {
      emit(RecipesState(status: LoadStatus.loading, recipes: state.recipes));
      final r = await _getRecipes();
      r.when(
        ok: (list) => emit(RecipesState(status: LoadStatus.success, recipes: list)),
        err: (_) => emit(RecipesState(status: LoadStatus.failure, recipes: state.recipes)),
      );
      final watch = _watchRecipes;
      if (watch != null) {
        await emit.forEach<List<Recipe>>(
          watch(),
          onData: (list) => RecipesState(status: LoadStatus.success, recipes: list),
          onError: (_, __) => state,
        );
      }
    });
  }

  final GetRecipes _getRecipes;
  final WatchRecipes? _watchRecipes;
}
