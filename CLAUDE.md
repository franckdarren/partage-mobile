# CLAUDE.md — Partage+ (Application Mobile)

Ce fichier fournit le contexte du projet pour Claude Code lors du développement de l'application mobile **Partage+**. Il est la **source de vérité** : en cas de contradiction avec un autre document, c'est ce fichier qui fait foi.

> **Documents liés**
> - [ROADMAP.md](ROADMAP.md) — planning détaillé par phases, contrat API complet, modèle de données backend, risques.
> - [design/partage/DESIGN.md](design/partage/DESIGN.md) — design system (tokens, composants).
> - `design/*/screen.png` — maquettes de référence des 4 écrans principaux.

**Dernière mise à jour** : 31 juillet 2026 — arbitrages de périmètre v1 actés (§ Périmètre v1).

---

## Vue d'ensemble du projet

**Partage+** est une application mobile de solidarité qui met en relation :
- des **donateurs** (particuliers, familles, restaurants, commerces, organisateurs d'événements)
- des **bénéficiaires** (orphelinats, associations, étudiants, personnes dans le besoin, familles à revenus modestes)

**Objectif principal** : réduire le gaspillage (alimentaire, vêtements, surplus divers), faciliter les dons locaux et créer une communauté d'entraide.

**Plateformes ciblées** : Android (priorité 1), iOS (ultérieurement).

---

## Organisation & dépôts

Le projet est réparti sur **deux dépôts**, développés **en parallèle par deux personnes** (1 mobile + 1 backend) :

| Dépôt | Contenu |
|---|---|
| `partage` (ce dépôt) | Application Flutter |
| `partage-api` | Backend Django REST Framework |

⚠️ **Conséquence directe** : le contrat API (§ ROADMAP.md §8) doit être **figé avant le démarrage de la Phase 3**. Toute modification ultérieure d'un endpoint ou d'un nom de champ se négocie entre les deux dépôts — ne jamais changer unilatéralement.

Le dossier `design/` contient les maquettes de référence. Il ne doit **jamais** être déclaré dans `pubspec.yaml` (≈ 1,5 Mo de PNG qui partiraient dans l'APK). `assets/` est réservé aux ressources réellement embarquées (`fonts/`, `images/`, `icons/`).

---

## Stack technique

| Composant | Technologie |
|---|---|
| Application mobile | Flutter (Dart) — Flutter 3.44.5 / Dart 3.12.2 |
| Backend | Django + Django REST Framework (Python) |
| Authentification | Simple JWT (access 15 min, refresh 7 j avec rotation + blacklist) |
| Filtrage API | django-filter |
| Gestion images | Pillow |
| Base de données | PostgreSQL (hébergée sur Supabase Free Tier) |
| Stockage fichiers | Supabase Storage (buckets `dons`, `avatars`) |
| Notifications push | Firebase Cloud Messaging |
| Cartographie | OpenStreetMap via `flutter_map` |

**Contraintes techniques** :
- Uniquement des services gratuits et technologies open source (v1)
- Optimisation pour connexions internet instables
- Compatibilité avec smartphones Android bas de gamme
- Application légère, chargement rapide, faible consommation de données

### Décisions techniques actées

Ces choix sont **tranchés**, ne pas les remettre en question sans décision explicite :

| Sujet | Décision | Raison |
|---|---|---|
| Gestion d'état | **Riverpod** (`flutter_riverpod` + `riverpod_annotation`) | `AsyncValue` couvre nativement chargement/erreur/données — indispensable avec des connexions instables. Testable hors widget tree. |
| Cartographie | **`flutter_map`** + tuiles OSM | Le cahier des charges initial mentionnait *React Native Maps*, incompatible avec Flutter. **Incohérence résolue.** Respecter la [tile usage policy](https://operations.osmfoundation.org/policies/tiles/) OSM : User-Agent identifiant + cache disque obligatoires. |
| Navigation | **`go_router`** + `StatefulShellRoute.indexedStack` | Deep links (bouton Partager), redirection auth centralisée, préservation de l'état des 4 onglets. |
| Client HTTP | **`dio`** + intercepteurs | Refresh JWT automatique, retry avec backoff, timeouts courts, annulation. |
| Recherche géographique | **Bounding box SQL + tri Haversine**, PAS GeoDjango | GeoDjango exige GDAL/GEOS en binaires natifs (pénible sous Windows) pour un bénéfice nul à l'échelle du MVP. PostGIS reste ouvert en v2. |
| Police | **Plus Jakarta Sans bundlée en local** (`assets/fonts/`), PAS `google_fonts` | `google_fonts` télécharge au runtime → texte absent ou fallback dégradé sur connexion instable. |
| Sérialisation | `freezed` + `json_serializable` | Modèles immuables, `copyWith`, unions de statuts. ⚠️ `freezed` se résout en **3.2.6-dev.1** : la version stable ne supporte pas encore l'`analyzer` 12 livré avec Flutter 3.44.5. Codegen vérifié fonctionnel en Phase 0. |
| Providers Riverpod | **Déclaration manuelle**, sans `riverpod_generator` | Le codegen imposerait de rétrograder `flutter_riverpod` de 3.4.2 à 3.3.2 (conflit d'`analyzer`). Riverpod 3 supporte pleinement la déclaration manuelle : `NotifierProvider<T, S>(T.new)`. Ni `riverpod_annotation`, ni `riverpod_lint`, ni `custom_lint` ne sont installés. |
| `permission_handler` | **Figé en 12.0.0** | La 13.x embarque `permission_handler_android` 14, qui code en dur `compileSdk = 37`. Flutter 3.44 compile en 36, et la plateforme 37 n'est publiée que sous le nom `android-37.0` : Gradle cherche `android-37` et échoue. À lever en Phase 3. |
| Stockage local | `flutter_secure_storage` (tokens) + `drift`/`sqflite` (cache dons) | Les tokens JWT ne doivent **jamais** transiter par `SharedPreferences`. |
| Messagerie in-app | **Hors périmètre v1** | Absente des maquettes. Le contact se fait via les coordonnées révélées après confirmation de la réservation. |

---

## Périmètre v1

Les maquettes montraient plusieurs fonctionnalités absentes du cahier des charges initial. Arbitrage rendu :

### Inclus en v1

- Les 6 fonctionnalités MVP d'origine (§ Fonctionnalités).
- **4ᵉ onglet « Alertes »** : centre de notifications in-app (les maquettes montrent une barre à 4 onglets — Explorer, Donner, Alertes, Compte).
- **Statut `archive` + réactivation** d'un don (5 statuts au lieu de 4).
- **Créneau de rendez-vous** sur la réservation (« RDV à 18:30 aujourd'hui »).
- **Floutage de la localisation** — voir § Confidentialité de la localisation, règle critique.
- **Badge « vérifié »** sur le profil : simple booléen activé manuellement par un administrateur en v1 (coût quasi nul, gain de confiance important entre inconnus).
- **Profil public** d'un donateur (accessible depuis « VOIR PROFIL » sur l'écran Détails).
- **Mode sombre**, dès la v1 — voir § Design system.
- Partage d'un don (`share_plus` + deep link).
- Recherche plein texte + filtres (catégorie, distance, tri).

### Reporté en v1.1

- **Notation / réputation des donateurs** (« 4.9 (12 dons) », écran d'évaluation post-récupération). Raison : au lancement, tous les profils sont à 0 don et 0 avis — le système ne devient utile qu'avec une masse critique d'utilisateurs.
- **Statistiques d'impact** (« 12 repas sauvés », « 4.2 kg CO2 évité »). Raison : le barème de conversion n'est pas défini.

> Les écrans **Compte** et **Détails** s'écarteront donc légèrement des PNG de référence : pas de grille d'impact sous le nom, pas de ligne d'étoiles sous le donateur. Le reste doit être fidèle au pixel près.
> Prévoir la place dans la mise en page pour réintégrer ces blocs en v1.1 sans refonte.

---

## Design system

Les tokens sont définis dans [design/partage/DESIGN.md](design/partage/DESIGN.md). Le mapping complet vers Flutter (`ColorScheme`, `TextTheme`, espacements, rayons, élévations) figure en **[ROADMAP.md §6](ROADMAP.md)**.

### Règles absolues

- **Aucune couleur, taille de police, rayon ou espacement codé en dur** hors de `lib/core/theme/`. Toujours passer par `Theme.of(context)`.
- **Jamais de texte sous 14 px** pour du contenu (exigence d'accessibilité du design system).
- Les ombres Material par défaut sont trop dures : utiliser les élévations définies (`0 4 20 rgba(0,0,0,0.04)` niveau 1, `0 10 30 rgba(0,0,0,0.08)` niveau 2).
- Barres haute et basse : `BackdropFilter(blur: 12)` + fond `surface` à 90 %.

### Incohérences du design system — résolues

| Point | Prose de DESIGN.md | Tokens / maquettes | **Retenu** |
|---|---|---|---|
| Fond | « Paper White #FCFCFA » | `surface: #f3faff` | **`#f3faff`** — les PNG confirment le bleu très clair. |
| Texte | « Deep Charcoal #264653 » | `on-surface: #001f29` | **`#001f29`** |
| Rayons | `md 0.75rem / lg 1rem / xl 1.5rem` | Tailwind : `lg 0.5rem / xl 0.75rem` | **Captures font foi** : boutons et champs **12 px**, cartes **16 px**, chips et marqueurs **pleine rondeur**. |
| `primaryContainer` | — | `#2d6a4f` (vert foncé) sur `#a8e7c5` (vert clair) | Inversion **volontaire** par rapport à la convention Material 3. **Ne pas « corriger »** : les marqueurs de carte et les chips de catégorie en dépendent. |

### Mode sombre

Le mode sombre est **dans le périmètre v1**. ⚠️ `DESIGN.md` ne définit **qu'une palette claire** ; les classes `dark:` présentes dans les maquettes HTML ne constituent pas une vraie palette sombre (elles réutilisent des tokens clairs).

**Une palette sombre complète (~40 tokens) doit donc être produite et validée en Phase 0, avant de commencer le design system Flutter.** Tant qu'elle n'existe pas, ne pas coder d'écran.

Chaque écran doit être validé dans les **deux** thèmes avant d'être considéré comme terminé.

### Couleurs de catégorie

**Identiques dans les deux thèmes** — ce sont des repères de marque, pas des surfaces tonales. Un marqueur « alimentation » doit rester le même vert en clair comme en sombre, sinon l'utilisateur perd son repère sur la carte.

Elles sont exposées par l'extension de thème `CategoryColors`, **et non** par les rôles `primaryContainer` / `secondaryContainer` / `tertiaryContainer` : ces derniers suivent la dérivation Material 3 normale, pour que les composants Material standard restent corrects dans chaque thème.

```dart
final categories = Theme.of(context).extension<CategoryColors>()!;
// ou, plus simplement :
final fond = CategorieDon.nourriture.fond(categories);
```

| Catégorie | Fond | Contenu |
|---|---|---|
| Alimentation | `#2D6A4F` | `#A8E7C5` |
| Vêtements | `#FFAB69` | `#783D01` |
| Objets & Matériel | `#775B06` | `#FCD579` |

### Composants partagés

Le design system vit dans `lib/shared/widgets/`. **Ne pas réécrire ces éléments à la main dans un écran** : les corriger ici les corrige partout.

| Dossier | Composants |
|---|---|
| `boutons/` | `PartagePrimaryButton` (états repos → chargement → succès), `PartageSecondaryButton` |
| `saisie/` | `SoftWellField` |
| `controles/` | `SegmentedToggle<T>` |
| `indicateurs/` | `CategoryChip`, `StatusBadge` |
| `cartes/` | `DonCard` (grille 2 colonnes), `DonListTile` (liste 1 colonne), `DonCardSkeleton` |
| `structure/` | `PartageAppBar` (`.marque()` / `.retour()` / `.titre()`), `PartageBottomNav`, `CoquillePrincipale`, `EmptyState`, `OfflineBanner` |
| `carte/` | `DonMarker` |
| `medias/` | `PhotoDon` (cache + `memCacheWidth` + repli) |
| `effets/` | `EchelleAuTap` |

`ImpactStatCard` n'existe pas : les statistiques d'impact sont reportées en v1.1.

**Galerie de validation** : `/debug/design-system`, accessible en flavor `dev` par l'icône palette de l'écran Explorer. Elle présente tous les composants avec une bascule clair/sombre. **Tout nouveau composant partagé doit y être ajouté** — c'est le seul endroit où l'on peut le comparer aux PNG sans lancer un parcours complet.

### Constantes métier

`CategorieDon` et `StatutDon` (`lib/core/constants/`) portent le `code` échangé avec l'API. **Ne pas modifier ces codes sans synchroniser `partage-api`.** Les deux enums retombent sur une valeur par défaut si l'API renvoie un code inconnu : un don doit rester affichable même si le backend prend de l'avance sur l'application.

`Formatage` (`lib/core/utils/`) centralise la mise en forme française. La distance est arrondie à 50 m sous le kilomètre — afficher « 347 m » suggérerait une précision que la localisation floutée n'a pas.

---

## Architecture du projet Flutter

Clean Architecture, feature-first :

```
lib/
├── main.dart                       # bootstrap, ProviderScope, init Firebase
├── app.dart                        # MaterialApp.router (thèmes clair + sombre)
├── core/
│   ├── config/                     # env (URL API), flavors dev/prod
│   ├── constants/                  # catégories, rayons, durées
│   ├── theme/                      # app_colors, app_typography, app_spacing,
│   │                               #   app_radius, app_elevation, app_theme
│   ├── network/                    # dio_client, auth_interceptor,
│   │                               #   retry_interceptor, connectivity_service
│   ├── router/                     # go_router + StatefulShellRoute
│   ├── storage/                    # secure storage, cache DB
│   ├── errors/                     # Failure, mapping exception → message FR
│   └── utils/                      # Haversine, formatage distances/dates
├── features/
│   ├── auth/                       # onboarding, inscription, connexion, session
│   ├── dons/                       # liste, recherche, filtres, détail
│   ├── carte/                      # flutter_map, marqueurs, géolocalisation
│   ├── publication/                # formulaire, photo, géocodage
│   ├── reservation/                # réserver, créneau, annuler, confirmer
│   ├── compte/                     # profil, onglets, réglages
│   ├── notifications/              # FCM + centre d'alertes
│   └── moderation/                 # signalement
├── shared/
│   ├── models/                     # Don, Utilisateur, Reservation, Categorie…
│   └── widgets/                    # composants du design system
└── l10n/                           # fr (défaut)
```

Chaque feature suit : `data/` (datasources API, repository impl), `domain/` (entités, repository abstrait, use cases), `presentation/` (screens, widgets, providers Riverpod).

---

## Modèle de données

### Don

- `id`
- `donateur` (FK Utilisateur)
- `titre`
- `description`
- `categorie` (FK — `nourriture` | `vetements` | `objets`)
- `quantite`
- `photo_url`
- `latitude` / `longitude` — **coordonnées exactes, jamais exposées publiquement**
- `latitude_floue` / `longitude_floue` — décalage aléatoire déterministe ~300 m
- `ville`
- `adresse_precise` — révélée uniquement après confirmation de la réservation
- `date_publication`
- `date_expiration`
- `statut` : `disponible` | `reserve` | `recupere` | `expire` | `archive`
- `nombre_vues`, `est_signale`

### Autres entités

`Utilisateur`, `Categorie`, `Reservation` (avec `creneau_rdv` et `code_retrait`), `Notification`, `AppareilFCM`, `Signalement`.
Définitions complètes en **[ROADMAP.md §7](ROADMAP.md)**.
`Evaluation` est modélisée mais **non implémentée en v1** (reportée avec la notation).

### Conventions API

- JSON en `snake_case` (aligné DRF).
- Pagination `PageNumberPagination`, `page_size = 20`.
- Erreurs : `{"code": "...", "message": "...", "champs": {...}}`.
- Dates en ISO 8601 UTC.
- Préfixe : `/api/v1/`.

Contrat complet des 24 endpoints : **[ROADMAP.md §8](ROADMAP.md)**.

---

## Fonctionnalités du MVP

1. **Création de compte / Authentification**
   - Inscription, connexion, modification du profil, suppression de compte (RGPD)
   - Champs utilisateur : nom, email, téléphone, photo de profil, localisation

2. **Publication d'un don**
   - Type, titre, description, quantité, photo, localisation, date d'expiration
   - Brouillon local auto-sauvegardé, upload résilient avec file d'attente hors ligne

3. **Consultation des dons**
   - Liste paginée + vue carte (bascule Carte/Liste)
   - Recherche plein texte, filtres catégorie / distance / tri
   - Infos affichées : catégorie, distance, photo, titre, temps restant

4. **Réservation d'un don**
   - Réservation, proposition de créneau, confirmation par le donateur
   - Révélation des coordonnées et de l'adresse exacte à la confirmation
   - Code de retrait à 6 chiffres validant la remise en main propre

5. **Notifications** (Firebase Cloud Messaging + centre in-app)
   - Nouveaux dons proches, confirmation de réservation, rappel de récupération, annulation
   - Écran « Alertes » listant l'historique, avec badge de non-lues

6. **Historique & compte**
   - Onglets : Mes dons / Mes réservations / Historique
   - Statuts visibles, archivage et réactivation d'un don

---

## Géolocalisation

- Calcul de distance basé sur latitude/longitude (Haversine).
- Affichage des dons proches, clustering des marqueurs sur la carte.
- Le refus de la permission de géolocalisation **ne doit jamais bloquer l'application** : repli sur la ville du profil.
- Écran d'explication affiché **avant** la boîte de dialogue système de permission.
- Géocodage d'adresse via Nominatim OSM : limite de 1 req/s, User-Agent conforme, debounce et cache obligatoires.

### Confidentialité de la localisation — RÈGLE CRITIQUE

Les coordonnées exactes d'un don et son adresse précise ne sont **jamais** renvoyées par l'API à un utilisateur qui n'est ni le donateur, ni un réservataire dont la réservation est confirmée.

Le floutage est appliqué **côté serveur, dans le sérialiseur DRF** — jamais côté client. Un floutage purement visuel dans Flutter serait contournable par simple inspection de la réponse HTTP, et exposerait le domicile de particuliers. Un test API dédié doit couvrir ce point.

---

## Sécurité et modération

- Authentification JWT, tokens en `flutter_secure_storage` uniquement.
- Validation des données côté client **et** serveur — ne jamais faire confiance au client.
- Signalement des dons et des utilisateurs ; masquage automatique au-delà d'un seuil de signalements.
- Rate limiting DRF sur authentification, publication, réservation, signalement.
- Suppression automatique des dons expirés (tâche planifiée).
- Réservation concurrente : `select_for_update` + transition d'état atomique (deux utilisateurs ne peuvent pas réserver le même don).
- Pas de log de données personnelles en build release.
- RGPD : charte, politique de confidentialité, export et suppression des données.

---

## Conventions de code

- **Dart/Flutter** : `effective_dart` style guide, `flutter_lints` activé, plus `prefer_const_constructors`, `require_trailing_commas`, `avoid_print`.
- Nommage des fichiers en `snake_case`.
- Un widget = un fichier si le widget est réutilisable/complexe.
- Séparer logique métier (providers/use cases) et UI (widgets).
- **Aucun appel API dans un widget.** Chaîne obligatoire : widget → provider → use case → repository → datasource.
- Gérer les erreurs réseau proprement (connexions instables attendues) : tout message d'erreur affiché est en français et compréhensible par un non-technicien, jamais une trace technique.
- Tout code de couleur/dimension passe par le thème (voir § Design system).

---

## Performance

- Lazy loading des listes de dons (pagination, déclenchement à 80 % du scroll).
- Compression des images avant upload (≤ 1280 px, qualité 80, cible < 300 Ko).
- Mise en cache des images (`cached_network_image` avec `memCacheWidth` calibré).
- Cache de tuiles OSM sur disque (obligatoire, cf. politique OSM).
- Cache SQL des dons pour consultation hors ligne.
- Éviter les rebuilds inutiles (`const`, sélecteurs de state ciblés).
- **Budget APK : < 25 Mo** — vérifier avec `flutter build apk --analyze-size`.

---

## Accessibilité

Le public cible inclut des personnes peu familières avec le numérique. Non négociable :

- Cibles tactiles ≥ 48 dp.
- `Semantics` sur toute icône sans libellé textuel.
- Contraste AA minimum, vérifié dans les deux thèmes.
- Mise en page qui tient jusqu'à **200 %** de mise à l'échelle du texte.

---

## Commandes utiles

```bash
flutter pub get                          # installer les dépendances
flutter analyze                          # analyse statique / lint
flutter test                             # tests unitaires et de widgets
dart run build_runner build              # génération freezed / json_serializable

# Lancement — le flavor ET le fichier d'environnement sont tous deux requis
flutter run   --flavor dev  --dart-define-from-file=env/dev.json
flutter run   --flavor prod --dart-define-from-file=env/prod.json

# Publication
flutter build appbundle --flavor prod --release --dart-define-from-file=env/prod.json
flutter build apk --analyze-size         # contrôle du budget de taille (< 25 Mo)
```

> `flutter run` sans `--flavor` échoue : le projet définit deux flavors Android
> et Gradle ne peut pas choisir à votre place.

---

## Notes pour Claude Code

- Toujours vérifier la cohérence avec le contrat API ([ROADMAP.md §8](ROADMAP.md)) avant d'implémenter un appel réseau. Le backend est développé dans un dépôt séparé, en parallèle : un endpoint peut ne pas être encore disponible — dans ce cas, coder contre un `Fake…Repository` plutôt que d'attendre.
- Ne pas introduire de dépendances payantes ou nécessitant une clé API premium (contrainte « gratuit et open source »).
- Prioriser la simplicité et l'accessibilité de l'UI.
- **Se référer aux PNG de `design/`** avant d'implémenter un écran maquetté, et signaler tout écart nécessaire plutôt que d'improviser.
- Ne jamais exposer de coordonnées exactes côté client (§ Confidentialité de la localisation).
- Le cahier des charges est évolutif : mettre à jour ce fichier à chaque sprint si de nouvelles décisions techniques sont prises.
