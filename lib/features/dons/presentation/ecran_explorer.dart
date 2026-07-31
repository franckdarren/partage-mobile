import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/structure/empty_state.dart';
import '../../../shared/widgets/structure/partage_app_bar.dart';

/// Onglet « Explorer ».
///
/// TODO(Phase 4) : liste paginée des dons + recherche + filtres.
/// TODO(Phase 5) : vue carte OpenStreetMap et bascule Carte/Liste.
class EcranExplorer extends StatelessWidget {
  const EcranExplorer({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PartageAppBar.marque(
        onMenu: () {},
        actions: [
          BoutonBarre(
            icone: Icons.filter_list,
            onTap: () {},
            infobulle: 'Filtrer',
          ),
          if (AppConfig.outilsDiagnosticActifs)
            BoutonBarre(
              icone: Icons.palette_outlined,
              onTap: () => context.push(Chemins.galerie),
              infobulle: 'Design system',
            ),
        ],
      ),
      body: const EmptyState(
        icone: Icons.explore_outlined,
        message: 'La découverte des dons arrive en Phase 4',
        detail: 'Liste paginée, recherche, filtres, puis carte OpenStreetMap.',
      ),
    );
  }
}
