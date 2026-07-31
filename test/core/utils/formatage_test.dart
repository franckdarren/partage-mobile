import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:partage/core/utils/formatage.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
  });

  group('Formatage.distance', () {
    test('arrondit à 50 m sous le kilomètre', () {
      // L'arrondi est volontaire : afficher « 347 m » suggérerait une
      // précision que la localisation floutée (~300 m) n'a pas.
      expect(Formatage.distance(347), '350 m');
      expect(Formatage.distance(500), '500 m');
      expect(Formatage.distance(12), '0 m');
      expect(Formatage.distance(30), '50 m');
    });

    test('bascule proprement en kilomètres au seuil', () {
      expect(Formatage.distance(980), '1 km');
      expect(Formatage.distance(1000), '1 km');
      expect(Formatage.distance(1234), '1,2 km');
      expect(Formatage.distance(12040), '12 km');
    });

    test('emploie la virgule décimale française', () {
      expect(Formatage.distance(2500), contains(','));
      expect(Formatage.distance(2500), isNot(contains('.')));
    });
  });

  group('Formatage.tempsRestant', () {
    final maintenant = DateTime(2026, 7, 31, 12);

    test('signale un don expiré', () {
      expect(
        Formatage.tempsRestant(
          maintenant.subtract(const Duration(hours: 1)),
          maintenant: maintenant,
        ),
        'Expiré',
      );
    });

    test('exprime les minutes, heures et jours', () {
      expect(
        Formatage.tempsRestant(
          maintenant.add(const Duration(minutes: 45)),
          maintenant: maintenant,
        ),
        '45 min restantes',
      );
      expect(
        Formatage.tempsRestant(
          maintenant.add(const Duration(hours: 2)),
          maintenant: maintenant,
        ),
        '2 h restantes',
      );
      expect(
        Formatage.tempsRestant(
          maintenant.add(const Duration(days: 3)),
          maintenant: maintenant,
        ),
        '3 j restants',
      );
    });

    test('accorde le singulier', () {
      expect(
        Formatage.tempsRestant(
          maintenant.add(const Duration(hours: 1, minutes: 5)),
          maintenant: maintenant,
        ),
        '1 h restante',
      );
      expect(
        Formatage.tempsRestant(
          maintenant.add(const Duration(days: 1, hours: 2)),
          maintenant: maintenant,
        ),
        '1 j restant',
      );
    });
  });

  group('Formatage.expireDans', () {
    final maintenant = DateTime(2026, 7, 31, 12);

    test('reprend la formulation de la carte flottante', () {
      expect(
        Formatage.expireDans(
          maintenant.add(const Duration(hours: 2)),
          maintenant: maintenant,
        ),
        'Expire dans 2 h',
      );
    });

    test('dit « demain » plutôt que « dans 1 j »', () {
      expect(
        Formatage.expireDans(
          maintenant.add(const Duration(days: 1, hours: 3)),
          maintenant: maintenant,
        ),
        'Expire demain',
      );
    });
  });

  group('Formatage des dates', () {
    test('heure au format français', () {
      expect(Formatage.heure(DateTime(2026, 7, 31, 18, 30)), '18:30');
    });

    test('ancienneté du compte', () {
      expect(Formatage.membreDepuis(DateTime(2023, 4, 11)), 'Membre depuis 2023');
    });
  });
}
