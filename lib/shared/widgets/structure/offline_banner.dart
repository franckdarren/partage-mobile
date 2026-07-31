import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatage.dart';

/// Bandeau signalant que les données affichées viennent du cache.
///
/// L'application est conçue pour des connexions instables : rester muet
/// laisserait croire que la liste est à jour. Le bandeau indique la date des
/// données et propose de réessayer.
///
/// Il n'occulte pas le contenu — l'utilisateur doit pouvoir continuer à
/// consulter les dons déjà chargés.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    this.dateDonnees,
    this.onReessayer,
    super.key,
  });

  /// Horodatage de la dernière synchronisation réussie.
  final DateTime? dateDonnees;

  final VoidCallback? onReessayer;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return Material(
      color: couleurs.secondaryContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.safeMargin,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off,
                size: 18,
                color: couleurs.onSecondaryContainer,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  _message,
                  style: AppTypography.bodySm.copyWith(
                    color: couleurs.onSecondaryContainer,
                  ),
                ),
              ),
              if (onReessayer != null)
                TextButton(
                  onPressed: onReessayer,
                  style: TextButton.styleFrom(
                    foregroundColor: couleurs.onSecondaryContainer,
                  ),
                  child: const Text('Réessayer'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String get _message {
    if (dateDonnees == null) return 'Mode hors ligne';
    return 'Mode hors ligne — données du '
        '${Formatage.dateCourte(dateDonnees!)} '
        'à ${Formatage.heure(dateDonnees!)}';
  }
}
