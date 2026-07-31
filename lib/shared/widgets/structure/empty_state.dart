import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../boutons/partage_primary_button.dart';

/// État vide — icône, message, et action de sortie.
///
/// Repris de l'onglet « Mes réservations » de `design/mon_profil/screen.png` :
/// icône de 64 px estompée, message en `body-lg`, bouton d'action.
///
/// Un état vide propose **toujours une porte de sortie** : afficher « Aucune
/// réservation » sans dire quoi faire ensuite laisse l'utilisateur bloqué.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icone,
    required this.message,
    this.detail,
    this.libelleAction,
    this.onAction,
    super.key,
  });

  final IconData icone;
  final String message;

  /// Précision facultative sous le message principal.
  final String? detail;

  final String? libelleAction;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.safeMargin,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icone,
              size: 64,
              color: couleurs.outlineVariant.withValues(alpha: 0.6),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyLg.copyWith(
                color: couleurs.onSurfaceVariant,
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                detail!,
                textAlign: TextAlign.center,
                style: AppTypography.bodySm.copyWith(color: couleurs.outline),
              ),
            ],
            if (libelleAction != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              PartagePrimaryButton(
                libelle: libelleAction!,
                onPressed: onAction,
                pleineLargeur: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
