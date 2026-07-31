import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_mode_provider.dart';

/// Écran d'amorce — livrable de vérification de la Phase 0.
///
/// Il ne fait pas partie du produit : il sert à constater que le socle est en
/// place (les deux palettes s'appliquent, la police Plus Jakarta Sans est
/// embarquée, les tokens d'espacement et de rayon sont câblés).
///
/// TODO(Phase 1) : remplacer par la galerie du design system, puis par
/// l'écran Explorer une fois la navigation en place.
class EcranAmorce extends ConsumerWidget {
  const EcranAmorce({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final couleurs = theme.colorScheme;
    final categories = theme.extension<CategoryColors>()!;
    final estSombre = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.safeMargin,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Partage+',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: couleurs.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Socle technique en place — Phase 0',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: couleurs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Les trois codes couleur de catégorie, identiques dans les
              // deux thèmes (cf. design/partage/DESIGN_DARK.md).
              Row(
                children: [
                  _Pastille(
                    libelle: 'ALIMENTATION',
                    fond: categories.alimentationFond,
                    contenu: categories.alimentationContenu,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _Pastille(
                    libelle: 'VÊTEMENTS',
                    fond: categories.vetementsFond,
                    contenu: categories.vetementsContenu,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              _Pastille(
                libelle: 'OBJETS',
                fond: categories.objetsFond,
                contenu: categories.objetsContenu,
              ),

              const SizedBox(height: AppSpacing.lg),
              Text(
                'Environnement : ${AppConfig.environnement.name}\n'
                'API : ${AppConfig.urlApi}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: couleurs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: () => ref
                    .read(themeModeProvider.notifier)
                    .basculer(theme.brightness),
                icon: Icon(estSombre ? Icons.light_mode : Icons.dark_mode),
                label: Text(estSombre ? 'Thème clair' : 'Thème sombre'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pastille extends StatelessWidget {
  const _Pastille({
    required this.libelle,
    required this.fond,
    required this.contenu,
  });

  final String libelle;
  final Color fond;
  final Color contenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.base,
      ),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: AppRadius.fullRadius,
      ),
      child: Text(
        libelle,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: contenu,
        ),
      ),
    );
  }
}
