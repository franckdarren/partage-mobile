import 'package:flutter/material.dart';

import '../../../core/constants/categorie_don.dart';
import '../../../core/theme/app_elevation.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatage.dart';
import '../effets/echelle_au_tap.dart';
import '../indicateurs/category_chip.dart';
import '../medias/photo_don.dart';

/// Carte de don pour la grille de découverte.
///
/// Image carrée surmontée de la pastille de catégorie, puis titre, mention
/// « Gratuit », distance et temps restant.
///
/// **Pensée pour une grille à 2 colonnes.** `DESIGN.md` § Layout impose le
/// « Tiling » (cartes demi-largeur) pour la découverte, et § Components une
/// image en rapport 1:1. En pleine largeur, une image carrée occuperait tout
/// l'écran : utiliser [DonListTile] pour les listes en une colonne.
class DonCard extends StatelessWidget {
  const DonCard({
    required this.titre,
    required this.categorie,
    required this.distanceMetres,
    required this.dateExpiration,
    this.photoUrl,
    this.onTap,
    this.largeurAffichee = 180,
    super.key,
  });

  final String titre;
  final CategorieDon categorie;
  final int distanceMetres;
  final DateTime dateExpiration;
  final String? photoUrl;
  final VoidCallback? onTap;

  /// Largeur de rendu attendue, utilisée pour calibrer le décodage de l'image.
  final double largeurAffichee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = theme.colorScheme;

    return EchelleAuTap(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: couleurs.surfaceContainerLowest,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(
            color: couleurs.outlineVariant.withValues(alpha: 0.2),
          ),
          boxShadow: AppElevation.ombresCartes(theme.brightness),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: PhotoDon(
                    url: photoUrl,
                    largeurAffichee: largeurAffichee,
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  left: AppSpacing.sm,
                  child: CategoryChip(categorie: categorie, compact: true),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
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
                      const SizedBox(width: AppSpacing.base),
                      Text(
                        'Gratuit',
                        style: AppTypography.bodySm.copyWith(
                          color: couleurs.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      _Metadonnee(
                        icone: Icons.near_me,
                        texte: Formatage.distance(distanceMetres),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: _Metadonnee(
                          icone: Icons.schedule,
                          texte: Formatage.tempsRestant(dateExpiration),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metadonnee extends StatelessWidget {
  const _Metadonnee({required this.icone, required this.texte});

  final IconData icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 16, color: couleurs.outline),
        const SizedBox(width: AppSpacing.base),
        Flexible(
          child: Text(
            texte,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySm.copyWith(color: couleurs.outline),
          ),
        ),
      ],
    );
  }
}
