import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';

/// Ossature animée affichée pendant le chargement d'une [DonCard].
///
/// Un squelette plutôt qu'un simple indicateur tournant : sur une connexion
/// lente — le cas nominal pour cette application — il montre la structure à
/// venir et rend l'attente moins brutale, sans provoquer de saut de mise en
/// page à l'arrivée des données.
class DonCardSkeleton extends StatelessWidget {
  const DonCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return Shimmer.fromColors(
      baseColor: couleurs.surfaceContainer,
      highlightColor: couleurs.surfaceContainerLow,
      child: Container(
        decoration: BoxDecoration(
          color: couleurs.surfaceContainerLowest,
          borderRadius: AppRadius.cardRadius,
        ),
        clipBehavior: Clip.antiAlias,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ColoredBox(color: Colors.white),
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Barre(largeur: double.infinity, hauteur: 18),
                  SizedBox(height: AppSpacing.xs),
                  _Barre(largeur: 120, hauteur: 14),
                  SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      _Barre(largeur: 56, hauteur: 12),
                      SizedBox(width: AppSpacing.sm),
                      _Barre(largeur: 80, hauteur: 12),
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

class _Barre extends StatelessWidget {
  const _Barre({required this.largeur, required this.hauteur});

  final double largeur;
  final double hauteur;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largeur,
      height: hauteur,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.smRadius,
      ),
    );
  }
}
