import 'package:flutter/material.dart';

/// Palettes de couleurs de Partage+.
///
/// La palette claire reprend à l'identique les tokens de
/// `design/partage/DESIGN.md`. La palette sombre a été dérivée avec
/// l'algorithme Material 3 (HCT) à partir des mêmes couleurs sources —
/// voir `design/partage/DESIGN_DARK.md` pour la méthode et les contrôles.
///
/// Règle : aucune couleur ne doit être écrite en dur ailleurs dans le code.
/// Toujours passer par `Theme.of(context).colorScheme` ou
/// `Theme.of(context).extension<CategoryColors>()`.
abstract final class AppColors {
  // --- Palette claire ------------------------------------------------------
  // Source : design/partage/DESIGN.md (tokens validés).
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,

    primary: Color(0xFF0F5238),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF2D6A4F),
    onPrimaryContainer: Color(0xFFA8E7C5),
    primaryFixed: Color(0xFFB1F0CE),
    primaryFixedDim: Color(0xFF95D4B3),
    onPrimaryFixed: Color(0xFF002114),
    onPrimaryFixedVariant: Color(0xFF0E5138),

    secondary: Color(0xFF8E4E14),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFAB69),
    onSecondaryContainer: Color(0xFF783D01),
    secondaryFixed: Color(0xFFFFDCC4),
    secondaryFixedDim: Color(0xFFFFB780),
    onSecondaryFixed: Color(0xFF2F1400),
    onSecondaryFixedVariant: Color(0xFF6F3800),

    tertiary: Color(0xFF5A4400),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF775B06),
    onTertiaryContainer: Color(0xFFFCD579),
    tertiaryFixed: Color(0xFFFFDF96),
    tertiaryFixedDim: Color(0xFFE7C268),
    onTertiaryFixed: Color(0xFF251A00),
    onTertiaryFixedVariant: Color(0xFF5A4400),

    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),

    surface: Color(0xFFF3FAFF),
    onSurface: Color(0xFF001F29),
    surfaceDim: Color(0xFFBEDFEF),
    surfaceBright: Color(0xFFF3FAFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFE6F6FF),
    surfaceContainer: Color(0xFFD8F2FF),
    surfaceContainerHigh: Color(0xFFCCEDFE),
    surfaceContainerHighest: Color(0xFFC6E8F8),
    onSurfaceVariant: Color(0xFF404943),

    outline: Color(0xFF707973),
    outlineVariant: Color(0xFFBFC9C1),
    inverseSurface: Color(0xFF123441),
    onInverseSurface: Color(0xFFDFF4FF),
    inversePrimary: Color(0xFF95D4B3),
    surfaceTint: Color(0xFF2C694E),
    scrim: Color(0xFF000000),
    shadow: Color(0xFF000000),
  );

  // --- Palette sombre ------------------------------------------------------
  // Dérivée par HCT depuis les mêmes couleurs sources que la palette claire :
  //   primary #0F5238 · secondary #8E4E14 · tertiary #5A4400 · error #BA1A1A
  //   neutre         teinte 225.2 / chroma 20  (redonne #001F29 et #F3FAFF)
  //   neutre-variant teinte 166.9 / chroma 8   (redonne #404943 et #BFC9C1)
  //
  // Les surfaces conservent la teinte bleutée qui fait l'identité du thème
  // clair : le fond sombre est un bleu-nuit désaturé, pas un gris neutre.
  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,

    primary: Color(0xFF95D4B2),
    onPrimary: Color(0xFF003824),
    primaryContainer: Color(0xFF0D5137),
    onPrimaryContainer: Color(0xFFB0F1CD),
    primaryFixed: Color(0xFFB0F1CD),
    primaryFixedDim: Color(0xFF95D4B2),
    onPrimaryFixed: Color(0xFF002113),
    onPrimaryFixedVariant: Color(0xFF0D5137),

    secondary: Color(0xFFFFB781),
    onSecondary: Color(0xFF4E2500),
    secondaryContainer: Color(0xFF703800),
    onSecondaryContainer: Color(0xFFFFDCC4),
    secondaryFixed: Color(0xFFFFDCC4),
    secondaryFixedDim: Color(0xFFFFB781),
    onSecondaryFixed: Color(0xFF301400),
    onSecondaryFixedVariant: Color(0xFF703800),

    tertiary: Color(0xFFE3C376),
    onTertiary: Color(0xFF3E2E00),
    tertiaryContainer: Color(0xFF5A4400),
    onTertiaryContainer: Color(0xFFFFDF96),
    tertiaryFixed: Color(0xFFFFDF96),
    tertiaryFixedDim: Color(0xFFE3C376),
    onTertiaryFixed: Color(0xFF251A00),
    onTertiaryFixedVariant: Color(0xFF5A4400),

    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690004),
    errorContainer: Color(0xFF930009),
    onErrorContainer: Color(0xFFFFDAD5),

    surface: Color(0xFF00161E),
    onSurface: Color(0xFFC8E7F6),
    surfaceDim: Color(0xFF00161E),
    surfaceBright: Color(0xFF1F3D48),
    surfaceContainerLowest: Color(0xFF001017),
    surfaceContainerLow: Color(0xFF001F29),
    surfaceContainer: Color(0xFF01232E),
    surfaceContainerHigh: Color(0xFF0D2E39),
    surfaceContainerHighest: Color(0xFF1A3944),
    onSurfaceVariant: Color(0xFFBFC9C2),

    outline: Color(0xFF8A938C),
    outlineVariant: Color(0xFF404943),
    inverseSurface: Color(0xFFC8E7F6),
    onInverseSurface: Color(0xFF15343F),
    inversePrimary: Color(0xFF2C694E),
    surfaceTint: Color(0xFF95D4B2),
    scrim: Color(0xFF000000),
    shadow: Color(0xFF000000),
  );
}

