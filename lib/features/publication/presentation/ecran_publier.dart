import 'package:flutter/material.dart';

import '../../../shared/widgets/structure/empty_state.dart';
import '../../../shared/widgets/structure/partage_app_bar.dart';

/// Onglet « Donner ».
///
/// TODO(Phase 7) : formulaire de publication, photo compressée, géocodage,
/// brouillon local et file d'attente d'envoi hors ligne.
class EcranPublier extends StatelessWidget {
  const EcranPublier({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PartageAppBar.titre(titre: 'Nouveau don'),
      body: const EmptyState(
        icone: Icons.add_a_photo_outlined,
        message: 'La publication d\'un don arrive en Phase 7',
        detail: 'Photo, catégorie, description, quantité, lieu de collecte.',
      ),
    );
  }
}
