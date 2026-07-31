import 'package:flutter/material.dart';

import '../../../core/constants/statut_don.dart';
import '../../../core/theme/app_elevation.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../effets/echelle_au_tap.dart';
import '../indicateurs/status_badge.dart';
import '../medias/photo_don.dart';

/// Ligne de don en une colonne — vignette à gauche, informations à droite.
///
/// Employée sur l'écran Compte (Mes dons / Mes réservations / Historique) et
/// dans la carte flottante de l'écran Explorer.
///
/// Reproduit les trois états de `design/mon_profil/screen.png` :
/// disponible (normal), réservé (liseré orange à gauche), archivé (estompé,
/// vignette en niveaux de gris, action « Réactiver »).
class DonListTile extends StatelessWidget {
  const DonListTile({
    required this.titre,
    required this.sousTitre,
    this.statut,
    this.photoUrl,
    this.iconeMeta,
    this.texteMeta,
    this.action,
    this.onTap,
    this.tailleVignette = 80,
    super.key,
  });

  final String titre;

  /// Ligne sous le titre : « À récupérer avant 19h », « Réservé par Marie L. ».
  final String sousTitre;

  final StatutDon? statut;
  final String? photoUrl;

  /// Ligne de métadonnée en bas — icône + texte (« 350 m · Lyon 03 »).
  final IconData? iconeMeta;
  final String? texteMeta;

  /// Action alignée en bas à droite, par exemple « Réactiver › ».
  final Widget? action;

  final VoidCallback? onTap;
  final double tailleVignette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = theme.colorScheme;
    final inactif = statut?.estInactif ?? false;

    final contenu = Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: couleurs.surfaceContainerLowest,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(
          color: couleurs.outlineVariant.withValues(alpha: 0.2),
        ),
        boxShadow: AppElevation.ombresCartes(theme.brightness),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppRadius.vignetteRadius,
            child: SizedBox(
              width: tailleVignette,
              height: tailleVignette,
              child: PhotoDon(
                url: photoUrl,
                largeurAffichee: tailleVignette,
                enNiveauxDeGris: inactif,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        titre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSm.copyWith(
                          color: couleurs.onSurface,
                        ),
                      ),
                    ),
                    if (statut != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      StatusBadge(statut: statut!),
                    ],
                  ],
                ),
                Text(
                  sousTitre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(
                    color: couleurs.onSurfaceVariant,
                  ),
                ),
                if (texteMeta != null) ...[
                  const SizedBox(height: AppSpacing.base),
                  Row(
                    children: [
                      if (iconeMeta != null) ...[
                        Icon(
                          iconeMeta,
                          size: 14,
                          color: couleurs.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.base),
                      ],
                      Flexible(
                        child: Text(
                          texteMeta!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySm.copyWith(
                            color: couleurs.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (action != null)
                  Align(alignment: Alignment.centerRight, child: action),
              ],
            ),
          ),
        ],
      ),
    );

    // Liseré latéral pour un don réservé : repère visuel immédiat dans une
    // liste, sans avoir à lire le badge.
    final decore = statut == StatutDon.reserve
        ? Container(
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardRadius,
              border: Border(
                left: BorderSide(color: couleurs.secondary, width: 4),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: contenu,
          )
        : contenu;

    return EchelleAuTap(
      onTap: onTap,
      child: Opacity(opacity: inactif ? 0.7 : 1, child: decore),
    );
  }
}
