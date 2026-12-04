import 'package:areesh_olive/features/recipes/data/recipe_local_data_source.dart';
import 'package:areesh_olive/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:areesh_olive/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression test: the recipe card used to give its text a fixed 4/9 of the
/// card height, which overflowed (63px) on phones. The text now takes its
/// natural height and the artwork shrinks instead.
void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    required Size size,
    required Locale locale,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: Center(
              child: SizedBox.fromSize(
                size: size,
                child: RecipeCard(recipe: RecipeLocalDataSource.recipes.first),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Sizes the card is rendered at: home carousel (240x300), product page
  // carousel (240x280), the recipes grid on a phone (328 x 180+140*scale).
  const cases = <(Size, double)>[
    (Size(240, 300), 1),
    (Size(240, 280), 1),
    (Size(240, 300), 1.3),
    (Size(328, 320), 1),
    (Size(328, 362), 1.3),
  ];

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final (size, scale) in cases) {
      testWidgets('RecipeCard fits ${size.width}x${size.height} @${scale}x (${locale.languageCode})',
          (tester) async {
        await pumpCard(tester, size: size, locale: locale, textScale: scale);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
