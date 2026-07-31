import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:partage/app.dart';
import 'package:partage/core/theme/app_colors.dart';
import 'package:partage/core/theme/theme_mode_provider.dart';
import 'package:partage/shared/widgets/structure/partage_bottom_nav.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
  });

  Future<void> lancer(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PartageApp()));
    await tester.pumpAndSettle();
  }

  group('Navigation à quatre onglets', () {
    testWidgets('démarre sur Explorer', (tester) async {
      await lancer(tester);

      expect(find.text('Partage+'), findsOneWidget);
      expect(find.byType(PartageBottomNav), findsOneWidget);
    });

    testWidgets('expose les quatre onglets attendus', (tester) async {
      await lancer(tester);

      for (final onglet in OngletPrincipal.values) {
        expect(
          find.text(onglet.libelle),
          findsOneWidget,
          reason: 'onglet ${onglet.libelle} absent de la barre',
        );
      }
    });

    testWidgets('navigue vers chaque onglet', (tester) async {
      await lancer(tester);

      await tester.tap(find.text('Compte'));
      await tester.pumpAndSettle();
      expect(find.text('Le compte arrive en Phase 8'), findsOneWidget);

      await tester.tap(find.text('Alertes'));
      await tester.pumpAndSettle();
      expect(find.text('Le centre d\'alertes arrive en Phase 9'), findsOneWidget);

      await tester.tap(find.text('Donner'));
      await tester.pumpAndSettle();
      expect(
        find.text('La publication d\'un don arrive en Phase 7'),
        findsOneWidget,
      );
    });

    testWidgets('conserve l\'état de chaque onglet', (tester) async {
      await lancer(tester);

      // `StatefulShellRoute.indexedStack` garde les quatre branches montées :
      // revenir sur un onglet ne le reconstruit pas, donc ne relance pas
      // d'appel réseau.
      await tester.tap(find.text('Compte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explorer'));
      await tester.pumpAndSettle();

      expect(find.text('Partage+'), findsOneWidget);
    });
  });

  group('Bascule de thème', () {
    testWidgets('applique la palette correspondante', (tester) async {
      final conteneur = ProviderContainer();
      addTearDown(conteneur.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: conteneur,
          child: const PartageApp(),
        ),
      );
      await tester.pumpAndSettle();

      ThemeData themeCourant() => Theme.of(
        tester.element(find.byType(PartageBottomNav)),
      );

      conteneur.read(themeModeProvider.notifier).definir(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(themeCourant().colorScheme.primary, AppColors.light.primary);

      conteneur.read(themeModeProvider.notifier).definir(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(themeCourant().colorScheme.primary, AppColors.dark.primary);
      expect(themeCourant().colorScheme.surface, const Color(0xFF00161E));
    });
  });
}
