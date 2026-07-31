import 'package:flutter/material.dart';

import '../../../shared/widgets/structure/empty_state.dart';
import '../../../shared/widgets/structure/partage_app_bar.dart';

/// Onglet « Alertes » — centre de notifications in-app.
///
/// Cet onglet ne figurait pas dans le cahier des charges initial : il a été
/// ajouté au périmètre v1 parce que les quatre maquettes montrent une barre de
/// navigation à quatre onglets (cf. ROADMAP.md §4).
///
/// TODO(Phase 9) : liste des notifications, non lues surlignées, navigation
/// profonde vers le don ou la réservation concernée.
class EcranAlertes extends StatelessWidget {
  const EcranAlertes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PartageAppBar.titre(titre: 'Alertes'),
      body: const EmptyState(
        icone: Icons.notifications_none,
        message: 'Le centre d\'alertes arrive en Phase 9',
        detail: 'Nouveaux dons proches, réservations, rappels de récupération.',
      ),
    );
  }
}
