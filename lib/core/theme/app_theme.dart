import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Thèmes clair et sombre de Partage+.
///
/// Toute la matière visuelle vient de `design/partage/DESIGN.md` (clair) et
/// `design/partage/DESIGN_DARK.md` (sombre). Les composants du design system
/// s'appuient sur ces thèmes : ils ne doivent redéfinir localement ni couleur,
/// ni rayon, ni espacement.
abstract final class AppTheme {
  static ThemeData get clair => _construire(AppColors.light);

  static ThemeData get sombre => _construire(AppColors.dark);

  /// Fond des champs de saisie « Soft-Well ».
  ///
  /// `DESIGN.md` § Input Fields impose un gris très clair sans bordure au
  /// repos. En thème sombre, un gris clair serait aveuglant : on passe par un
  /// palier de surface.
  static Color fondChamp(ColorScheme couleurs) {
    return couleurs.brightness == Brightness.light
        ? const Color(0xFFF4F4F2)
        : couleurs.surfaceContainerHigh;
  }

  static ThemeData _construire(ColorScheme couleurs) {
    final texte = AppTypography.themeTexte(couleurs.onSurface);
    final estClair = couleurs.brightness == Brightness.light;

    return ThemeData(
      useMaterial3: true,
      colorScheme: couleurs,
      fontFamily: AppTypography.famille,
      textTheme: texte,
      scaffoldBackgroundColor: couleurs.surface,

      // Les couleurs de catégorie ne varient pas selon le thème : ce sont des
      // repères de marque. Voir design/partage/DESIGN_DARK.md.
      extensions: const [CategoryColors.standard],

      splashFactory: InkSparkle.splashFactory,

      // --- Barre supérieure -------------------------------------------------
      // Le flou de fond (glassmorphism) est appliqué par PartageAppBar, qui
      // enveloppe la barre dans un BackdropFilter : ThemeData ne sait pas le
      // faire seul.
      appBarTheme: AppBarTheme(
        backgroundColor: couleurs.surface.withValues(alpha: 0.9),
        surfaceTintColor: Colors.transparent,
        foregroundColor: couleurs.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.headlineMd.copyWith(
          color: couleurs.primary,
        ),
      ),

      // --- Cartes -----------------------------------------------------------
      // Élévation 0 : la profondeur passe par AppElevation en thème clair, et
      // par les paliers de surface en thème sombre.
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: couleurs.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardRadius,
          side: BorderSide(
            color: couleurs.outlineVariant.withValues(alpha: 0.2),
          ),
        ),
      ),

      // --- Champs de saisie « Soft-Well » -----------------------------------
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fondChamp(couleurs),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: couleurs.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: couleurs.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: couleurs.error, width: 2),
        ),
        hintStyle: texte.bodyLarge?.copyWith(
          color: couleurs.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        labelStyle: texte.labelSmall?.copyWith(
          color: couleurs.onSurfaceVariant,
        ),
        errorStyle: texte.bodyMedium?.copyWith(color: couleurs.error),
        prefixIconColor: couleurs.primary,
      ),

      // --- Boutons ----------------------------------------------------------
      // Hauteur 56 : au-delà des 48 dp minimum d'accessibilité, parce que le
      // public cible inclut des personnes peu à l'aise avec le tactile.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: couleurs.primary,
          foregroundColor: couleurs.onPrimary,
          minimumSize: const Size.fromHeight(56),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          textStyle: AppTypography.titleSm,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: couleurs.primary,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          textStyle: AppTypography.labelCaps,
          side: BorderSide(
            color: couleurs.primary.withValues(alpha: 0.2),
            width: 2,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.fullRadius,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: couleurs.primary,
          textStyle: AppTypography.bodySm,
          minimumSize: const Size(48, 48),
        ),
      ),

      // --- Chips ------------------------------------------------------------
      chipTheme: ChipThemeData(
        backgroundColor: couleurs.surfaceContainerHigh,
        selectedColor: couleurs.primary,
        labelStyle: AppTypography.labelCaps.copyWith(
          color: couleurs.onSurfaceVariant,
        ),
        secondaryLabelStyle: AppTypography.labelCaps.copyWith(
          color: couleurs.onPrimary,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.base,
        ),
        side: BorderSide.none,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.fullRadius,
        ),
      ),

      // --- Navigation basse --------------------------------------------------
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: couleurs.surface.withValues(alpha: 0.9),
        surfaceTintColor: Colors.transparent,
        indicatorColor: couleurs.primaryContainer.withValues(alpha: 0.2),
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorShape: const RoundedRectangleBorder(
          borderRadius: AppRadius.buttonRadius,
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((etats) {
          final actif = etats.contains(WidgetState.selected);
          return AppTypography.bodySm.copyWith(
            color: actif ? couleurs.primary : couleurs.onSurfaceVariant,
            fontWeight: actif ? FontWeight.w700 : FontWeight.w400,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((etats) {
          final actif = etats.contains(WidgetState.selected);
          return IconThemeData(
            color: actif ? couleurs.primary : couleurs.onSurfaceVariant,
            size: 24,
          );
        }),
      ),

      // --- Divers -----------------------------------------------------------
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: couleurs.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.sheetRadius,
        ),
        showDragHandle: true,
        dragHandleColor: couleurs.outlineVariant,
      ),

      dividerTheme: DividerThemeData(
        color: couleurs.outlineVariant.withValues(alpha: 0.3),
        thickness: 1,
        space: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: couleurs.inverseSurface,
        contentTextStyle: AppTypography.bodyLg.copyWith(
          color: couleurs.onInverseSurface,
        ),
        actionTextColor: couleurs.inversePrimary,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.buttonRadius,
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: couleurs.primary,
        linearTrackColor: couleurs.surfaceContainerHigh,
      ),

      // Sur fond sombre, un ripple trop clair « flashe » : on l'atténue.
      splashColor: couleurs.primary.withValues(alpha: estClair ? 0.12 : 0.08),
    );
  }
}
