# Contrat API — Partage+ v1

> **Statut : GELÉ** — 31 juillet 2026, fin de Phase 0.
>
> Ce document est la référence partagée entre les deux dépôts (`partage`
> pour Flutter, `partage-api` pour Django REST Framework), développés en
> parallèle par deux personnes.
>
> **Toute modification se négocie à deux et se répercute dans les deux
> dépôts le jour même.** Un renommage de champ décidé unilatéralement en
> cours de route coûte une demi-journée de synchronisation de chaque côté.

Base : `/api/v1/`

---

## 1. Conventions générales

| Sujet | Règle |
|---|---|
| Nommage JSON | `snake_case` (aligné sur DRF) |
| Dates | ISO 8601 **UTC** — `2026-07-31T14:30:00Z` |
| Coordonnées | `decimal`, 6 décimales |
| Pagination | `PageNumberPagination`, `page_size = 20` |
| Authentification | `Authorization: Bearer <access>` |
| Langue | Messages d'erreur en **français** — ils sont affichés tels quels |

### Enveloppe de pagination

```json
{
  "count": 137,
  "next": "https://api.partageplus.org/api/v1/dons/?page=3",
  "previous": "https://api.partageplus.org/api/v1/dons/?page=1",
  "results": []
}
```

### Enveloppe d'erreur

Uniforme sur **toutes** les erreurs 4xx/5xx :

```json
{
  "code": "don_deja_reserve",
  "message": "Ce don vient d'être réservé par quelqu'un d'autre.",
  "champs": {
    "date_expiration": ["La date doit être postérieure à aujourd'hui."]
  }
}
```

`champs` est absent si l'erreur n'est pas liée à la validation d'un formulaire.

### Codes d'erreur normalisés

| Code | HTTP | Sens |
|---|---|---|
| `identifiants_invalides` | 401 | Email ou mot de passe incorrect |
| `token_expire` | 401 | Déclenche le refresh côté client |
| `permission_refusee` | 403 | L'utilisateur n'est pas propriétaire |
| `introuvable` | 404 | Ressource inexistante ou masquée |
| `don_deja_reserve` | 409 | Course entre deux réservations |
| `don_expire` | 409 | La date d'expiration est dépassée |
| `validation` | 400 | Voir `champs` |
| `trop_de_requetes` | 429 | Rate limiting |

---

## 2. Authentification

