import 'package:flutter/material.dart';

/// Typographie de Partage+.
///
/// Police : **Plus Jakarta Sans**, embarquée dans `assets/fonts/` plutôt que
/// chargée via `google_fonts` (cf. CLAUDE.md § Décisions techniques, D6).
///
/// Règle d'accessibilité du design system : **aucun texte de contenu sous
/// 14 px**. Le public cible inclut des personnes peu à l'aise avec le
/// numérique ; la lisibilité prime sur la densité.
///
/// ⚠️ En CSS, `letterSpacing` s'exprime en `em` ; en Flutter, en **pixels
/// logiques**. Les valeurs ci-dessous sont converties :
/// `-0.02em` à 32 px donne `-0.64`, et non `-0.02`.
abstract final class AppTypography {
  static const String famille = 'PlusJakartaSans';

  /// display-lg — 32/40, 700, -0.02em. Titre de marque (« Partage+ »).
  static const TextStyle displayLg = TextStyle(
    fontFamily: famille,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 40 / 32,
    letterSpacing: -0.64,
  );

  /// headline-md — 24/32, 600, -0.01em. Titres d'écran et de section.
  static const TextStyle headlineMd = TextStyle(
    fontFamily: famille,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 32 / 24,
    letterSpacing: -0.24,
  );

  /// title-sm — 18/24, 600. Titres de carte, libellés de boutons principaux.
  static const TextStyle titleSm = TextStyle(
    fontFamily: famille,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
  );

  /// body-lg — 16/24, 400. Corps de texte principal.
  static const TextStyle bodyLg = TextStyle(
    fontFamily: famille,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  /// body-sm — 14/20, 400. Métadonnées (distance, temps restant).
  /// Plancher de lisibilité : ne pas descendre en dessous.
  static const TextStyle bodySm = TextStyle(
    fontFamily: famille,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );

  /// label-caps — 12/16, 700, +0.05em. Étiquettes en capitales
  /// (catégories, statuts). Toujours écrites en majuscules.
  static const TextStyle labelCaps = TextStyle(
    fontFamily: famille,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 16 / 12,
    letterSpacing: 0.6,
  );

  /// Correspondance token → slot Material 3.
  ///
  /// Les slots non renseignés héritent des valeurs Material par défaut ; ils
  /// seront complétés en Phase 1 au fur et à mesure des besoins réels.
  static TextTheme themeTexte(Color couleur) {
    return TextTheme(
      displaySmall: displayLg.copyWith(color: couleur),
      headlineSmall: headlineMd.copyWith(color: couleur),
      titleMedium: titleSm.copyWith(color: couleur),
      bodyLarge: bodyLg.copyWith(color: couleur),
      bodyMedium: bodySm.copyWith(color: couleur),
      labelSmall: labelCaps.copyWith(color: couleur),
    );
  }
}
