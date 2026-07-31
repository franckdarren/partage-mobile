import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partage/app.dart';
import 'package:partage/core/theme/app_colors.dart';

void main() {
  group('Socle de thème (Phase 0)', () {
    testWidgets('démarre en thème clair et applique la palette claire', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: PartageApp()));

      final theme = Theme.of(tester.element(find.byType(Scaffold)));

      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.light.primary);
      expect(theme.colorScheme.surface, const Color(0xFFF3FAFF));
    });

    testWidgets('bascule vers le thème sombre et applique la palette sombre', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: PartageApp()));

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      final theme = Theme.of(tester.element(find.byType(Scaffold)));

      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppColors.dark.primary);
      expect(theme.colorScheme.surface, const Color(0xFF00161E));
    });

    testWidgets(
      'les couleurs de catégorie sont identiques dans les deux thèmes',
      (tester) async {
        await tester.pumpWidget(const ProviderScope(child: PartageApp()));

        CategoryColors lire() =>
            Theme.of(tester.element(find.byType(Scaffold)))
                .extension<CategoryColors>()!;

        final enClair = lire();

        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        final enSombre = lire();

        // Choix délibéré : ces couleurs sont un code de marque, pas des
        // surfaces tonales. Voir design/partage/DESIGN_DARK.md.
        expect(enSombre.alimentationFond, enClair.alimentationFond);
        expect(enSombre.vetementsFond, enClair.vetementsFond);
        expect(enSombre.objetsFond, enClair.objetsFond);
      },
    );

    test('les deux palettes déclarent la bonne luminosité', () {
      expect(AppColors.light.brightness, Brightness.light);
      expect(AppColors.dark.brightness, Brightness.dark);
    });
  });
}