| Méthode | Endpoint | Corps | Réponse |
|---|---|---|---|
| `POST` | `/auth/inscription/` | `nom`, `email`, `mot_de_passe`, `telephone?` | `{access, refresh, utilisateur}` |
| `POST` | `/auth/connexion/` | `email`, `mot_de_passe` | `{access, refresh, utilisateur}` |
| `POST` | `/auth/refresh/` | `refresh` | `{access, refresh}` |
| `POST` | `/auth/deconnexion/` | `refresh` | `204` — blackliste le refresh |
| `POST` | `/auth/mot-de-passe/reset/` | `email` | `204` (toujours, même si l'email est inconnu) |

**Durées** : `access` 15 min, `refresh` 7 j avec rotation et blacklist.

> Le reset renvoie systématiquement `204`, même pour un email inconnu :
> répondre `404` permettrait d'énumérer les comptes existants.

---

## 3. Utilisateurs

| Méthode | Endpoint | Rôle |
|---|---|---|
| `GET` `PATCH` | `/utilisateurs/moi/` | Profil privé complet |
| `DELETE` | `/utilisateurs/moi/` | Suppression de compte (RGPD) |
| `GET` | `/utilisateurs/{id}/` | Profil **public** |
| ⏸️ `GET` | `/utilisateurs/moi/impact/` | **v1.1** — statistiques d'impact |

### Profil public — champs exposés

```json
{
  "id": 42,
  "nom": "Marie D.",
  "photo_url": "https://…/avatars/42.jpg",
  "est_verifie": true,
  "nombre_dons": 12,
  "date_inscription": "2023-04-11T00:00:00Z",
  "ville": "Lyon"
}
```

⚠️ Le profil public **ne contient jamais** `email`, `telephone`, `latitude`,
`longitude` ni `adresse_precise`. Les coordonnées de contact ne sont révélées
que par l'endpoint de réservation confirmée (§5).

`note_moyenne` sera ajouté en v1.1 avec le système d'évaluation.

---

## 4. Dons

| Méthode | Endpoint | Rôle |
|---|---|---|
| `GET` | `/dons/` | Liste paginée, filtrée, triée |
| `POST` | `/dons/` | Publication (`multipart/form-data`) |
| `GET` | `/dons/{id}/` | Détail |
| `PATCH` `DELETE` | `/dons/{id}/` | Propriétaire uniquement |
| `POST` | `/dons/{id}/archiver/` | Passe en `archive` |
| `POST` | `/dons/{id}/reactiver/` | Repasse en `disponible` |
| `POST` | `/dons/{id}/reserver/` | Crée une réservation |
| `GET` | `/categories/` | Les 3 catégories (cacheable longtemps) |

### Paramètres de `GET /dons/`

| Paramètre | Type | Défaut | Note |
|---|---|---|---|
| `lat` `lng` | decimal | — | Position de référence pour la distance |
| `rayon_km` | int | 10 | Valeurs proposées : 1, 5, 10, 20 |
| `categorie` | string | — | `nourriture`, `vetements`, `objets` — répétable |
| `q` | string | — | Recherche plein texte titre + description |
| `statut` | string | `disponible` | — |
| `tri` | string | `distance` | `distance`, `recent`, `expire_bientot` |
| `page` | int | 1 | — |

### Représentation d'un don

```json
{
  "id": 128,
  "titre": "Sac de vêtements mixtes (Taille M)",
  "description": "Bonjour les voisins ! …",
  "categorie": "vetements",
  "quantite": "1 sac",
  "photo_url": "https://…/dons/128.jpg",
  "latitude": 45.7712,
  "longitude": 4.8320,
  "ville": "Lyon",
  "adresse_precise": null,
  "distance_m": 1200,
  "date_publication": "2026-07-30T09:12:00Z",
  "date_expiration": "2026-08-02T18:00:00Z",
  "statut": "disponible",
  "donateur": { }
}
```

`distance_m` n'est calculé que si `lat` et `lng` sont fournis, sinon `null`.

### ⚠️ Confidentialité de la localisation — règle critique

`latitude` / `longitude` renvoient les **coordonnées floutées** (décalage
aléatoire déterministe d'environ 300 m) et `adresse_precise` vaut `null`,
**sauf** si l'appelant est :
- le **donateur** du don, ou
- un **bénéficiaire dont la réservation est confirmée**.

Le floutage est appliqué **dans le sérialiseur DRF**, jamais côté client.

> Un floutage purement visuel dans Flutter serait contourné par une simple
> inspection de la réponse HTTP et exposerait le domicile de particuliers.
> Ce point doit être couvert par un test API dédié.

### Statuts

`disponible` → `reserve` → `recupere`
`disponible` → `expire` (automatique, tâche planifiée)
`disponible` | `expire` → `archive` → `disponible` (réactivation)

---

## 5. Réservations

| Méthode | Endpoint | Rôle |
|---|---|---|
| `GET` | `/reservations/` | `?role=donateur\|beneficiaire` |
| `GET` | `/reservations/{id}/` | Détail |
| `POST` | `/reservations/{id}/confirmer/` | **Donateur** — fixe le créneau |
| `POST` | `/reservations/{id}/annuler/` | Les deux parties |
| `POST` | `/reservations/{id}/honorer/` | Valide par `code_retrait` |
| ⏸️ `POST` | `/reservations/{id}/evaluation/` | **v1.1** |

### Cycle de vie

```
en_attente ──confirmer──> confirmee ──honorer──> honoree
     │                        │
   annuler                 annuler
     ↓                        ↓
  annulee                  annulee
```

### Après confirmation

La réponse de `/reservations/{id}/` inclut alors les informations de contact,
et seulement à ce moment :

```json
{
  "id": 77,
  "statut": "confirmee",
  "creneau_rdv": "2026-07-31T18:30:00Z",
  "code_retrait": "483920",
  "don": {
    "adresse_precise": "12 rue des Capucins, 69001 Lyon",
    "latitude": 45.77118,
    "longitude": 4.83204
  },
  "contact": {
    "nom": "Marie D.",
    "telephone": "+33 6 12 34 56 78"
  }
}
```

### Concurrence

`POST /dons/{id}/reserver/` doit s'exécuter dans une transaction avec
`select_for_update` sur le don. Si le don n'est plus `disponible`, répondre
`409 don_deja_reserve`. Deux clients simultanés : un seul réussit.

---

## 6. Notifications

| Méthode | Endpoint | Rôle |
|---|---|---|
| `GET` | `/notifications/` | Centre d'alertes paginé |
| `POST` | `/notifications/{id}/lue/` | Marquer lue |
| `POST` | `/notifications/tout-lu/` | Tout marquer lu |
| `POST` | `/appareils/` | Enregistrer un token FCM |
| `DELETE` | `/appareils/{token}/` | Désenregistrer (déconnexion) |

### Types de notification

`nouveau_don_proche` · `reservation_recue` · `reservation_confirmee` ·
`rappel_recuperation` · `reservation_annulee`

Chaque notification porte `don_id` ou `reservation_id` pour permettre au
deep link d'ouvrir directement le bon écran.

**Anti-spam** : maximum 5 notifications `nouveau_don_proche` par utilisateur
et par jour.

---

## 7. Modération

| Méthode | Endpoint | Rôle |
|---|---|---|
| `POST` | `/signalements/` | `don?`, `utilisateur?`, `motif`, `description` |

Motifs : `contenu_inapproprie`, `arnaque`, `deja_recupere`, `spam`, `autre`.

Au-delà de 3 signalements distincts, le don est automatiquement masqué de
`GET /dons/` en attendant traitement par un administrateur.

---

## 8. Limitation de débit

| Endpoint | Limite |
|---|---|
| `/auth/connexion/` | 5 / min / IP |
| `/auth/inscription/` | 3 / heure / IP |
| `/dons/` `POST` | 10 / jour / utilisateur |
| `/dons/{id}/reserver/` | 20 / jour / utilisateur |
| `/signalements/` | 10 / jour / utilisateur |

---

## 9. Journal des modifications

| Date | Modification | Validé par |
|---|---|---|
| 2026-07-31 | Gel initial du contrat, fin de Phase 0 | — |
