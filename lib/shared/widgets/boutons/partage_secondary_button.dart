import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../effets/echelle_au_tap.dart';

/// Bouton d'action secondaire — contour 2 px, forme pilule, libellé en
/// capitales.
///
/// Employé pour les actions de consultation (« VOIR PROFIL » sur l'écran
/// Détails), par opposition au bouton principal réservé à l'action engageante.
class PartageSecondaryButton extends StatelessWidget {
  const PartageSecondaryButton({
    required this.libelle,
    this.onPressed,
    this.icone,
    super.key,
  });

  final String libelle;
  final VoidCallback? onPressed;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final actif = onPressed != null;
    final teinte = actif
        ? couleurs.primary
        : couleurs.onSurface.withValues(alpha: 0.38);

    return EchelleAuTap(
      onTap: onPressed,
      echelle: 0.95,
      child: Semantics(
        button: true,
        enabled: actif,
        label: libelle,
        child: Container(
          // 48 dp : cible tactile minimale imposée par l'accessibilité.
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.fullRadius,
            border: Border.all(
              color: teinte.withValues(alpha: 0.2),
              width: 2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icone != null) ...[
                Icon(icone, size: 18, color: teinte),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                libelle.toUpperCase(),
                style: AppTypography.labelCaps.copyWith(color: teinte),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
