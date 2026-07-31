import 'package:flutter/material.dart';

/// Profondeur et élévation de Partage+.
///
/// `design/partage/DESIGN.md` § Elevation & Depth impose des ombres douces et
/// diffuses : les ombres Material par défaut sont trop dures pour cette
/// interface et ne doivent pas être utilisées.
///
/// ⚠️ **Thème sombre** : une ombre noire sur fond sombre est invisible. En
/// mode sombre, la hiérarchie passe par l'**élévation tonale** — utiliser les
/// paliers `surfaceContainerLowest` → `surfaceContainerHighest` du
/// `ColorScheme` plutôt qu'une ombre portée. Voir [ombresCartes].
abstract final class AppElevation {
  /// Flou des barres translucides (en-tête et navigation).
  static const double flouBarres = 12;

  /// Opacité des barres translucides par-dessus le contenu qui défile.
  static const double opaciteBarres = 0.9;

  /// Niveau 1 — cartes et champs de saisie.
  static const List<BoxShadow> niveau1 = [
    BoxShadow(
      color: Color(0x0A000000), // noir 4 %
      blurRadius: 20,
      offset: Offset(0, 4),
    ),
  ];

  /// Niveau 2 — modales et surfaces temporaires.
  static const List<BoxShadow> niveau2 = [
    BoxShadow(
      color: Color(0x14000000), // noir 8 %
      blurRadius: 30,
      offset: Offset(0, 10),
    ),
  ];

  /// Ombre de carte adaptée au thème.
  ///
  /// Renvoie une liste vide en thème sombre : la distinction avec le fond doit
  /// alors venir de la couleur de surface, pas d'une ombre invisible.
  static List<BoxShadow> ombresCartes(Brightness brightness) {
    return brightness == Brightness.light ? niveau1 : const [];
  }

  /// Ombre de modale adaptée au thème.
  static List<BoxShadow> ombresModales(Brightness brightness) {
    return brightness == Brightness.light ? niveau2 : const [];
  }
}
