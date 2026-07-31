# ROADMAP — Partage+ (v1 / MVP Android)

> Document de pilotage produit & technique.
> Base : [CLAUDE.md](CLAUDE.md) (cahier des charges) + [assets/partage/DESIGN.md](assets/partage/DESIGN.md) (design system) + les 4 maquettes de [assets/](assets/).
> Dernière mise à jour : 31 juillet 2026 — Flutter 3.44.5 / Dart 3.12.2.
>
> **Arbitrages actés le 31/07/2026** — répercutés dans tout ce document et dans CLAUDE.md :
> 1. **Périmètre intermédiaire** : notation/réputation et statistiques d'impact CO2 reportées en v1.1 ; archivage, onglet Alertes, créneau de RDV et floutage de localisation conservés en v1.
> 2. **Deux développeurs en parallèle** (1 mobile + 1 backend) → le contrat API (§8) doit être figé avant la Phase 3.
> 3. **Mode sombre inclus en v1** → une palette sombre complète doit être produite en Phase 0, elle n'existe pas aujourd'hui.

---

## 1. Synthèse

| | |
|---|---|
| **Objectif v1** | Application Android permettant de publier un don, le découvrir sur carte/liste, le réserver et organiser sa récupération. |
| **État actuel** | Projet Flutter vierge (`flutter create`), 0 dépendance métier, 0 écran. Backend inexistant. Maquettes HTML validées pour 4 écrans. |
| **Écrans maquettés** | Explorer (carte + liste), Détails du don, Publier un don, Compte. |
| **Écrans à concevoir** | Onboarding, Inscription/Connexion, Alertes, Profil public, Réglages, Filtres, Confirmation de réservation. |
| **Équipe** | 2 personnes en parallèle : 1 mobile + 1 backend, sur deux dépôts distincts (`partage`, `partage-api`). |
| **Charge estimée** | ≈ **80 jours-homme** (≈ 61 j mobile, ≈ 19 j backend), soit **≈ 10 semaines** de chemin critique. |
| **Périmètre v1** | Intermédiaire (§4) : notation/réputation et statistiques d'impact CO2 **reportées en v1.1**. Mode sombre **inclus en v1**. |
| **Jalons** | J1 Fondations · J2 Socle backend+auth · J3 Découverte · J4 Boucle du don · J5 Compte & Alertes · J6 Durcissement · J7 Release |

---

## 2. État des lieux du dépôt

```
partage/
├── lib/main.dart          ← template compteur Flutter, à supprimer
├── pubspec.yaml           ← seulement cupertino_icons + flutter_lints
├── assets/                ← MAQUETTES (pas des assets d'app !)
│   ├── partage/DESIGN.md
│   ├── explorer_les_dons/{code.html,screen.png}
│   ├── d_tails_du_don/{code.html,screen.png}
│   ├── publier_un_don/{code.html,screen.png}
│   └── mon_profil/{code.html,screen.png}
├── android/app/build.gradle.kts   ← applicationId = com.example.partage (à changer)
└── test/widget_test.dart  ← teste le compteur, à supprimer
```

**Actions immédiates (Phase 0)**
- Déplacer les maquettes vers `design/` — sinon elles seront embarquées dans l'APK dès qu'on déclarera `assets/` dans `pubspec.yaml` (≈ 1,5 Mo de PNG inutiles, contraire à la contrainte « app légère »).
- `assets/` sera réservé aux vraies ressources : `assets/fonts/`, `assets/images/`, `assets/icons/`.
- Changer `applicationId` : `com.example.partage` → `org.partageplus.app` (ou équivalent). **Impossible après publication Play Store.**
- Supprimer le code template (`main.dart`, `widget_test.dart`).

⚠️ Les images des maquettes pointent vers `lh3.googleusercontent.com/aida-public/…` : ce sont des placeholders temporaires. Prévoir des visuels libres de droits (Unsplash/Pexels) pour l'onboarding et les états vides.

---

## 3. Décisions techniques à acter

