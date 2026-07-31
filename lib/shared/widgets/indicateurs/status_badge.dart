import 'package:flutter/material.dart';

import '../../../core/constants/statut_don.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Badge de statut d'un don.
///
/// Codes couleur relevés sur `design/mon_profil/screen.png` :
/// disponible en vert, réservé en orange, archivé et expiré en neutre,
/// récupéré en vert avec une coche.
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.statut, super.key});

  final StatutDon statut;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    final (fond, contenu) = switch (statut) {
      StatutDon.disponible => (
        couleurs.primaryContainer.withValues(alpha: 0.2),
        couleurs.primary,
      ),
      StatutDon.reserve => (
        couleurs.secondaryContainer.withValues(alpha: 0.2),
        couleurs.secondary,
      ),
      StatutDon.recupere => (
        couleurs.primaryContainer.withValues(alpha: 0.2),
        couleurs.primary,
      ),
      StatutDon.expire => (
        couleurs.errorContainer.withValues(alpha: 0.3),
        couleurs.error,
      ),
      StatutDon.archive => (
        couleurs.surfaceContainerHighest,
        couleurs.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: AppRadius.fullRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (statut.icone != null) ...[
            Icon(statut.icone, size: 12, color: contenu),
            const SizedBox(width: 2),
          ],
          Text(
            statut.libelle,
            style: AppTypography.labelCaps.copyWith(
              color: contenu,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
