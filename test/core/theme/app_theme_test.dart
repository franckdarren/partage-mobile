import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partage/core/theme/app_colors.dart';
import 'package:partage/core/theme/app_theme.dart';
import 'package:partage/core/theme/app_typography.dart';

void main() {
  group('Palettes', () {
    test('la palette claire reprend les tokens de DESIGN.md', () {
      expect(AppColors.light.brightness, Brightness.light);
      expect(AppColors.light.primary, const Color(0xFF0F5238));
      expect(AppColors.light.surface, const Color(0xFFF3FAFF));
      expect(AppColors.light.onSurface, const Color(0xFF001F29));
      expect(AppColors.light.outlineVariant, const Color(0xFFBFC9C1));
    });

    test('la palette sombre reprend les tokens de DESIGN_DARK.md', () {
      expect(AppColors.dark.brightness, Brightness.dark);
      expect(AppColors.dark.primary, const Color(0xFF95D4B2));
      expect(AppColors.dark.surface, const Color(0xFF00161E));
      expect(AppColors.dark.onSurface, const Color(0xFFC8E7F6));
      expect(AppColors.dark.outlineVariant, const Color(0xFF404943));
    });

    test('surfaceTint vaut primary en sombre, mais pas en clair', () {
      // Écart délibéré de la palette claire : `primary` y a été forcé à une
      // valeur plus foncée que le tone 40 pour gagner du contraste sur blanc.
      // Voir design/partage/DESIGN_DARK.md § Écart identifié.
      expect(AppColors.dark.surfaceTint, AppColors.dark.primary);
      expect(
        AppColors.light.surfaceTint,
        isNot(AppColors.light.primary),
        reason: 'surface-tint #2c694e est le tone 40 ; primary a été surchargé',
      );
    });
  });

  group('Thèmes', () {
    test('les deux thèmes embarquent Plus Jakarta Sans', () {
      expect(AppTheme.clair.textTheme.bodyLarge?.fontFamily,
          AppTypography.famille);
      expect(AppTheme.sombre.textTheme.bodyLarge?.fontFamily,
          AppTypography.famille);
    });

    test('aucun texte de contenu ne descend sous 14 px', () {
      final tailles = [
        AppTypography.bodySm.fontSize,
        AppTypography.bodyLg.fontSize,
        AppTypography.titleSm.fontSize,
        AppTypography.headlineMd.fontSize,
        AppTypography.displayLg.fontSize,
      ];
      for (final taille in tailles) {
        expect(taille, greaterThanOrEqualTo(14));
      }
    });

    test('les couleurs de catégorie sont identiques dans les deux thèmes', () {
      final clair = AppTheme.clair.extension<CategoryColors>()!;
      final sombre = AppTheme.sombre.extension<CategoryColors>()!;

      // Choix délibéré : repères de marque, pas surfaces tonales.
      expect(sombre.alimentationFond, clair.alimentationFond);
      expect(sombre.alimentationContenu, clair.alimentationContenu);
      expect(sombre.vetementsFond, clair.vetementsFond);
      expect(sombre.vetementsContenu, clair.vetementsContenu);
      expect(sombre.objetsFond, clair.objetsFond);
      expect(sombre.objetsContenu, clair.objetsContenu);
    });

    test('le fond des champs Soft-Well s\'adapte au thème', () {
      // Le gris clair de DESIGN.md serait aveuglant sur fond sombre.
      expect(AppTheme.fondChamp(AppColors.light), const Color(0xFFF4F4F2));
      expect(
        AppTheme.fondChamp(AppColors.dark),
        AppColors.dark.surfaceContainerHigh,
      );
    });

    test('les cartes n\'ont aucune élévation Material', () {
      // La profondeur passe par AppElevation (clair) ou par les paliers de
      // surface (sombre) : les ombres Material par défaut sont trop dures.
      expect(AppTheme.clair.cardTheme.elevation, 0);
      expect(AppTheme.sombre.cardTheme.elevation, 0);
    });
  });
}
