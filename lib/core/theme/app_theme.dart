import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_typography.dart';

/// Thèmes clair et sombre de Partage+.
///
/// **Phase 0** : socle minimal (couleurs, typographie, formes) permettant de
/// vérifier que les deux thèmes s'appliquent correctement.
///
/// **Phase 1** : les thèmes de composants (`cardTheme`, `inputDecorationTheme`
/// façon Soft-Well, `filledButtonTheme`, `chipTheme`, `navigationBarTheme`,
/// `appBarTheme`) viendront enrichir cette base, en même temps que les
/// composants partagés du design system.
abstract final class AppTheme {
  static ThemeData get clair => _construire(AppColors.light);

  static ThemeData get sombre => _construire(AppColors.dark);

  static ThemeData _construire(ColorScheme couleurs) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: couleurs,
      fontFamily: AppTypography.famille,
      textTheme: AppTypography.themeTexte(couleurs.onSurface),
      scaffoldBackgroundColor: couleurs.surface,

      // Les couleurs de catégorie sont identiques dans les deux thèmes :
      // elles servent de code couleur de marque, pas de surface tonale.
      // Voir design/partage/DESIGN_DARK.md § Couleurs de catégorie.
      extensions: const [CategoryColors.standard],

      // Le design system proscrit les ombres Material dures : la profondeur
      // passe par AppElevation (clair) ou par l'élévation tonale (sombre).
      cardTheme: CardThemeData(
        elevation: 0,
        color: couleurs.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardRadius,
          side: BorderSide(
            color: couleurs.outlineVariant.withValues(alpha: 0.2),
          ),
        ),
      ),

      splashFactory: InkSparkle.splashFactory,
    );
  }
}
