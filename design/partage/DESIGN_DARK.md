---
name: Partage+ — Palette sombre
derived-from: DESIGN.md
method: Material 3 HCT (material_color_utilities 0.13.0)
date: 2026-07-31
colors:
  primary: '#95d4b2'
  on-primary: '#003824'
  primary-container: '#0d5137'
  on-primary-container: '#b0f1cd'
  primary-fixed: '#b0f1cd'
  primary-fixed-dim: '#95d4b2'
  on-primary-fixed: '#002113'
  on-primary-fixed-variant: '#0d5137'
  inverse-primary: '#2c694e'
  secondary: '#ffb781'
  on-secondary: '#4e2500'
  secondary-container: '#703800'
  on-secondary-container: '#ffdcc4'
  secondary-fixed: '#ffdcc4'
  secondary-fixed-dim: '#ffb781'
  on-secondary-fixed: '#301400'
  on-secondary-fixed-variant: '#703800'
  tertiary: '#e3c376'
  on-tertiary: '#3e2e00'
  tertiary-container: '#5a4400'
  on-tertiary-container: '#ffdf96'
  tertiary-fixed: '#ffdf96'
  tertiary-fixed-dim: '#e3c376'
  on-tertiary-fixed: '#251a00'
  on-tertiary-fixed-variant: '#5a4400'
  error: '#ffb4ab'
  on-error: '#690004'
  error-container: '#930009'
  on-error-container: '#ffdad5'
  surface: '#00161e'
  on-surface: '#c8e7f6'
  surface-dim: '#00161e'
  surface-bright: '#1f3d48'
  surface-container-lowest: '#001017'
  surface-container-low: '#001f29'
  surface-container: '#01232e'
  surface-container-high: '#0d2e39'
  surface-container-highest: '#1a3944'
  on-surface-variant: '#bfc9c2'
  outline: '#8a938c'
  outline-variant: '#404943'
  inverse-surface: '#c8e7f6'
  inverse-on-surface: '#15343f'
  surface-tint: '#95d4b2'
  scrim: '#000000'
  shadow: '#000000'
---

# Palette sombre — Partage+

Livrable de la Phase 0. `DESIGN.md` ne définissait qu'une palette claire ; les
classes `dark:` présentes dans les maquettes HTML réutilisaient des tokens
clairs et ne constituaient pas un thème sombre exploitable.

Implémentée dans [`lib/core/theme/app_colors.dart`](../../lib/core/theme/app_colors.dart).

## Méthode

La palette est **dérivée**, pas inventée. Les rampes tonales Material 3 ont été
générées avec `material_color_utilities` (le moteur HCT qu'utilise aussi le
Material Theme Builder), à partir des couleurs sources de la palette claire.

### Contrôle de validité

Avant de composer le thème sombre, les rampes ont été vérifiées contre les
tokens clairs déjà validés. Elles les reproduisent au hex près :

| Rampe | Tone | Généré | Token clair attendu | |
|---|---|---|---|---|
| Primary | 10 | `#002113` | `#002114` on-primary-fixed | ✅ |
| Primary | 30 | `#0d5137` | `#0e5138` on-primary-fixed-variant | ✅ |
| Primary | 80 | `#95d4b2` | `#95d4b3` inverse-primary | ✅ |
| Primary | 90 | `#b0f1cd` | `#b1f0ce` primary-fixed | ✅ |
| Neutre | 10 | `#001f29` | `#001f29` on-surface | ✅ exact |
| Neutre | 98 | `#f3faff` | `#f3faff` surface | ✅ exact |
| Neutre-var | 30 | `#404943` | `#404943` on-surface-variant | ✅ exact |
| Neutre-var | 80 | `#bfc9c2` | `#bfc9c1` outline-variant | ✅ |

**Paramètres des rampes neutres** (déduits par calibrage) :
- Neutre : teinte **225,2** / chroma **20** — un bleu, pas un gris. C'est ce qui
  donne au fond clair `#f3faff` sa teinte « papier bleuté ».
