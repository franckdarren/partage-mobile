# CLAUDE.md — Partage+ (Application Mobile)

Ce fichier fournit le contexte du projet pour Claude Code lors du développement de l'application mobile **Partage+**.

## Vue d'ensemble du projet

**Partage+** est une application mobile de solidarité qui met en relation :
- des **donateurs** (particuliers, familles, restaurants, commerces, organisateurs d'événements)
- des **bénéficiaires** (orphelinats, associations, étudiants, personnes dans le besoin, familles à revenus modestes)

**Objectif principal** : réduire le gaspillage (alimentaire, vêtements, surplus divers), faciliter les dons locaux et créer une communauté d'entraide.

**Plateformes ciblées** : Android (priorité 1), iOS (ultérieurement).

## Stack technique

| Composant | Technologie |
|---|---|
| Application mobile | Flutter (Dart) |
| Backend | Django + Django REST Framework (Python) |
| Authentification | Simple JWT |
| Filtrage API | django-filter |
| Gestion images | Pillow |
| Base de données | PostgreSQL (hébergée sur Supabase Free Tier) |
| Stockage fichiers | Supabase Storage (images dons, photos profil, éventuellement vidéos) |
| Notifications push | Firebase Cloud Messaging |
| Cartographie | OpenStreetMap |

> ⚠️ **Point à clarifier** : le cahier des charges mentionne React Native Maps comme bibliothèque de cartographie, ce qui est incohérent avec un frontend Flutter. Pour l'app mobile Flutter, préférer un package compatible comme `flutter_map` (OpenStreetMap) ou `flutter_osm_plugin`.

**Contraintes techniques** :
- Uniquement des services gratuits et technologies open source (v1)
- Optimisation pour connexions internet instables
- Compatibilité avec smartphones Android bas de gamme
- Application légère, chargement rapide, faible consommation de données

## Architecture du projet Flutter

Structure recommandée (Clean Architecture / feature-first) :

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   ├── network/          # client HTTP, intercepteurs JWT
│   └── errors/
├── features/
│   ├── auth/              # création de compte, connexion, profil
│   ├── dons/              # publication, consultation, gestion des dons
│   ├── reservation/       # réservation d'un don
│   ├── notifications/     # FCM
│   ├── historique/        # dons publiés / récupérés / réservations
│   └── carte/             # géolocalisation, affichage carte
├── shared/
│   ├── widgets/
│   └── models/
└── l10n/                  # internationalisation si besoin
```

Chaque feature suit idéalement : `data/` (repositories, datasources API), `domain/` (entités, use cases), `presentation/` (screens, widgets, state management).

**Gestion d'état** : à définir selon préférence (Provider, Riverpod, Bloc). Riverpod ou Bloc recommandés pour un projet de cette taille.

## Modèle de données — Don

Chaque don possède :
- `id`
- `titre`
- `description`
- `type_don` (nourriture, vêtements, objets divers, …)
- `quantite`
- `photo`
- `latitude` / `longitude`
- `date_publication`
- `date_expiration`
- `statut` : `disponible` | `réservé` | `récupéré` | `expiré`

## Fonctionnalités du MVP

1. **Création de compte / Authentification**
   - Inscription, connexion, modification du profil
   - Champs utilisateur : nom, email, téléphone, photo de profil, localisation

2. **Publication d'un don**
   - Type, description, quantité, photo, localisation, durée de disponibilité

3. **Consultation des dons**
   - Liste des dons disponibles
   - Filtrage par distance
   - Affichage sur carte (OpenStreetMap)
   - Infos affichées : type, distance, photo, description, disponibilité

4. **Réservation d'un don**
   - Réservation, réception des infos du donateur, organisation de la récupération

5. **Notifications** (Firebase Cloud Messaging)
   - Nouveaux dons proches
   - Confirmation de réservation
   - Rappel de récupération

6. **Historique**
   - Dons publiés, dons récupérés, réservations

## Géolocalisation

- Calcul de distance entre utilisateurs basé sur latitude/longitude
- Affichage des dons proches et visualisation sur carte

## Sécurité et modération

- Authentification sécurisée (JWT)
- Validation des données côté client et serveur
- Signalement des utilisateurs
- Suppression automatique des dons expirés

## Conventions de code

- **Dart/Flutter** : suivre l'`effective_dart` style guide, `flutter_lints` activé
- Nommage des fichiers en `snake_case`
- Un widget = un fichier si le widget est réutilisable/complexe
- Séparer logique métier (state management) et UI (widgets)
- Appels API centralisés dans une couche `network`/`repository`, jamais directement dans les widgets
- Gérer les erreurs réseau proprement (connexions instables attendues)

## Performance

- Lazy loading des listes de dons (pagination)
- Compression des images avant upload
- Mise en cache des images (ex: `cached_network_image`)
- Éviter les rebuilds inutiles (const widgets, sélecteurs de state ciblés)

## Commandes utiles

```bash
flutter pub get              # installer les dépendances
flutter run                   # lancer l'app
flutter test                  # lancer les tests
flutter analyze               # analyse statique / lint
flutter build apk             # build Android
```

## Notes pour Claude Code

- Toujours vérifier la cohérence avec le backend Django REST Framework (endpoints, format JSON) avant d'implémenter un appel API.
- Ne pas introduire de dépendances payantes ou nécessitant une clé API premium (contrainte "gratuit et open source").
- Prioriser la simplicité et l'accessibilité de l'UI (public cible incluant utilisateurs peu familiers avec la technologie).
- Le cahier des charges est évolutif : ce fichier doit être mis à jour à chaque sprint si de nouvelles décisions techniques sont prises.
