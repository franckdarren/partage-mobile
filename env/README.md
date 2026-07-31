# Configuration d'environnement

Ces fichiers alimentent `--dart-define-from-file` et sont lus par
[`lib/core/config/app_config.dart`](../lib/core/config/app_config.dart).

```bash
flutter run   --flavor dev  --dart-define-from-file=env/dev.json
flutter run   --flavor prod --dart-define-from-file=env/prod.json
flutter build appbundle --flavor prod --release --dart-define-from-file=env/prod.json
```

## Ce qui a sa place ici

Uniquement de la **configuration non sensible** : URL d'API, drapeaux de
fonctionnalité, niveau de journalisation.

## Ce qui n'a pas sa place ici

Aucun secret. Ni clé d'API, ni mot de passe, ni jeton de service.

Deux raisons :
1. Ces fichiers sont versionnés.
2. Une valeur passée par `--dart-define` finit **en clair dans le binaire**.
   Un `strings` sur l'APK la révèle. Ce mécanisme protège de la fuite par le
   dépôt Git, pas de la rétro-ingénierie.

Les secrets côté serveur restent côté serveur. Les identifiants utilisateur
transitent par `flutter_secure_storage` (cf. CLAUDE.md § Sécurité).
