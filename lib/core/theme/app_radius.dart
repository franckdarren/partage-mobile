import 'package:flutter/widgets.dart';

/// Rayons d'arrondi de Partage+.
///
/// ⚠️ Le frontmatter de `design/partage/DESIGN.md` et la configuration
/// Tailwind des maquettes se contredisent sur les valeurs. Arbitrage acté
/// (cf. CLAUDE.md § Design system) : **les captures font foi**.
abstract final class AppRadius {
  /// Petits éléments : badges internes, séparateurs arrondis.
  static const double sm = 4;

  /// Boutons et champs de saisie.
  static const double button = 12;

  /// Cartes et conteneurs — « objets distincts et tactiles ».
  static const double card = 16;

  /// Modales et feuilles inférieures.
  static const double sheet = 24;

  /// Chips, marqueurs de carte, pastilles de statut : forme pilule.
  static const double full = 9999;

  static const BorderRadius smRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius buttonRadius = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius vignetteRadius = BorderRadius.all(
    Radius.circular(8),
  );
  static const BorderRadius cardRadius = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius sheetRadius = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius fullRadius = BorderRadius.all(
    Radius.circular(full),
  );
}