- Neutre-variante : teinte **166,9** / chroma **8** — un vert. Les bordures et
  le texte secondaire tirent vers le vert quand les surfaces tirent vers le
  bleu. Ce contraste de teintes est une signature du design, à préserver.

### Écart identifié dans la palette claire

Le tone 40 de la rampe primaire vaut `#2c694e`, ce qui correspond exactement au
token `surface-tint` — alors que `primary` vaut `#0f5238`. En Material 3,
`surfaceTint` est par définition égal à `primary`.

**Conclusion** : la palette claire a bien été générée par Material 3, puis
`primary` a été **forcé manuellement** à une valeur plus foncée et plus saturée,
pour gagner du contraste sur fond blanc. C'est un choix délibéré, conservé tel
quel. Le thème sombre n'a pas besoin de cet ajustement : sur fond sombre, le
tone 80 standard (`#95d4b2`) offre déjà un contraste largement supérieur à AA.

## Couleurs de catégorie — identiques dans les deux thèmes

Les maquettes utilisent trois codes couleur pour les marqueurs de carte et les
chips de catégorie, avec des directions volontairement différentes :

| Catégorie | Fond | Contenu | Direction |
|---|---|---|---|
| Alimentation | `#2d6a4f` vert foncé | `#a8e7c5` vert clair | inversée / M3 |
| Vêtements | `#ffab69` orange clair | `#783d01` brun foncé | standard M3 |
| Objets & Matériel | `#775b06` olive | `#fcd579` jaune clair | inversée / M3 |

Vérifié sur les captures : marqueur alimentation = pastille verte foncée à
fourchette claire, vêtements = pastille orange claire à t-shirt foncé, objets =
pastille olive à icône jaune.

**Ces six couleurs ne changent pas entre les thèmes.** Elles fonctionnent comme
un code couleur de marque, au même titre qu'un logo : un marqueur
« alimentation » doit rester le même vert en clair comme en sombre, sinon
l'utilisateur perd son repère visuel sur la carte.

Elles sont donc exposées via l'extension de thème `CategoryColors`, **et non**
par les rôles `primaryContainer` / `secondaryContainer` / `tertiaryContainer`.
Ces derniers suivent la dérivation Material 3 normale, afin que les composants
Material standard (`FilledButton.tonal`, indicateur de `NavigationBar`,
`Chip`…) restent corrects dans chaque thème.

```dart
final categories = Theme.of(context).extension<CategoryColors>()!;
Container(color: categories.alimentationFond);
```

## Points de vigilance pour l'implémentation

### Ombres
Les élévations de `DESIGN.md` reposent sur des ombres noires translucides
(`rgba(0,0,0,0.04)`). **Sur fond sombre, une ombre noire est invisible.** En
thème sombre, la hiérarchie doit passer par l'**élévation tonale** : utiliser
les paliers `surfaceContainerLowest` → `surfaceContainerHighest` plutôt qu'une
ombre. Les cartes de dons doivent rester distinctes du fond sans ombre portée.

### Tuiles OpenStreetMap
Les tuiles OSM sont claires par nature et brûleraient l'écran en thème sombre.
Prévoir en Phase 5 une matrice d'inversion (`ColorFiltered`) sur la couche de
tuiles, ou un jeu de tuiles sombre. Revalider la lisibilité des marqueurs par
dessus après filtrage.

### Photos de dons
Les photos ne s'assombrissent pas avec le thème. Vérifier le contraste des
chips superposées à l'image héro de l'écran Détails, et prévoir un dégradé de
protection si nécessaire.

### Champs « Soft-Well »
`DESIGN.md` spécifie un fond `#F4F4F2` (gris très clair) au repos. En thème
sombre, utiliser `surfaceContainerHigh` (`#0d2e39`). La bordure de focus reste
`primary`, qui devient `#95d4b2`.

## Reste à faire

- [ ] Validation visuelle par le designer sur les 4 maquettes converties en sombre.
- [ ] Contrôle de contraste AA automatisé sur les paires (Phase 11).
- [ ] Décider du traitement des tuiles OSM sombres (Phase 5).