/// Couleurs des trois catégories de dons.
///
/// Ces couleurs sont **identiques dans les deux thèmes**, et c'est délibéré :
/// elles fonctionnent comme un code couleur de marque (au même titre qu'un
/// logo), pas comme des surfaces tonales. Un marqueur « alimentation » doit
/// être reconnaissable au même vert en clair comme en sombre.
///
/// Elles sont volontairement sorties de `ColorScheme` : les rôles
/// `primaryContainer` / `secondaryContainer` / `tertiaryContainer` suivent la
/// dérivation Material 3 normale, afin que les composants Material standard
/// (`FilledButton.tonal`, indicateur de `NavigationBar`…) se comportent
/// correctement dans chaque thème.
///
/// Valeurs relevées sur les maquettes `design/*/screen.png` :
/// alimentation = pastille verte foncée à icône claire, vêtements = pastille
/// orange claire à icône foncée, objets = pastille olive à icône jaune.
@immutable
class CategoryColors extends ThemeExtension<CategoryColors> {
  const CategoryColors({
    required this.alimentationFond,
    required this.alimentationContenu,
    required this.vetementsFond,
    required this.vetementsContenu,
    required this.objetsFond,
    required this.objetsContenu,
  });

  final Color alimentationFond;
  final Color alimentationContenu;
  final Color vetementsFond;
  final Color vetementsContenu;
  final Color objetsFond;
  final Color objetsContenu;

  static const CategoryColors standard = CategoryColors(
    alimentationFond: Color(0xFF2D6A4F),
    alimentationContenu: Color(0xFFA8E7C5),
    vetementsFond: Color(0xFFFFAB69),
    vetementsContenu: Color(0xFF783D01),
    objetsFond: Color(0xFF775B06),
    objetsContenu: Color(0xFFFCD579),
  );

  @override
  CategoryColors copyWith({
    Color? alimentationFond,
    Color? alimentationContenu,
    Color? vetementsFond,
    Color? vetementsContenu,
    Color? objetsFond,
    Color? objetsContenu,
  }) {
    return CategoryColors(
      alimentationFond: alimentationFond ?? this.alimentationFond,
      alimentationContenu: alimentationContenu ?? this.alimentationContenu,
      vetementsFond: vetementsFond ?? this.vetementsFond,
      vetementsContenu: vetementsContenu ?? this.vetementsContenu,
      objetsFond: objetsFond ?? this.objetsFond,
      objetsContenu: objetsContenu ?? this.objetsContenu,
    );
  }

  @override
  CategoryColors lerp(ThemeExtension<CategoryColors>? other, double t) {
    if (other is! CategoryColors) return this;
    return CategoryColors(
      alimentationFond:
          Color.lerp(alimentationFond, other.alimentationFond, t)!,
      alimentationContenu:
          Color.lerp(alimentationContenu, other.alimentationContenu, t)!,
      vetementsFond: Color.lerp(vetementsFond, other.vetementsFond, t)!,
      vetementsContenu:
          Color.lerp(vetementsContenu, other.vetementsContenu, t)!,
      objetsFond: Color.lerp(objetsFond, other.objetsFond, t)!,
      objetsContenu: Color.lerp(objetsContenu, other.objetsContenu, t)!,
    );
  }
}
