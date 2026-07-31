import 'package:flutter/material.dart';

import '../../../shared/widgets/structure/empty_state.dart';
import '../../../shared/widgets/structure/partage_app_bar.dart';

/// Onglet « Compte ».
///
/// TODO(Phase 8) : profil, onglets Mes dons / Mes réservations / Historique,
/// réglages (dont le choix de thème).
///
/// La grille de statistiques d'impact (« repas sauvés », « CO2 évité ») est
/// reportée en v1.1 : prévoir une bande d'environ 88 px sous le nom pour
/// l'insérer sans décaler le reste de l'écran (cf. ROADMAP.md §4).
class EcranCompte extends StatelessWidget {
  const EcranCompte({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PartageAppBar.titre(
        titre: 'Compte',
        actions: [
          BoutonBarre(
            icone: Icons.settings,
            onTap: () {},
            infobulle: 'Réglages',
            fondRond: true,
          ),
        ],
      ),
      body: const EmptyState(
        icone: Icons.person_outline,
        message: 'Le compte arrive en Phase 8',
        detail: 'Profil, dons publiés, réservations, historique et réglages.',
      ),
    );
  }
}
