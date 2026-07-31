import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_elevation.dart';

/// Un onglet de la barre de navigation.
enum OngletPrincipal {
  explorer(
    libelle: 'Explorer',
    iconeInactive: Icons.place_outlined,
    iconeActive: Icons.place,
  ),
  donner(
    libelle: 'Donner',
    iconeInactive: Icons.add_circle_outline,
    iconeActive: Icons.add_circle,
  ),
  alertes(
    libelle: 'Alertes',
    iconeInactive: Icons.notifications_outlined,
    iconeActive: Icons.notifications,
  ),
  compte(
    libelle: 'Compte',
    iconeInactive: Icons.person_outline,
    iconeActive: Icons.person,
  );

  const OngletPrincipal({
    required this.libelle,
    required this.iconeInactive,
    required this.iconeActive,
  });

  final String libelle;

  /// Icône linéaire, à l'état inactif.
  final IconData iconeInactive;

  /// Icône pleine, à l'état actif — le design system distingue les deux états
  /// par le remplissage, pas seulement par la couleur.
  final IconData iconeActive;
}

/// Barre de navigation basse, translucide, à quatre onglets.
///
/// Le flou d'arrière-plan reprend celui de la barre supérieure. Comme pour
/// [PartageAppBar], `NavigationBarTheme` ne suffit pas : l'effet exige un
/// [BackdropFilter].
class PartageBottomNav extends StatelessWidget {
  const PartageBottomNav({
    required this.ongletActif,
    required this.onChange,
    this.nombreAlertes = 0,
    super.key,
  });

  final int ongletActif;
  final ValueChanged<int> onChange;

  /// Nombre de notifications non lues, affiché en pastille sur « Alertes ».
  final int nombreAlertes;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppElevation.flouBarres,
          sigmaY: AppElevation.flouBarres,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: couleurs.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: ongletActif,
            onDestinationSelected: onChange,
            destinations: [
              for (final onglet in OngletPrincipal.values)
                NavigationDestination(
                  icon: _icone(onglet, actif: false),
                  selectedIcon: _icone(onglet, actif: true),
                  label: onglet.libelle,
                  tooltip: onglet.libelle,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _icone(OngletPrincipal onglet, {required bool actif}) {
    final icone = Icon(actif ? onglet.iconeActive : onglet.iconeInactive);

    if (onglet != OngletPrincipal.alertes || nombreAlertes <= 0) return icone;

    return Badge.count(count: nombreAlertes, child: icone);
  }
}