| # | Sujet | Recommandation | Justification |
|---|---|---|---|
| D1 | **Gestion d'état** | **Riverpod** (`flutter_riverpod` + `riverpod_annotation`) | Testable sans widget tree, gestion native de l'async (`AsyncValue` couvre chargement/erreur/données — indispensable avec des connexions instables), moins verbeux que Bloc. |
| D2 | **Cartographie** | **`flutter_map`** + tuiles OpenStreetMap | Tranche l'incohérence signalée dans CLAUDE.md (React Native Maps ≠ Flutter). Gratuit, open source, pas de clé API. Respecter la [tile usage policy](https://operations.osmfoundation.org/policies/tiles/) OSM : User-Agent identifiant + cache disque obligatoires. |
| D3 | **Navigation** | **`go_router`** | Routes déclaratives, deep links (nécessaires pour le bouton « partager » de l'écran Détails), redirection auth centralisée, `StatefulShellRoute` pour la barre de navigation persistante. |
| D4 | **Réseau** | **`dio`** + intercepteurs | Intercepteur JWT + refresh automatique, retry, timeouts courts, annulation. Plus complet que `http` pour un contexte réseau dégradé. |
| D5 | **Recherche géo backend** | **Bounding box SQL + Haversine**, PAS GeoDjango | GeoDjango exige GDAL/GEOS en binaires natifs — installation pénible sous Windows. Un préfiltre bounding box (indexé sur lat/lng) puis un tri Haversine tient largement l'échelle du MVP. PostGIS reste ouvert en v2. |
| D6 | **Police** | **Bundler Plus Jakarta Sans en local** (`assets/fonts/`), PAS `google_fonts` | `google_fonts` télécharge au runtime → texte invisible ou fallback moche sur connexion instable. 4 fichiers TTF (400/600/700/800) ≈ 400 Ko. |
| D7 | **Icônes** | Material Icons intégrées + `assets/icons/` SVG pour les manquantes | Les maquettes utilisent Material Symbols (`home_pin`, `add_a_photo`, `near_me`…). La plupart existent dans `Icons.*` ; compléter au cas par cas plutôt que d'embarquer la police variable entière. |
| D8 | **Stockage local** | `flutter_secure_storage` (tokens JWT) + `drift` ou `sqflite` (cache dons) | Les tokens ne doivent jamais être en `SharedPreferences`. Cache SQL pour la consultation hors ligne. |
| D9 | **Messagerie in-app** | **Hors scope v1** | Absente des 4 maquettes. Contact via coordonnées révélées après réservation. `DESIGN.md` mentionne un bouton « Message » — à repousser en v1.1. |
| D10 | **Sérialisation** | `freezed` + `json_serializable` | Modèles immuables, `copyWith`, unions pour les statuts. Génération via `build_runner`. |

---

## 4. Écarts entre CLAUDE.md et les maquettes

Les maquettes définissaient un périmètre **plus large** que le MVP décrit dans CLAUDE.md. **Arbitrage rendu le 31/07/2026 : périmètre intermédiaire.** CLAUDE.md a été mis à jour en conséquence.

| Élément vu dans les maquettes | **Décision v1** | Impact |
|---|---|---|
| Onglet **« Alertes »** dans la barre de nav (4 onglets) | ✅ **Inclus** | Écran + endpoint centre de notifications in-app (Phase 9). Structurel : la barre de nav est à 4 onglets sur les 4 maquettes. |
| Statut **« ARCHIVÉ »** + action **« Réactiver »** | ✅ **Inclus** | 5ᵉ statut `archive` + endpoint de réactivation (Phases 2 et 8). |
| **« RDV à 18:30 aujourd'hui »** | ✅ **Inclus** | Champ `creneau_rdv` sur la réservation + UI de sélection (Phase 6). |
| **« Localisation approximative »** (cercle flou, pas d'adresse) | ✅ **Inclus** | Règle de confidentialité : coordonnées bruitées (~300 m) tant que la réservation n'est pas confirmée. À appliquer **côté API**, pas seulement côté UI. Voir §12 (risque critique). |
| **Badge « vérifié »** sur l'avatar | ✅ **Inclus** | Champ `est_verifie`, activé manuellement depuis l'admin Django en v1. Coût quasi nul, gain de confiance important entre inconnus. |
| **« Voir profil »** donateur | ✅ **Inclus** | Écran profil public (nom, photo, ancienneté, dons publiés). Sans la note en v1. |
| Bouton **« Partager »** sur Détails | ✅ **Inclus** | `share_plus` + deep link `partageplus://don/{id}` (Phase 6). |
| **Recherche texte** + **bouton filtres** | ✅ **Inclus** | Recherche plein texte + filtres catégorie/distance/tri (Phases 2 et 4). |
| **Note & réputation** donateur (« 4.9 (12 dons) », étoile) | ⏸️ **Reporté v1.1** | Au lancement, tous les profils sont à 0 don et 0 avis : le système n'a de valeur qu'avec une masse critique d'utilisateurs. Modèle `Evaluation` défini en §7 mais non implémenté. **Réserver la place dans la mise en page** des écrans Détails et Profil public. |
| **Statistiques d'impact** (« 12 repas sauvés », « 4.2 kg CO2 évité ») | ⏸️ **Reporté v1.1** | Le barème de conversion n'est pas défini. **Réserver la place** sous le nom sur l'écran Compte. |
| **Menu hamburger** sur Explorer | ❓ **À trancher** | Drawer (à propos, charte, aide) ou suppression si jugé redondant avec l'onglet Compte. Décision attendue avant la Phase 4. |

> ⚠️ Conséquence sur la fidélité au design : les écrans **Compte** et **Détails** s'écarteront des PNG (pas de grille d'impact, pas de ligne d'étoiles). Tout le reste doit être fidèle au pixel près.

### Incohérences internes au design system

| Point | `DESIGN.md` (prose) | `DESIGN.md` (tokens) / `code.html` | **Décision** |
|---|---|---|---|
| Fond | « Paper White #FCFCFA » | `surface: #f3faff` (bleu très clair) | **Tokens font foi** → `#f3faff`. Les captures PNG confirment le bleu. |
| Texte | « Deep Charcoal #264653 » | `on-surface: #001f29` | **Tokens font foi** → `#001f29`. |
| Rayons | `md: 0.75rem, lg: 1rem, xl: 1.5rem` | Tailwind : `lg: 0.5rem, xl: 0.75rem` | **Se caler sur les captures** : boutons/inputs **12 px**, cartes **16 px**, chips **pleine rondeur**. |
| `primary-container` | — | `#2d6a4f` (vert foncé) avec `on-primary-container: #a8e7c5` (vert clair) | Inversion volontaire par rapport à la convention M3. **Ne pas « corriger »** : les marqueurs de carte et chips en dépendent. |

---

## 5. Architecture cible

```
lib/
├── main.dart                       # bootstrap, ProviderScope, init Firebase
├── app.dart                        # MaterialApp.router
├── core/
│   ├── config/                     # env (URL API), flavors dev/prod
│   ├── constants/                  # catégories, rayons, durées
│   ├── theme/
│   │   ├── app_colors.dart         # tokens DESIGN.md → Color
│   │   ├── app_typography.dart     # display-lg … label-caps
│   │   ├── app_spacing.dart        # base/xs/sm/md/lg/xl/safe-margin
│   │   ├── app_radius.dart
│   │   └── app_theme.dart          # ThemeData M3 assemblé
│   ├── network/
│   │   ├── dio_client.dart
│   │   ├── auth_interceptor.dart   # Bearer + refresh 401
│   │   ├── retry_interceptor.dart  # backoff réseau instable
│   │   └── connectivity_service.dart
│   ├── router/app_router.dart      # go_router + StatefulShellRoute
│   ├── storage/                    # secure storage, cache DB
│   ├── errors/                     # Failure, exception → message FR
│   └── utils/                      # distance Haversine, formatage dates/distances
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
│   └── widgets/                    # design system (voir Phase 1)
└── l10n/                           # fr (défaut) — arb prêt pour i18n
```

Chaque feature : `data/` (datasource API, repository impl) · `domain/` (entité, repository abstrait, use cases) · `presentation/` (screens, widgets, providers).

**Règle non négociable** (CLAUDE.md) : aucun appel API dans un widget. Widget → provider → use case → repository → datasource.

---

## 6. Design system → Flutter

### 6.1 Palette claire (`ColorScheme` Material 3, `Brightness.light`)

> La palette **sombre** est à produire en Phase 0 — voir §6.5, livrable bloquant.

Les tokens de `DESIGN.md` correspondent 1:1 aux champs de `ColorScheme` M3 — pas de `fromSeed`, on instancie explicitement.

```dart
const partagePlusColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary:              Color(0xFF0F5238),
  onPrimary:            Color(0xFFFFFFFF),
  primaryContainer:     Color(0xFF2D6A4F),
  onPrimaryContainer:   Color(0xFFA8E7C5),
  secondary:            Color(0xFF8E4E14),
  onSecondary:          Color(0xFFFFFFFF),
  secondaryContainer:   Color(0xFFFFAB69),
  onSecondaryContainer: Color(0xFF783D01),
  tertiary:             Color(0xFF5A4400),
  onTertiary:           Color(0xFFFFFFFF),
  tertiaryContainer:    Color(0xFF775B06),
  onTertiaryContainer:  Color(0xFFFCD579),
  error:                Color(0xFFBA1A1A),
  onError:              Color(0xFFFFFFFF),
  errorContainer:       Color(0xFFFFDAD6),
  onErrorContainer:     Color(0xFF93000A),
  surface:              Color(0xFFF3FAFF),
  onSurface:            Color(0xFF001F29),
  surfaceDim:           Color(0xFFBEDFEF),
  surfaceBright:        Color(0xFFF3FAFF),
  surfaceContainerLowest:  Color(0xFFFFFFFF),
  surfaceContainerLow:     Color(0xFFE6F6FF),
  surfaceContainer:        Color(0xFFD8F2FF),
  surfaceContainerHigh:    Color(0xFFCCEDFE),
  surfaceContainerHighest: Color(0xFFC6E8F8),
  onSurfaceVariant:     Color(0xFF404943),
  outline:              Color(0xFF707973),
  outlineVariant:       Color(0xFFBFC9C1),
  inverseSurface:       Color(0xFF123441),
  onInverseSurface:     Color(0xFFDFF4FF),
  inversePrimary:       Color(0xFF95D4B3),
  surfaceTint:          Color(0xFF2C694E),
);
```

Codes couleur des catégories (repris des marqueurs et chips) :

| Catégorie | Fond | Texte |
|---|---|---|
| Alimentation / Nourriture | `primaryContainer` `#2D6A4F` | `onPrimaryContainer` `#A8E7C5` |
| Vêtements | `secondaryContainer` `#FFAB69` | `onSecondaryContainer` `#783D01` |
| Objets & Matériel | `tertiaryContainer` `#775B06` | `onTertiaryContainer` `#FCD579` |

### 6.2 Typographie → `TextTheme`

| Token DESIGN.md | Slot Flutter | Taille / Hauteur / Graisse / Tracking |
|---|---|---|
| `display-lg` | `displaySmall` | 32 / 40 / w700 / −0,64 px |
| `headline-md` | `headlineSmall` | 24 / 32 / w600 / −0,24 px |
| `title-sm` | `titleMedium` | 18 / 24 / w600 / 0 |
| `body-lg` | `bodyLarge` | 16 / 24 / w400 / 0 |
| `body-sm` | `bodyMedium` | 14 / 20 / w400 / 0 |
| `label-caps` | `labelSmall` | 12 / 16 / w700 / +0,6 px, `UPPERCASE` |

> `letterSpacing` en Flutter est en **pixels logiques**, pas en `em` : −0.02em à 32 px = −0,64.
> Plancher de lisibilité imposé par le design : **jamais en dessous de 14 px** pour du texte de contenu.

### 6.3 Espacement, rayons, élévation

- Espacement : `base 4` · `xs 8` · `sm 12` · `md 16` · `lg 24` · `xl 32` · `safeMargin 20` · `gutter 12`.
- Rayons : boutons/inputs **12** · cartes/conteneurs **16** · chips/marqueurs **pleine rondeur**.
- Élévation (pas d'ombres Material par défaut, elles sont trop dures) :
  - Niveau 1 (cartes) : `BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 20, offset: Offset(0, 4))` + bordure 1 px `outlineVariant` @ 10 %.
  - Niveau 2 (modales) : `blurRadius: 30, offset: Offset(0, 10), alpha: 0.08`.
- Barres (haut/bas) : `BackdropFilter(blur: 12)` + fond `surface` @ 90 % + bordure `outlineVariant` @ 20 %.

### 6.4 Composants partagés à produire (Phase 1)

| Widget | Source | Notes |
|---|---|---|
| `PartageAppBar` | 4 maquettes | Variantes : titre+menu+filtre, retour+titre+action, titre seul. Glassmorphism. |
| `PartageBottomNav` | 4 maquettes | 4 onglets. Inactif = icône linéaire ; actif = icône pleine + `primary` + pastille `primaryContainer` @ 20 % arrondie. |
| `PartagePrimaryButton` | Détails, Publier | Plein `primary`, h. 56, rayon 12, `scale 0.98` au tap, état `loading` (spinner) + `success`. |
| `PartageSecondaryButton` | Détails (« VOIR PROFIL ») | Contour 2 px, pill, `label-caps`. |
| `SoftWellField` | Publier | Fond `#F4F4F2`, sans bordure au repos → bordure 2 px `primary` au focus + translation −2 px + ombre verte. Icône `primary` en préfixe. |
| `DonCard` | Explorer (liste) | Image 1:1, chip catégorie en haut-gauche, titre + « Gratuit », distance + temps restant. |
| `DonListTile` | Compte, carte flottante | Vignette 80×80 rayon 8, titre, sous-titre, badge de statut. |
| `CategoryChip` | Explorer, Détails | Pill, couleurs par catégorie (§6.1). |
| `StatusBadge` | Compte | `DISPONIBLE` / `RÉSERVÉ` / `ARCHIVÉ` / `RÉCUPÉRÉ`. |
| `SegmentedToggle` | Explorer | Carte ⇄ Liste, fond `surfaceContainerHigh`, pouce `primary`, animé 300 ms. |
| ~~`ImpactStatCard`~~ | Compte | ⏸️ **v1.1** — grand chiffre + `label-caps`. Non construit en v1 (stats d'impact reportées). |
| `DonMarker` | Explorer, Détails | Goutte, bordure blanche 4 px, icône catégorie, animation de rebond. |
| `EmptyState` | Compte (« Aucune réservation ») | Icône 64 px `outlineVariant` @ 60 %, message, CTA. |
| `DonCardSkeleton` | — | Shimmer pendant le chargement (réseau lent = besoin critique). |
| `OfflineBanner` | — | Bandeau « Mode hors ligne — données du {date} ». |

### 6.5 Mode sombre — **livrable manquant, bloquant**

Le mode sombre est **inclus dans le périmètre v1** (arbitrage du 31/07/2026).

⚠️ **La palette sombre n'existe pas.** `DESIGN.md` ne définit qu'une palette claire. Les classes `dark:` présentes dans le HTML des maquettes (`dark:text-primary-fixed`, `dark:bg-on-background/90`) **ne constituent pas un thème sombre** : elles réutilisent des tokens de la palette claire, ce qui donnerait un résultat incohérent. Les 4 PNG de référence sont tous en mode clair.

**Il faut donc produire une palette sombre complète (~40 tokens) en Phase 0, avant d'écrire le design system Flutter.** Deux approches :

| Approche | Coût | Commentaire |
|---|---|---|
| **Dérivation Material 3** (recommandé) | ~2 j | Générer la palette sombre depuis les couleurs sources (`primary #0f5238`, `secondary #8e4e14`, `tertiary #5a4400`) via le [Material Theme Builder](https://material-foundation.github.io/material-theme-builder/), puis ajuster à la main. Cohérent par construction, contraste AA garanti. |
| **Conception manuelle** | ~4 j | Contrôle total, mais chaque paire couleur/texte est à valider individuellement. |

**Points de vigilance spécifiques à ce design :**
- L'inversion `primaryContainer` foncé / `onPrimaryContainer` clair (§4) **ne se transpose pas mécaniquement** en sombre — les chips de catégorie et les marqueurs de carte doivent être revalidés visuellement.
- Le fond clair est un bleu (`#f3faff`), pas un blanc : la teinte du fond sombre doit rester dans la même famille (bleu-nuit désaturé) pour préserver l'identité.
- Les tuiles OpenStreetMap sont claires par nature. Prévoir un filtre CSS/matrice de couleurs sur la couche de tuiles, ou un jeu de tuiles sombre, sinon la carte « brûlera » l'écran en mode sombre. **Point souvent oublié, à traiter en Phase 5.**
- Les photos de dons ne s'assombrissent pas : vérifier les contrastes des chips superposées à l'image héro.

**Règle** : aucun écran n'est « terminé » tant qu'il n'a pas été validé dans les **deux** thèmes.

---

## 7. Modèle de données

### 7.1 Backend (Django)

```
Utilisateur (AbstractUser)
  id · nom · email(unique) · telephone · photo_url · latitude · longitude
  ville · est_verifie(bool) · nombre_dons(int)
  note_moyenne(decimal, calculé)    ⏸️ v1.1 — dépend de Evaluation
  date_inscription · est_actif · role(donateur|beneficiaire|les_deux)

Categorie
  id · code(nourriture|vetements|objets) · libelle · icone · couleur

Don
  id · donateur(FK) · titre · description · categorie(FK) · quantite
  photo_url · latitude · longitude · latitude_floue · longitude_floue   ← §4 confidentialité
  ville · adresse_precise           ← révélée après réservation confirmée
  date_publication · date_expiration
  statut(disponible|reserve|recupere|expire|archive)
  nombre_vues · est_signale

Reservation
  id · don(FK) · beneficiaire(FK) · date_reservation
  creneau_rdv(datetime, nullable) · message
  statut(en_attente|confirmee|annulee|honoree|expiree)
  code_retrait(char 6)              ← validation de la remise en main propre

Evaluation                        ⏸️ DÉFINI MAIS NON IMPLÉMENTÉ EN V1 (notation reportée)
  id · reservation(FK, unique) · auteur(FK) · cible(FK) · note(1-5) · commentaire · date

Notification
  id · destinataire(FK) · type(nouveau_don_proche|reservation|rappel|annulation|evaluation)
  titre · corps · don(FK nullable) · est_lue · date_creation

AppareilFCM
  id · utilisateur(FK) · token · plateforme · date_maj

Signalement
  id · auteur(FK) · don(FK nullable) · utilisateur_cible(FK nullable)
  motif · description · statut(ouvert|traite|rejete) · date
```

**Index requis** : `Don(latitude, longitude)` composite, `Don(statut, date_expiration)`, `Don(categorie, statut)`, recherche plein texte `GIN` sur `titre`+`description` (`pg_trgm`).

### 7.2 Mobile

Miroirs `freezed` des entités ci-dessus + champs calculés client (`distanceMetres`, `tempsRestant`) + `DonFiltre` (query, catégories, rayonKm, trierPar).

---

## 8. Contrat API (REST, `/api/v1/`)

| Méthode | Endpoint | Rôle |
|---|---|---|
| `POST` | `/auth/inscription/` | Création de compte → tokens |
| `POST` | `/auth/connexion/` | `TokenObtainPair` |
| `POST` | `/auth/refresh/` | Renouvellement du token d'accès |
| `POST` | `/auth/mot-de-passe/reset/` | Réinitialisation par email |
| `GET` `PATCH` | `/utilisateurs/moi/` | Profil privé |
| `GET` | `/utilisateurs/{id}/` | Profil public (nom, photo, badge vérifié, nb dons, ancienneté — note en v1.1) |
| ⏸️ `GET` | `/utilisateurs/moi/impact/` | `{repas_sauves, co2_evite_kg, …}` — **v1.1** |
| `GET` | `/dons/` | Liste paginée. Params : `lat`, `lng`, `rayon_km`, `categorie`, `q`, `statut`, `page` |
| `POST` | `/dons/` | Publication (`multipart/form-data`) |
| `GET` | `/dons/{id}/` | Détail (localisation floutée si non réservataire) |
| `PATCH` `DELETE` | `/dons/{id}/` | Modification / suppression (propriétaire) |
| `POST` | `/dons/{id}/archiver/` | Archivage manuel |
| `POST` | `/dons/{id}/reactiver/` | Réactivation (maquette Compte) |
| `POST` | `/dons/{id}/reserver/` | Crée une réservation `en_attente` |
| `GET` | `/reservations/` | Mes réservations (filtre `role=donateur\|beneficiaire`) |
| `POST` | `/reservations/{id}/confirmer/` | Donateur accepte + fixe le créneau → révèle les coordonnées |
| `POST` | `/reservations/{id}/annuler/` | Annulation par l'une des parties |
| `POST` | `/reservations/{id}/honorer/` | Validation par `code_retrait` → don `recupere` |
| ⏸️ `POST` | `/reservations/{id}/evaluation/` | Note 1-5 + commentaire — **v1.1** |
| `GET` | `/notifications/` | Centre d'alertes paginé |
| `POST` | `/notifications/{id}/lue/` | Marquer lue |
| `POST` | `/appareils/` | Enregistrement du token FCM |
| `POST` | `/signalements/` | Signaler un don ou un utilisateur |

**Conventions** : `snake_case` en JSON (aligné DRF) · pagination `PageNumberPagination`, `page_size=20` · erreurs `{"code": "...", "message": "...", "champs": {...}}` · toutes les dates en ISO 8601 UTC.

---

## 9. Roadmap par phases

> Estimations en **jours-homme** pour un développeur expérimenté Flutter/Django.
> `[M]` = mobile · `[B]` = backend · `[D]` = design/produit.

---

### JALON 1 — Fondations

#### Phase 0 · Mise en place — **5 j** — ✅ **PARTIE MOBILE LIVRÉE (31/07/2026)**

> **Livré** : réorganisation `assets/` → `design/`, arborescence `lib/`, identité
> `org.partageplus.app`, 18 dépendances + 5 dev, Plus Jakarta Sans embarquée,
> lints renforcés, **palette sombre complète** ([DESIGN_DARK.md](design/partage/DESIGN_DARK.md)),
> tokens de thème, flavors dev/prod, **contrat API gelé** ([API_CONTRACT.md](docs/API_CONTRACT.md)).
> Vérifié : `flutter analyze` propre, 4 tests au vert, APK `dev` construit.
>
> **Restant** : création du dépôt `partage-api`, projet Supabase, arbitrage du
> menu hamburger. Voir §14.

**Tâches**
- `[M]` Déplacer `assets/*` → `design/`, créer `assets/{fonts,images,icons}/`, déclarer dans `pubspec.yaml`.
- `[M]` Supprimer le code template ; créer l'arborescence de §5.
- `[M]` Changer `applicationId` + `namespace` en `org.partageplus.app` (`android/app/build.gradle.kts`).
- `[M]` Ajouter les dépendances (§D1-D10) : `flutter_riverpod`, `riverpod_annotation`, `go_router`, `dio`, `freezed_annotation`, `json_annotation`, `flutter_secure_storage`, `flutter_map`, `latlong2`, `geolocator`, `permission_handler`, `image_picker`, `flutter_image_compress`, `cached_network_image`, `share_plus`, `intl`, `connectivity_plus`, `shimmer` — et en dev : `build_runner`, `freezed`, `json_serializable`, `riverpod_generator`, `mocktail`.
- `[M]` Télécharger Plus Jakarta Sans (400/600/700/800), déclarer la famille dans `pubspec.yaml`.
- `[M]` `analysis_options.yaml` : ajouter `prefer_const_constructors`, `require_trailing_commas`, `avoid_print`.
- `[M]` Flavors `dev` / `prod` + `--dart-define` pour l'URL d'API.
- `[B]` Créer le dépôt backend séparé (`partage-api`), squelette Django + DRF + Simple JWT + django-filter + CORS.
- `[B]` Créer le projet Supabase (PostgreSQL + Storage), buckets `dons` et `avatars`, connecter Django.
- `[D]` **Produire la palette sombre complète (~40 tokens)** — voir §6.5. **Livrable bloquant** : rien ne peut être codé en Phase 1 sans elle.
- `[D]` Trancher : garder ou supprimer le menu hamburger d'Explorer ?
- `[M]` `[B]` **Figer le contrat API** (§8) et le publier dans les deux dépôts. Deux devs en parallèle ⇒ toute modification ultérieure se négocie à deux.

**Livrable** — `flutter analyze` sans erreur, `flutter run` affiche un écran vide thémé, backend qui répond `200` sur `/api/v1/health/`, palette sombre validée, contrat API gelé.

---

#### Phase 1 · Design system Flutter — **9 j** — ✅ **LIVRÉE (31/07/2026)**

> **Livré** : thèmes de composants complets pour les deux palettes, 14 composants
> partagés, navigation 4 onglets avec préservation d'état, galerie de validation
> (`/debug/design-system`, flavor `dev` uniquement).
> Vérifié : `flutter analyze` propre, **36 tests au vert**, APK `dev` construit.
>
> **`ImpactStatCard` volontairement non construite** — les statistiques d'impact
> sont reportées en v1.1 (§4).
>
> **Restant** : validation visuelle de la galerie contre les PNG par le designer,
> dans les deux thèmes. C'est le point de contrôle qui autorise la Phase 3.

**Tâches**
- `[M]` `app_colors.dart` : `ColorScheme` clair (§6.1) **et sombre** (§6.5) + couleurs de catégories déclinées dans les deux thèmes.
- `[M]` `app_typography.dart` : `TextTheme` (§6.2) — attention au `letterSpacing` en px.
- `[M]` `app_spacing.dart`, `app_radius.dart`, `app_elevation.dart` (§6.3). Les ombres doivent être adaptées au thème sombre (une ombre noire sur fond sombre est invisible : passer par une élévation tonale).
- `[M]` `app_theme.dart` : `ThemeData(useMaterial3: true)` × 2 (`lightTheme`, `darkTheme`) + `cardTheme`, `inputDecorationTheme` (style Soft-Well), `filledButtonTheme`, `chipTheme`, `navigationBarTheme`, `appBarTheme`.
- `[M]` `MaterialApp.router` avec `themeMode: ThemeMode.system` + surcharge manuelle persistée dans les réglages.
- `[M]` Les 15 widgets partagés de §6.4.
- `[M]` **Écran galerie interne** (`/debug/design-system`, actif en flavor `dev` uniquement) affichant tous les composants, **avec un interrupteur clair/sombre** — permet la validation visuelle contre les PNG sans backend.
- `[M]` `go_router` + `StatefulShellRoute.indexedStack` pour la nav 4 onglets (préserve l'état de chaque onglet).

**Critères d'acceptation**
- Comparaison côte à côte galerie ↔ `design/*/screen.png` : couleurs, rayons, espacements conformes.
- **Chaque composant validé dans les deux thèmes**, contraste AA vérifié dans les deux.
- Aucune valeur de couleur/taille codée en dur hors des fichiers `core/theme/`.
- Navigation entre les 4 onglets sans perte d'état de scroll.
- Bascule clair ⇄ sombre à chaud sans artefact ni rebuild visible.

---

### JALON 2 — Socle backend & authentification

#### Phase 2 · Backend : modèles, auth, dons — **7 j**

> Démarre **en parallèle des Phases 0-1** (le dev backend n'est pas bloqué par le design system).
> Le modèle `Evaluation` est défini en §7.1 mais **non implémenté en v1** (notation reportée).

**Tâches**
- `[B]` Modèles de §7.1 (hors `Evaluation`) + migrations + index.
- `[B]` Simple JWT : access 15 min, refresh 7 j avec rotation + blacklist.
- `[B]` Sérialiseurs + ViewSets pour `Utilisateur`, `Categorie`, `Don`.
- `[B]` **Filtre géographique** : bounding box (`lat ± Δ`, `lng ± Δ`) puis tri Haversine en SQL brut (§D5). Rayons proposés : 1, 5, 10, 20 km.
- `[B]` Recherche plein texte `pg_trgm` sur `titre` + `description`.
- `[B]` **Logique de floutage** : à la création d'un `Don`, générer `latitude_floue`/`longitude_floue` avec un décalage aléatoire déterministe ~300 m. Le sérialiseur ne renvoie les coordonnées exactes et `adresse_precise` que si l'appelant est le donateur ou un réservataire confirmé.
- `[B]` Upload d'images vers Supabase Storage + validation Pillow (type, taille max 10 Mo, redimensionnement serveur ≤ 1280 px).
- `[B]` Permissions : `IsOwnerOrReadOnly` sur les dons, throttling anti-spam sur la publication.
- `[B]` Fixtures : 3 catégories + 30 dons de démo géolocalisés.
- `[B]` Déploiement d'une instance de dev (Railway / Fly.io / Render — offre gratuite).

**Critères d'acceptation** — `GET /dons/?lat=45.75&lng=4.85&rayon_km=5` renvoie les dons triés par distance croissante ; un utilisateur anonyme ne peut pas obtenir l'adresse exacte d'un don.

---

#### Phase 3 · Auth mobile & couche réseau — **7 j**

**Écrans** : Splash · Onboarding (3 écrans, montrant les 3 catégories) · Inscription · Connexion · Mot de passe oublié · Édition du profil.

**Tâches**
- `[M]` `DioClient` : timeouts 10 s, `RetryInterceptor` (3 tentatives, backoff exponentiel, uniquement sur erreurs réseau/5xx).
- `[M]` `AuthInterceptor` : injection du Bearer, refresh automatique sur 401, file d'attente des requêtes concurrentes pendant le refresh, déconnexion propre si le refresh échoue.
- `[M]` `SessionRepository` + tokens en `flutter_secure_storage`.
- `[M]` `authProvider` (Riverpod) → redirection `go_router` : non authentifié ⇒ `/onboarding`.
- `[M]` Formulaires + validation FR (email, téléphone, mot de passe ≥ 8 caractères) avec messages sous les champs, style Soft-Well en erreur.
- `[M]` Mapping erreurs → messages utilisateur en français (`errors/failure_mapper.dart`) : jamais de trace technique à l'écran.
- `[M]` Photo de profil : `image_picker` + recadrage carré + compression + upload.

**Critères d'acceptation** — Inscription → session persistée après redémarrage de l'app ; couper le réseau pendant la connexion affiche « Connexion indisponible, vérifiez votre réseau » et un bouton Réessayer.

---

### JALON 3 — Découverte des dons

#### Phase 4 · Explorer — vue Liste — **6 j**

**Maquette** : [design/explorer_les_dons/screen.png](assets/explorer_les_dons/screen.png)

**Tâches**
- `[M]` `DonRepository` + `DonRemoteDataSource` + pagination.
- `[M]` Feed en `ListView.builder` avec pagination infinie (déclenchement à 80 % du scroll), `DonCardSkeleton` au premier chargement.
- `[M]` Barre de recherche (debounce 400 ms) + `SegmentedToggle` Carte/Liste animé.
- `[M]` **Bottom sheet Filtres** : catégories (chips multi-sélection), rayon (slider 1-20 km), tri (distance / plus récent / expire bientôt), bouton texte « Effacer les filtres ».
- `[M]` `cached_network_image` : placeholder `surfaceContainer`, fondu 200 ms, `memCacheWidth` calibré sur la taille d'affichage.
- `[M]` Pull-to-refresh + états vide / erreur / hors ligne.
- `[M]` Cache SQL : la dernière page reste consultable hors connexion, avec `OfflineBanner`.

**Critères d'acceptation** — 100 dons scrollés à ≥ 55 fps sur un appareil bas de gamme ; en mode avion, la liste s'affiche depuis le cache avec le bandeau hors ligne.

---

#### Phase 5 · Explorer — vue Carte — **6 j**

**Tâches**
- `[M]` `flutter_map` + tuiles OSM, `userAgentPackageName` renseigné, cache de tuiles disque (obligatoire par la politique OSM).
- `[M]` **Tuiles en mode sombre** : les tuiles OSM sont claires par nature et « brûleraient » l'écran en thème sombre. Appliquer une matrice d'inversion de couleurs sur la couche de tuiles (`ColorFiltered`) ou basculer sur un jeu de tuiles sombre. Valider la lisibilité des marqueurs par-dessus.
- `[M]` Géolocalisation `geolocator` : demande de permission avec écran d'explication **avant** la boîte système, gestion du refus (repli sur la ville du profil, jamais de blocage).
- `[M]` `DonMarker` par catégorie + animation de rebond décalée (§6.4).
- `[M]` **Clustering** des marqueurs (indispensable en zone dense).
- `[M]` Carte flottante en bas au tap sur un marqueur → navigation vers Détails.
- `[M]` Bouton « recentrer sur ma position » + rechargement des dons au déplacement de la carte (debounce).
- `[M]` FAB « + » vers Publier.

**Critères d'acceptation** — Carte fluide avec 200 marqueurs ; refuser la géolocalisation n'empêche pas d'utiliser l'app ; les tuiles déjà vues s'affichent hors ligne.

---

### JALON 4 — La boucle du don

#### Phase 6 · Détail & Réservation — **5 j**

**Maquette** : [design/d_tails_du_don/screen.png](assets/d_tails_du_don/screen.png)

**Tâches**
- `[M]` Écran Détails : image héro 1:1 avec chips catégorie + « Disponible » (pastille pulsante), carte titre en chevauchement (−24 px), distance + temps de trajet estimé, bloc donateur (avatar, nom, badge vérifié, « VOIR PROFIL »), description, mini-carte « Localisation approximative » avec cercle flou.
  ⏸️ **Sans la ligne de note** (« ★ 4.9 (12 dons) ») — reportée en v1.1. Laisser l'espace vertical libre sous le nom du donateur pour l'y réintégrer sans refonte.
- `[M]` Barre d'action fixe en bas : « Réserver ce don » avec les 3 états de la maquette (idle → spinner « Réservation… » → « Réservé ! »).
- `[M]` Bouton partager (`share_plus`) + deep link `partageplus://don/{id}` + `https://partageplus.org/don/{id}`.
- `[M]` **Bottom sheet de réservation** : message optionnel au donateur + proposition de créneau.
- `[M]` Écran Profil public du donateur (nom, photo, badge vérifié, ancienneté, dons publiés — sans note).
- `[M]` Écran de confirmation de réservation : coordonnées du donateur, adresse exacte, créneau, **code de retrait à 6 chiffres**.
- `[B]` Endpoints réservation : `reserver`, `confirmer`, `annuler`, `honorer` + transitions d'état verrouillées (un don `reserve` ne peut plus être réservé — transaction atomique contre la double réservation).

> ⏸️ **Reporté en v1.1** : endpoint `evaluation` et écran d'évaluation post-récupération (étoiles + commentaire). Prévoir néanmoins le point d'accroche dans le flux : après passage du don en `recupere`, l'app doit pouvoir déclencher un écran supplémentaire sans remaniement de la navigation.

**Critères d'acceptation** — Deux utilisateurs réservant simultanément : un seul réussit, l'autre reçoit « Ce don vient d'être réservé » ; les coordonnées exactes n'apparaissent qu'après confirmation du donateur.

---

#### Phase 7 · Publier un don — **6 j**

**Maquette** : [design/publier_un_don/screen.png](assets/publier_un_don/screen.png)

**Tâches**
- `[M]` Formulaire complet en champs Soft-Well : zone photo (bordure pointillée, « Ajouter une photo — PNG, JPG jusqu'à 10 Mo »), type de don (sélecteur), titre, description (4 lignes), quantité, date d'expiration (date picker FR), lieu + bouton « Ma position ».
- `[M]` Photo : appareil ou galerie, **compression avant upload** (≤ 1280 px, qualité 80, cible < 300 Ko), aperçu avec possibilité de retirer.
- `[M]` Géocodage : adresse saisie → coordonnées (Nominatim OSM, avec User-Agent conforme et limitation à 1 req/s) ou « Ma position » via GPS.
- `[M]` Validation temps réel + bouton désactivé tant que le formulaire est incomplet (visible dans la maquette : bouton grisé).
- `[M]` **Brouillon local** : sauvegarde automatique du formulaire, restauration si l'app est tuée — critique sur appareils bas de gamme.
- `[M]` **Upload résilient** : barre de progression, reprise possible, mise en file d'attente si hors ligne avec publication automatique au retour du réseau.
- `[M]` Micro-interactions de la maquette : champ focus = translation −2 px + ombre verte ; bouton submit = spinner → « Publié ! » (vert → orange) → écran de succès.
- `[M]` Lien « charte de partage communautaire ».

**Critères d'acceptation** — Publication complète en < 60 s sur 3G ; tuer l'app en cours de saisie et la relancer restaure le brouillon.

---

### JALON 5 — Compte & Alertes

#### Phase 8 · Compte & historique — **4 j**

**Maquette** : [design/mon_profil/screen.png](assets/mon_profil/screen.png)

**Tâches**
- `[M]` En-tête : avatar 128 px avec anneau `primary-fixed` + badge « vérifié », nom, « Membre depuis 2023 » (sans la note).
- `[M]` Onglets pilules horizontaux collants : Mes dons / Mes réservations / Historique.
- `[M]` Cartes de don avec `StatusBadge` ; état `RÉSERVÉ` = bordure gauche 4 px `secondaryContainer` + « Réservé par X » + « RDV à 18:30 » ; état `ARCHIVÉ` = opacité 70 % + image en niveaux de gris + « Réactiver › ».
- `[M]` États vides par onglet (voir maquette : icône panier + « Aucune réservation en cours » + CTA « Explorer les dons »).
- `[M]` Écran Réglages : édition du profil, préférences de notification, rayon d'alerte, **thème (système / clair / sombre)**, charte, à propos, aide, **suppression de compte** (exigence RGPD), déconnexion.

> ⏸️ **Reporté en v1.1** : grille d'impact 2 colonnes (« REPAS SAUVÉS », « CO2 ÉVITÉ ») et endpoint `/utilisateurs/moi/impact/`. Réserver la bande horizontale sous le nom (hauteur ≈ 88 px, grille 2 colonnes, gouttière 12 px) pour l'insérer en v1.1 sans décaler le reste de l'écran.

---

#### Phase 9 · Alertes & notifications — **5 j**

**Tâches**
- `[B]` Intégration Firebase Admin SDK, envoi FCM sur les 4 événements : nouveau don proche, réservation reçue/confirmée, rappel de récupération (J-2 h), annulation.
- `[B]` Tâche planifiée (cron/Celery beat) : expiration automatique des dons + rappels.
- `[B]` Ciblage « dons proches » : requête sur les utilisateurs dans le rayon d'alerte, avec anti-spam (max N notifications/jour/utilisateur).
- `[M]` `firebase_messaging` : permission (Android 13+ exige `POST_NOTIFICATIONS`), token envoyé à `/appareils/`, handlers foreground / background / terminated.
- `[M]` **Écran Alertes** (4ᵉ onglet) : liste des notifications, non lues surlignées, tap → écran cible, badge de compteur sur l'icône de nav.
- `[M]` Deep links depuis les notifications vers le don ou la réservation concernée.

**Critères d'acceptation** — Notification reçue app fermée, le tap ouvre directement le bon écran.

---

### JALON 6 — Durcissement

#### Phase 10 · Sécurité & modération — **4 j**

- `[M]` `[B]` Signalement d'un don / d'un utilisateur (bottom sheet motifs + description).
- `[B]` Interface d'administration Django : traitement des signalements, vérification des comptes, suspension.
- `[B]` Masquage automatique d'un don au-delà de N signalements.
- `[B]` Rate limiting DRF sur auth, publication, réservation, signalement.
- `[B]` Validation stricte serveur de tous les champs (ne jamais faire confiance au client).
- `[M]` Blocage des captures d'écran ? Non. Mais : pas de log de données personnelles en release, `flutter_secure_storage` uniquement pour les tokens.
- `[M]` `[B]` Conformité RGPD : charte, politique de confidentialité, export et suppression des données.

#### Phase 11 · Qualité, performance, tests — **7 j**

- `[M]` **Tests unitaires** : use cases, mappers, calcul Haversine, formatage distances/durées.
- `[M]` **Tests de widgets** : chaque composant du design system, états des cartes de don.
- `[M]` **Tests d'intégration** : parcours inscription → publication → réservation → récupération.
- `[B]` Tests API : permissions, floutage de localisation, concurrence sur la réservation.
- `[M]` Profilage DevTools : chasse aux rebuilds (`const`, `select`), taille des images en mémoire.
- `[M]` **Accessibilité** (public cible peu à l'aise avec le numérique) : cibles tactiles ≥ 48 dp, `Semantics` sur les icônes seules, contraste AA vérifié **dans les deux thèmes**, support de la mise à l'échelle du texte jusqu'à 200 % sans casse de mise en page.
- `[M]` **Passe de validation en mode sombre sur les 12 écrans** : contrastes, lisibilité des chips sur photo, carte, états vides, ombres (une ombre noire sur fond sombre est invisible — vérifier que la hiérarchie visuelle tient).
- `[M]` Budget de taille d'APK : cible < 25 Mo, vérifier avec `flutter build apk --analyze-size`.
- `[M]` CI GitHub Actions : `flutter analyze` + `flutter test` sur chaque PR.

#### Phase 12 · Release Android — **4 j**

- `[M]` Icône d'application + splash natif aux couleurs de la marque.
- `[M]` Keystore de release + `key.properties` (hors dépôt) + configuration de signature.
- `[M]` `flutter build appbundle --release`, minification/shrinking activés.
- `[M]` Test sur ≥ 3 appareils réels dont un bas de gamme (2 Go de RAM), Android 8 → 15.
- `[D]` Fiche Play Store : description, 6 captures, politique de confidentialité en ligne, Data Safety.
- `[M]` Piste de test interne → test fermé (20 testeurs) → production.
- `[B]` Backend en production + sauvegardes + supervision (Sentry gratuit).

---

## 10. Récapitulatif & planning

| Phase | Total | dont Mobile | dont Backend | Cumul |
|---|---:|---:|---:|---:|
| 0 · Mise en place *(+ palette sombre)* | 5 j | 4 j | 1 j | 5 j |
| 1 · Design system *(2 thèmes)* | 9 j | 9 j | — | 14 j |
| 2 · Backend socle | 7 j | — | 7 j | 21 j |
| 3 · Auth mobile | 7 j | 7 j | — | 28 j |
| 4 · Explorer Liste | 6 j | 6 j | — | 34 j |
| 5 · Explorer Carte | 6 j | 6 j | — | 40 j |
| 6 · Détail & Réservation | 5 j | 3 j | 2 j | 45 j |
| 7 · Publier un don | 6 j | 6 j | — | 51 j |
| 8 · Compte & historique | 4 j | 4 j | — | 55 j |
| 9 · Alertes & FCM | 5 j | 2 j | 3 j | 60 j |
| 10 · Sécurité & modération | 4 j | 1 j | 3 j | 64 j |
| 11 · Qualité & tests | 7 j | 5 j | 2 j | 71 j |
| 12 · Release | 4 j | 3 j | 1 j | 75 j |
| Aléas (~7 %) | 5 j | 5 j | — | **80 j** |
| **Total** | **80 j** | **≈ 61 j** | **≈ 19 j** | |

### Séquencement à 2 développeurs

La charge est très déséquilibrée : **61 j mobile contre 19 j backend**. Le dev backend dispose donc d'environ **40 j de marge** — le planning ne tient que s'il absorbe une partie du travail mobile.

```
Sem.  1    2    3    4    5    6    7    8    9    10
Mob.  [P0][===P1===][P3 ][P4 ][P5 ][P7 ][P11    ][P12]
Back. [P0][===P2======][P6 ][P9 ][P10][P11]
Back.           (renfort mobile) → [P8 ][P4/P5 en appui]
```

**Chemin critique** : Phase 0 (palette sombre + contrat API) → Phase 1 (design system) → tout le reste du mobile.

**Trois points de blocage à surveiller :**
1. **La palette sombre (Phase 0) bloque la Phase 1**, qui bloque tout le mobile. C'est le vrai démarrage du projet — à traiter en priorité absolue.
2. **La Phase 1 se parallélise mal** : le design system est un livrable cohérent unique, le découper entre deux personnes produit des incohérences. Une seule personne le construit ; l'autre fait le backend pendant ce temps.
3. **Le contrat API doit être figé en Phase 0.** Avec deux dépôts et deux personnes, un changement de nom de champ en Phase 6 coûte une demi-journée de synchronisation des deux côtés.

**Une fois la Phase 1 livrée, les Phases 4, 5, 7 et 8 sont largement indépendantes** et peuvent être réparties entre les deux personnes. C'est là que le dev backend prend du travail mobile.

**Développement mobile sans attendre le backend** : coder les Phases 4-8 contre un `FakeDonRepository` alimenté par des JSON locaux, conforme au contrat API figé. Fortement recommandé — sinon le mobile attend le backend en Phase 3 et le planning glisse d'emblée.

---

## 11. Backlog post-MVP

| Version | Contenu |
|---|---|
| **v1.1** | **Notation & réputation** (modèle `Evaluation`, écran d'évaluation post-récupération, note affichée sur Détails / Profil public / Compte) · **Statistiques d'impact** (barème CO2 + repas sauvés, grille sur l'écran Compte) — *les deux sont des reports actés du périmètre v1, à traiter en priorité* · Messagerie in-app (prévue dans DESIGN.md) · Favoris · Recherche sauvegardée avec alerte |
| **v1.2** | Portage iOS · Anglais · Notifications enrichies (image du don) |
| **v1.3** | Comptes « organisation » (associations, orphelinats, restaurants) avec dons récurrents et retrait groupé |
| **v2.0** | Points de collecte partagés · Gamification (badges, classement de quartier) · Tableau de bord d'impact collectif · PostGIS |

---

## 12. Risques

| Risque | Impact | Mitigation |
|---|---|---|
| Supabase Free Tier : pause après 7 j d'inactivité, 500 Mo de base, 1 Go de stockage | Élevé | Ping planifié ; compression agressive des images ; purge des photos des dons expirés > 30 j ; prévoir le seuil de migration. |
| Politique d'usage des tuiles OSM (usage lourd interdit) | Élevé | Cache disque obligatoire, User-Agent identifiant, debounce du rechargement. Si le trafic croît : basculer vers un fournisseur de tuiles ou héberger les siennes. |
| Nominatim limité à 1 req/s | Moyen | Debounce + cache des géocodages + repli sur la sélection manuelle sur carte. |
| Coordonnées exactes divulguées par erreur | **Critique** (sécurité des personnes) | Floutage **côté serveur** dans le sérialiseur, jamais côté client. Test API dédié. |
| Photos inappropriées | Élevé | Signalement + modération admin + masquage automatique au seuil. |
| Double réservation simultanée | Moyen | `select_for_update` + transition d'état atomique en base. |
| Appareils bas de gamme / réseau instable | Élevé | Budget APK < 25 Mo, images compressées, cache SQL, file d'attente d'upload, tests sur appareil réel 2 Go dès la Phase 4. |
| Périmètre élargi par les maquettes (§4) | Traité | ✅ Arbitré le 31/07/2026 (périmètre intermédiaire) et répercuté dans CLAUDE.md. |
| **Palette sombre absente** alors que le mode sombre est en périmètre v1 | Élevé | Livrable bloquant de la Phase 0 (§6.5). Tant qu'elle n'existe pas, la Phase 1 ne peut pas démarrer — et elle bloque tout le mobile. Ne pas la traiter « au fil de l'eau ». |
| Coût du mode sombre sous-estimé (tuiles OSM claires, ombres invisibles sur fond sombre, chips sur photo) | Moyen | Points identifiés en §6.5 et budgétés (Phases 1, 5, 11). Valider chaque écran dans les deux thèmes au fil de l'eau, pas en fin de projet. |
| Deux dépôts + deux développeurs : dérive du contrat API | Moyen | Contrat figé en Phase 0 et publié dans les deux dépôts. Toute modification se négocie à deux. Le mobile code contre un `FakeRepository` conforme au contrat, pas contre le backend réel. |
| Charge déséquilibrée (61 j mobile / 19 j backend) | Moyen | Le dev backend doit reprendre du travail mobile dès la Phase 4 (§10), sinon le planning glisse de ~4 semaines. |

---

## 13. Definition of Done (par écran)

- [ ] Conforme au PNG de référence (couleurs, espacements, rayons, typographie).
- [ ] **Validé en thème clair ET en thème sombre**, contraste AA dans les deux.
- [ ] Aucune couleur / taille codée en dur hors de `core/theme/`.
- [ ] États couverts : chargement (skeleton), vide, erreur, **hors ligne**, succès.
- [ ] Aucun appel API depuis un widget.
- [ ] Messages d'erreur en français, compréhensibles par un non-technicien.
- [ ] Cibles tactiles ≥ 48 dp, `Semantics` sur les icônes sans libellé.
- [ ] Lisible à 200 % de mise à l'échelle du texte.
- [ ] Test de widget pour les composants réutilisables, test unitaire pour la logique.
- [ ] `flutter analyze` sans avertissement.
- [ ] Validé sur un appareil physique bas de gamme.

---

## 14. État d'avancement

### ✅ Fait (31/07/2026)

| Livrable | Où |
|---|---|
| Arbitrages répercutés (périmètre, équipe, mode sombre, confidentialité) | [CLAUDE.md](CLAUDE.md) |
| **Palette sombre complète**, dérivée par HCT et contrôlée contre les tokens clairs | [design/partage/DESIGN_DARK.md](design/partage/DESIGN_DARK.md) |
| **Contrat API gelé** — 24 endpoints, enveloppes, codes d'erreur, règles de concurrence | [docs/API_CONTRACT.md](docs/API_CONTRACT.md) |
| Socle Flutter : arborescence, thèmes clair/sombre, tokens, flavors, config d'env | `lib/core/`, `env/` |
| Identité Android `org.partageplus.app` (+ suffixe `.dev`) | `android/app/build.gradle.kts` |
| Plus Jakarta Sans embarquée (4 graisses, ~516 Ko) | `assets/fonts/` |
| Maquettes sorties du bundle de l'APK | `assets/` → `design/` |

**Vérifications passées** : `flutter analyze` sans avertissement · 4 tests au vert ·
APK `dev` construit et manifeste conforme (`org.partageplus.app.dev`, permission
INTERNET présente) · chaîne `build_runner` + `freezed` + `json_serializable`
validée par un modèle de contrôle.

### ⏳ Restant sur la Phase 0

| # | Qui | Quoi |
|---|---|---|
| 1 | Backend | Créer le dépôt `partage-api` (Django + DRF + Simple JWT + django-filter + CORS) |
| 2 | Backend | Créer le projet Supabase, buckets `dons` et `avatars`, connecter Django |
| 3 | Produit | **Trancher le menu hamburger** d'Explorer : drawer, ou suppression pour cause de redondance avec l'onglet Compte ? Décision attendue avant la Phase 4. |
| 4 | Design | Validation visuelle de la palette sombre sur les 4 maquettes |

### Commandes

```bash
flutter analyze
flutter test
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

> `--flavor` est obligatoire : le projet définit deux flavors Android, Gradle ne
> peut pas choisir seul.

### Règle de séquencement à ne pas contourner

Ne pas attaquer d'écran métier avant que la galerie du design system (Phase 1)
soit validée visuellement contre les PNG, **dans les deux thèmes**. C'est le seul
moyen d'éviter de réajuster couleurs, ombres et espacements sur 12 écrans × 2
thèmes — soit environ une semaine de reprise.
