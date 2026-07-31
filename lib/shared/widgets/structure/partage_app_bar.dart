import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_elevation.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Barre supérieure translucide du design system.
///
/// `DESIGN.md` § Elevation impose un flou d'arrière-plan de 12 px à 90 %
/// d'opacité, afin que le contenu qui défile reste perceptible dessous.
/// `AppBarTheme` seul ne sait pas produire cet effet : il faut un
/// [BackdropFilter], d'où ce composant plutôt qu'une simple configuration
/// de thème.
///
/// Trois usages, repris des maquettes :
/// - `PartageAppBar.marque()` — menu + « Partage+ » + filtres (Explorer) ;
/// - `PartageAppBar.retour()` — flèche + titre centré + action (Détails) ;
/// - `PartageAppBar.titre()` — titre seul aligné à gauche (Compte).
class PartageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PartageAppBar._({
    this.titre,
    this.afficheMarque = false,
    this.debut,
    this.actions = const [],
    this.titreCentre = true,
  });

  /// En-tête de marque : bouton menu à gauche, « Partage+ » en display, et
  /// actions à droite.
  factory PartageAppBar.marque({
    VoidCallback? onMenu,
    List<Widget> actions = const [],
  }) {
    return PartageAppBar._(
      titre: 'Partage+',
      afficheMarque: true,
      titreCentre: false,
      debut: onMenu == null
          ? null
          : _BoutonIcone(icone: Icons.menu, onTap: onMenu, infobulle: 'Menu'),
      actions: actions,
    );
  }

  /// En-tête de navigation : flèche de retour, titre centré, action optionnelle.
  factory PartageAppBar.retour({
    required String titre,
    VoidCallback? onRetour,
    List<Widget> actions = const [],
  }) {
    return PartageAppBar._(
      titre: titre,
      debut: _BoutonRetour(onRetour: onRetour),
      actions: actions,
    );
  }

  /// En-tête simple : titre en display aligné à gauche.
  factory PartageAppBar.titre({
    required String titre,
    List<Widget> actions = const [],
  }) {
    return PartageAppBar._(
      titre: titre,
      afficheMarque: true,
      titreCentre: false,
      actions: actions,
    );
  }

  final String? titre;

  /// Rend le titre en `display-lg` plutôt qu'en `headline-md`.
  final bool afficheMarque;

  final Widget? debut;
  final List<Widget> actions;
  final bool titreCentre;

  static const double _hauteur = 72;

  @override
  Size get preferredSize => const Size.fromHeight(_hauteur);

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    final style =
        (afficheMarque ? AppTypography.displayLg : AppTypography.headlineMd)
            .copyWith(color: couleurs.primary);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppElevation.flouBarres,
          sigmaY: AppElevation.flouBarres,
        ),
        child: Container(
          height: _hauteur + MediaQuery.paddingOf(context).top,
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top,
            left: AppSpacing.safeMargin,
            right: AppSpacing.safeMargin,
          ),
          decoration: BoxDecoration(
            color: couleurs.surface.withValues(
              alpha: AppElevation.opaciteBarres,
            ),
            border: Border(
              bottom: BorderSide(
                color: couleurs.outlineVariant.withValues(alpha: 0.2),
              ),
            ),
          ),
          child: Row(
            children: [
              if (debut != null) ...[
                debut!,
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: titre == null
                    ? const SizedBox.shrink()
                    : Text(
                        titre!,
                        textAlign:
                            titreCentre ? TextAlign.center : TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
              ),
              // Compense la largeur du bouton de gauche pour que le titre
              // centré le soit réellement.
              if (titreCentre && debut != null && actions.isEmpty)
                const SizedBox(width: 48),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

/// Bouton d'action de la barre, dimensionné pour l'accessibilité (48 dp).
class BoutonBarre extends StatelessWidget {
  const BoutonBarre({
    required this.icone,
    required this.onTap,
    required this.infobulle,
    this.fondRond = false,
    super.key,
  });

  final IconData icone;
  final VoidCallback onTap;
  final String infobulle;

  /// Pastille de fond, comme le bouton Réglages de l'écran Compte.
  final bool fondRond;

  @override
  Widget build(BuildContext context) {
    return _BoutonIcone(
      icone: icone,
      onTap: onTap,
      infobulle: infobulle,
      fondRond: fondRond,
    );
  }
}

class _BoutonIcone extends StatelessWidget {
  const _BoutonIcone({
    required this.icone,
    required this.onTap,
    required this.infobulle,
    this.fondRond = false,
  });

  final IconData icone;
  final VoidCallback onTap;
  final String infobulle;
  final bool fondRond;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return IconButton(
      onPressed: onTap,
      tooltip: infobulle,
      icon: Icon(icone, color: couleurs.primary),
      style: fondRond
          ? IconButton.styleFrom(backgroundColor: couleurs.surfaceContainerLow)
          : null,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    );
  }
}

class _BoutonRetour extends StatelessWidget {
  const _BoutonRetour({this.onRetour});

  final VoidCallback? onRetour;

  @override
  Widget build(BuildContext context) {
    return _BoutonIcone(
      icone: Icons.arrow_back,
      infobulle: 'Retour',
      onTap: onRetour ?? () => Navigator.of(context).maybePop(),
    );
  }
}
