import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Une option du [SegmentedToggle].
class OptionSegment<T> {
  const OptionSegment({
    required this.valeur,
    required this.libelle,
    this.icone,
  });

  final T valeur;
  final String libelle;
  final IconData? icone;
}

/// Bascule à deux positions, avec pouce animé.
///
/// Utilisée sur l'écran Explorer pour alterner entre la vue Carte et la vue
/// Liste. La transition dure 300 ms, comme sur la maquette.
///
/// Générique afin de ne pas coder en dur le couple carte/liste : l'écran de
/// filtres l'emploie aussi pour le mode de tri.
class SegmentedToggle<T> extends StatelessWidget {
  const SegmentedToggle({
    required this.options,
    required this.valeur,
    required this.onChange,
    super.key,
  }) : assert(options.length >= 2, 'Au moins deux options sont nécessaires.');

  final List<OptionSegment<T>> options;
  final T valeur;
  final ValueChanged<T> onChange;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final indexActif = options.indexWhere((o) => o.valeur == valeur);

    return LayoutBuilder(
      builder: (context, contraintes) {
        // Le Stack vit à l'intérieur du rembourrage de 4 px : sa largeur
        // utile vaut donc la largeur totale moins 8.
        const rembourrage = 4.0;
        final largeurUtile = contraintes.maxWidth - rembourrage * 2;
        final largeurSegment = largeurUtile / options.length;

        return Container(
          height: 44,
          decoration: BoxDecoration(
            color: couleurs.surfaceContainerHigh,
            borderRadius: AppRadius.fullRadius,
          ),
          padding: const EdgeInsets.all(rembourrage),
          child: Stack(
            children: [
              // Pouce glissant sous les libellés.
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                left: (indexActif < 0 ? 0 : indexActif) * largeurSegment,
                width: largeurSegment,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: couleurs.primary,
                    borderRadius: AppRadius.fullRadius,
                  ),
                ),
              ),
              Row(
                children: [
                  for (final option in options)
                    Expanded(
                      child: _Segment(
                        option: option,
                        actif: option.valeur == valeur,
                        onTap: () => onChange(option.valeur),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.option,
    required this.actif,
    required this.onTap,
  });

  final OptionSegment<T> option;
  final bool actif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final teinte = actif ? couleurs.onPrimary : couleurs.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: actif,
      label: option.libelle,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: AppTypography.labelCaps.copyWith(color: teinte),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (option.icone != null) ...[
                Icon(option.icone, size: 16, color: teinte),
                const SizedBox(width: AppSpacing.base),
              ],
              Text(option.libelle),
            ],
          ),
        ),
      ),
    );
  }
}
