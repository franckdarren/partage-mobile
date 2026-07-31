import 'package:flutter/material.dart';

import '../../../core/constants/categorie_don.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Pastille de catégorie, en forme de pilule.
///
/// Les couleurs proviennent de l'extension [CategoryColors] et sont
/// **identiques dans les deux thèmes** : elles servent de repère de marque
/// (cf. `design/partage/DESIGN_DARK.md`).
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    required this.categorie,
    this.avecIcone = false,
    this.compact = false,
    super.key,
  });

  final CategorieDon categorie;

  /// Ajoute l'icône de catégorie avant le libellé.
  final bool avecIcone;

  /// Version resserrée, pour les superpositions sur photo.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final couleursCategories = Theme.of(context).extension<CategoryColors>()!;
    final fond = categorie.fond(couleursCategories);
    final contenu = categorie.contenu(couleursCategories);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.xs : AppSpacing.sm,
        vertical: AppSpacing.base,
      ),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: AppRadius.fullRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (avecIcone) ...[
            Icon(categorie.icone, size: 14, color: contenu),
            const SizedBox(width: AppSpacing.base),
          ],
          Text(
            categorie.libelleCourt,
            style: AppTypography.labelCaps.copyWith(color: contenu),
          ),
        ],
      ),
    );
  }
}
