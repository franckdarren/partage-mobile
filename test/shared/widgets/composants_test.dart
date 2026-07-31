import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partage/core/constants/categorie_don.dart';
import 'package:partage/core/constants/statut_don.dart';
import 'package:partage/core/theme/app_colors.dart';
import 'package:partage/core/theme/app_theme.dart';
import 'package:partage/shared/widgets/boutons/partage_primary_button.dart';
import 'package:partage/shared/widgets/boutons/partage_secondary_button.dart';
import 'package:partage/shared/widgets/cartes/don_card.dart';
import 'package:partage/shared/widgets/cartes/don_list_tile.dart';
import 'package:partage/shared/widgets/controles/segmented_toggle.dart';
import 'package:partage/shared/widgets/indicateurs/category_chip.dart';
import 'package:partage/shared/widgets/indicateurs/status_badge.dart';
import 'package:partage/shared/widgets/structure/empty_state.dart';

/// Enveloppe un composant dans un thème complet.
Widget _sous(Widget composant, {bool sombre = false}) {
  return MaterialApp(
    theme: sombre ? AppTheme.sombre : AppTheme.clair,
    home: Scaffold(body: Center(child: composant)),
  );
}

void main() {
  group('PartagePrimaryButton', () {
    testWidgets('déclenche l\'action au repos', (tester) async {
      var appuis = 0;
      await tester.pumpWidget(
        _sous(
          PartagePrimaryButton(
            libelle: 'Réserver ce don',
            onPressed: () => appuis++,
          ),
        ),
      );

      await tester.tap(find.text('Réserver ce don'));
      expect(appuis, 1);
    });

    testWidgets('n\'est pas actionnable pendant le chargement', (tester) async {
      var appuis = 0;
      await tester.pumpWidget(
        _sous(
          PartagePrimaryButton(
            libelle: 'Réserver ce don',
            libelleChargement: 'Réservation…',
            etat: EtatBoutonAction.chargement,
            onPressed: () => appuis++,
          ),
        ),
      );

      expect(find.text('Réservation…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Réservation…'));
      // Protection contre le double envoi : sur une connexion lente, un
      // second appui créerait une deuxième réservation.
      expect(appuis, 0);
    });

    testWidgets('affiche l\'état de succès', (tester) async {
      await tester.pumpWidget(
        _sous(
          const PartagePrimaryButton(
            libelle: 'Réserver ce don',
            libelleSucces: 'Réservé !',
            etat: EtatBoutonAction.succes,
          ),
        ),
      );

      expect(find.text('Réservé !'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('est inerte sans callback', (tester) async {
      await tester.pumpWidget(
        _sous(const PartagePrimaryButton(libelle: 'Publier le don')),
      );

      await tester.tap(find.text('Publier le don'));
      await tester.pump();
      // Aucune exception : le bouton absorbe l'appui sans rien déclencher.
      expect(tester.takeException(), isNull);
    });
  });

  group('PartageSecondaryButton', () {
    testWidgets('met le libellé en capitales', (tester) async {
      await tester.pumpWidget(
        _sous(PartageSecondaryButton(libelle: 'Voir profil', onPressed: () {})),
      );

      expect(find.text('VOIR PROFIL'), findsOneWidget);
    });
  });

  group('CategoryChip', () {
    testWidgets('affiche le libellé court de chaque catégorie', (tester) async {
      for (final categorie in CategorieDon.values) {
        await tester.pumpWidget(_sous(CategoryChip(categorie: categorie)));
        expect(find.text(categorie.libelleCourt), findsOneWidget);
      }
    });

    testWidgets('garde la même couleur dans les deux thèmes', (tester) async {
      Color fondDe(WidgetTester t) {
        final conteneur = t.widget<Container>(
          find
              .descendant(
                of: find.byType(CategoryChip),
                matching: find.byType(Container),
              )
              .first,
        );
        return (conteneur.decoration! as BoxDecoration).color!;
      }

      await tester.pumpWidget(
        _sous(const CategoryChip(categorie: CategorieDon.nourriture)),
      );
      final enClair = fondDe(tester);

      await tester.pumpWidget(
        _sous(
          const CategoryChip(categorie: CategorieDon.nourriture),
          sombre: true,
        ),
      );
      final enSombre = fondDe(tester);

      expect(enSombre, enClair);
      expect(enClair, CategoryColors.standard.alimentationFond);
    });
  });

  group('StatusBadge', () {
    testWidgets('affiche le libellé de chaque statut', (tester) async {
      for (final statut in StatutDon.values) {
        await tester.pumpWidget(_sous(StatusBadge(statut: statut)));
        expect(find.text(statut.libelle), findsOneWidget);
      }
    });
  });

  group('DonCard', () {
    testWidgets('affiche titre, gratuité, distance et temps restant', (
      tester,
    ) async {
      await tester.pumpWidget(
        _sous(
          SizedBox(
            width: 200,
            child: DonCard(
              titre: 'Panier de légumes bio',
              categorie: CategorieDon.nourriture,
              distanceMetres: 500,
              dateExpiration: DateTime.now().add(const Duration(hours: 2)),
            ),
          ),
        ),
      );

      expect(find.text('Panier de légumes bio'), findsOneWidget);
      expect(find.text('Gratuit'), findsOneWidget);
      expect(find.text('500 m'), findsOneWidget);
      expect(find.text('ALIMENTATION'), findsOneWidget);
    });
  });

  group('DonListTile', () {
    testWidgets('affiche le badge de statut et la métadonnée', (tester) async {
      await tester.pumpWidget(
        _sous(
          const SizedBox(
            width: 360,
            child: DonListTile(
              titre: 'Pains de campagne',
              sousTitre: 'Réservé par Marie L.',
              statut: StatutDon.reserve,
              iconeMeta: Icons.schedule,
              texteMeta: 'RDV à 18:30',
            ),
          ),
        ),
      );

      expect(find.text('Pains de campagne'), findsOneWidget);
      expect(find.text('RÉSERVÉ'), findsOneWidget);
      expect(find.text('RDV à 18:30'), findsOneWidget);
    });

    testWidgets('estompe un don archivé', (tester) async {
      await tester.pumpWidget(
        _sous(
          const SizedBox(
            width: 360,
            child: DonListTile(
              titre: 'Produits laitiers',
              sousTitre: 'Expire demain',
              statut: StatutDon.archive,
            ),
          ),
        ),
      );

      final opacite = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(DonListTile),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacite.opacity, lessThan(1));
    });
  });

  group('SegmentedToggle', () {
    testWidgets('notifie le changement d\'option', (tester) async {
      bool? recu;
      await tester.pumpWidget(
        _sous(
          SizedBox(
            width: 300,
            child: SegmentedToggle<bool>(
              valeur: true,
              onChange: (v) => recu = v,
              options: const [
                OptionSegment(valeur: true, libelle: 'Carte'),
                OptionSegment(valeur: false, libelle: 'Liste'),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Liste'));
      expect(recu, false);
    });
  });

  group('EmptyState', () {
    testWidgets('propose toujours une porte de sortie', (tester) async {
      var appuis = 0;
      await tester.pumpWidget(
        _sous(
          EmptyState(
            icone: Icons.shopping_basket_outlined,
            message: 'Aucune réservation en cours',
            libelleAction: 'Explorer les dons',
            onAction: () => appuis++,
          ),
        ),
      );

      expect(find.text('Aucune réservation en cours'), findsOneWidget);
      await tester.tap(find.text('Explorer les dons'));
      expect(appuis, 1);
    });
  });
}
