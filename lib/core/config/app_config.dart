/// Environnements de déploiement.
enum Environnement { dev, prod }

/// Configuration injectée à la compilation.
///
/// Les valeurs proviennent de `--dart-define`, jamais d'un fichier versionné :
/// une URL d'API ou une clé committée est une fuite en puissance.
///
/// Lancement :
/// ```
/// flutter run --flavor dev  --dart-define-from-file=env/dev.json
/// flutter run --flavor prod --dart-define-from-file=env/prod.json
/// ```
abstract final class AppConfig {
  static const String _environnementBrut = String.fromEnvironment(
    'ENVIRONNEMENT',
    defaultValue: 'dev',
  );

  static Environnement get environnement {
    return switch (_environnementBrut) {
      'prod' => Environnement.prod,
      _ => Environnement.dev,
    };
  }

  static bool get estDev => environnement == Environnement.dev;

  /// URL racine de l'API Django REST Framework.
  ///
  /// 10.0.2.2 est l'alias de l'hôte vu depuis l'émulateur Android
  /// (`localhost` y désigne l'émulateur lui-même, pas la machine de dev).
  static const String urlApi = String.fromEnvironment(
    'URL_API',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  /// Nom affiché de l'application.
  static String get nomApplication =>
      estDev ? 'Partage+ (dev)' : 'Partage+';

  /// Les écrans de diagnostic (galerie du design system, inspecteur réseau)
  /// ne doivent jamais être atteignables en production.
  static bool get outilsDiagnosticActifs => estDev;
}
