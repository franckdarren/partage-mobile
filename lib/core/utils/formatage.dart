import 'package:intl/intl.dart';

/// Mise en forme des valeurs affichées, en français.
///
/// Typographie française appliquée : virgule décimale, espace avant l'unité.
/// Les maquettes affichent « 1.2km » (rendu HTML anglophone) ; la version
/// française correcte est « 1,2 km ».
abstract final class Formatage {
  static final NumberFormat _unDecimal = NumberFormat('0.#', 'fr_FR');

  /// Distance lisible à partir d'un nombre de mètres.
  ///
  /// - moins de 1 km : arrondi à 50 m près (« 350 m », « 1 km »)
  /// - au-delà : une décimale (« 1,2 km », « 12 km »)
  ///
  /// L'arrondi grossier sous le kilomètre est délibéré : afficher « 347 m »
  /// suggérerait une précision que la localisation floutée n'a pas
  /// (cf. CLAUDE.md § Confidentialité de la localisation).
  static String distance(int metres) {
    if (metres < 1000) {
      final arrondi = (metres / 50).round() * 50;
      if (arrondi >= 1000) return '1 km';
      return '$arrondi m';
    }
    final km = metres / 1000;
    return '${_unDecimal.format(km)} km';
  }

  /// Temps restant avant expiration, du point de vue de [maintenant].
  ///
  /// « Expiré » · « 45 min restantes » · « 2 h restantes » · « 3 j restants »
  static String tempsRestant(DateTime expiration, {DateTime? maintenant}) {
    final reference = maintenant ?? DateTime.now();
    final restant = expiration.difference(reference);

    if (restant.isNegative) return 'Expiré';
    if (restant.inMinutes < 60) {
      return '${restant.inMinutes} min restantes';
    }
    if (restant.inHours < 24) {
      final heures = restant.inHours;
      return '$heures h ${heures > 1 ? "restantes" : "restante"}';
    }
    final jours = restant.inDays;
    return '$jours j ${jours > 1 ? "restants" : "restant"}';
  }

  /// Formulation courte employée sur la carte flottante de l'écran Explorer :
  /// « Expire dans 2 h ».
  static String expireDans(DateTime expiration, {DateTime? maintenant}) {
    final reference = maintenant ?? DateTime.now();
    final restant = expiration.difference(reference);

    if (restant.isNegative) return 'Expiré';
    if (restant.inMinutes < 60) return 'Expire dans ${restant.inMinutes} min';
    if (restant.inHours < 24) return 'Expire dans ${restant.inHours} h';
    if (restant.inDays == 1) return 'Expire demain';
    return 'Expire dans ${restant.inDays} j';
  }

  /// Heure au format français : « 18:30 ».
  static String heure(DateTime moment) => DateFormat.Hm('fr_FR').format(moment);

  /// Date courte : « 12 oct. ».
  static String dateCourte(DateTime moment) =>
      DateFormat('d MMM', 'fr_FR').format(moment);

  /// Ancienneté d'un compte : « Membre depuis 2023 ».
  static String membreDepuis(DateTime inscription) =>
      'Membre depuis ${inscription.year}';
}
