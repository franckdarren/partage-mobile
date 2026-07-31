import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/compte/presentation/ecran_compte.dart';
import '../../features/debug/presentation/galerie_design_system.dart';
import '../../features/dons/presentation/ecran_explorer.dart';
import '../../features/notifications/presentation/ecran_alertes.dart';
import '../../features/publication/presentation/ecran_publier.dart';
import '../../shared/widgets/structure/coquille_principale.dart';
import '../../shared/widgets/structure/partage_bottom_nav.dart';
import '../config/app_config.dart';

/// Chemins de navigation de l'application.
///
/// Centralisés pour éviter les chaînes littérales dispersées, et parce que
/// les liens profonds (Phase 6) et les notifications (Phase 9) devront s'y
/// référer.
abstract final class Chemins {
  static const String explorer = '/explorer';
  static const String donner = '/donner';
  static const String alertes = '/alertes';
  static const String compte = '/compte';

  /// Galerie du design system — accessible uniquement en flavor `dev`.
  static const String galerie = '/debug/design-system';
}

/// Instance unique du routeur.
///
/// Passer par un provider plutôt que par une variable globale : le routeur
/// devra observer l'état d'authentification en Phase 3 pour rediriger les
/// utilisateurs non connectés.
final routeurProvider = Provider<GoRouter>((ref) => AppRouter.creer());

/// Routeur de l'application.
///
/// `StatefulShellRoute.indexedStack` conserve l'état de chaque onglet : passer
/// d'Explorer à Compte puis revenir ne recharge pas la liste et ne perd pas la
/// position de défilement. C'est un point sensible ici, où une reconstruction
/// signifierait un nouvel appel réseau sur une connexion déjà instable.
///
/// TODO(Phase 3) : ajouter la redirection d'authentification — un utilisateur
/// non connecté est renvoyé vers `/onboarding`.
abstract final class AppRouter {
  static GoRouter creer() {
    return GoRouter(
      initialLocation: Chemins.explorer,
      debugLogDiagnostics: AppConfig.estDev,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, coquille) =>
              CoquillePrincipale(coquille: coquille),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Chemins.explorer,
                  builder: (context, state) => const EcranExplorer(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Chemins.donner,
                  builder: (context, state) => const EcranPublier(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Chemins.alertes,
                  builder: (context, state) => const EcranAlertes(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Chemins.compte,
                  builder: (context, state) => const EcranCompte(),
                ),
              ],
            ),
          ],
        ),
        // Hors de la coquille : la galerie s'ouvre en plein écran, sans barre
        // de navigation. Absente des builds de production.
        if (AppConfig.outilsDiagnosticActifs)
          GoRoute(
            path: Chemins.galerie,
            builder: (context, state) => const GalerieDesignSystem(),
          ),
      ],
    );
  }

  /// Chemin associé à un onglet, utilisé par les liens profonds.
  static String cheminOnglet(OngletPrincipal onglet) => switch (onglet) {
    OngletPrincipal.explorer => Chemins.explorer,
    OngletPrincipal.donner => Chemins.donner,
    OngletPrincipal.alertes => Chemins.alertes,
    OngletPrincipal.compte => Chemins.compte,
  };
}
