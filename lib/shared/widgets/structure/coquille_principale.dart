import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'partage_bottom_nav.dart';

/// Coquille persistante des quatre onglets principaux.
///
/// `extendBody: true` laisse le contenu passer sous la barre de navigation :
/// sans cela, le flou d'arrière-plan de [PartageBottomNav] n'aurait rien à
/// flouter et l'effet de verre disparaîtrait.
///
/// Conséquence à retenir pour les écrans : leurs listes doivent prévoir un
/// rembourrage bas suffisant pour que le dernier élément ne finisse pas
/// masqué par la barre.
class CoquillePrincipale extends StatelessWidget {
  const CoquillePrincipale({required this.coquille, super.key});

  final StatefulNavigationShell coquille;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: coquille,
      bottomNavigationBar: PartageBottomNav(
        ongletActif: coquille.currentIndex,
        onChange: _allerVers,
      ),
    );
  }

  void _allerVers(int index) {
    // `initialLocation: true` quand on retape l'onglet déjà actif : c'est le
    // geste attendu pour revenir à la racine d'une pile de navigation.
    coquille.goBranch(index, initialLocation: index == coquille.currentIndex);
  }
}
