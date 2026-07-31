import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/categorie_don.dart';
import '../../../core/constants/statut_don.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../core/utils/formatage.dart';
import '../../../shared/widgets/boutons/partage_primary_button.dart';
import '../../../shared/widgets/boutons/partage_secondary_button.dart';
import '../../../shared/widgets/carte/don_marker.dart';
import '../../../shared/widgets/cartes/don_card.dart';
import '../../../shared/widgets/cartes/don_card_skeleton.dart';
import '../../../shared/widgets/cartes/don_list_tile.dart';
import '../../../shared/widgets/controles/segmented_toggle.dart';
import '../../../shared/widgets/indicateurs/category_chip.dart';
import '../../../shared/widgets/indicateurs/status_badge.dart';
import '../../../shared/widgets/saisie/soft_well_field.dart';
import '../../../shared/widgets/structure/empty_state.dart';
import '../../../shared/widgets/structure/offline_banner.dart';
import '../../../shared/widgets/structure/partage_app_bar.dart';

/// Galerie du design system — outil interne, absent des builds de production.
///
/// Elle sert à **valider visuellement les composants contre les PNG de
/// `design/`, dans les deux thèmes**, avant d'écrire le moindre écran métier.
/// C'est le seul moyen d'éviter de réajuster couleurs, ombres et espacements
/// sur douze écrans × deux thèmes en fin de projet.
///
/// Accessible via `/debug/design-system` en flavor `dev`.
class GalerieDesignSystem extends ConsumerWidget {
  const GalerieDesignSystem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final estSombre = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: PartageAppBar.retour(
        titre: 'Design system',
        actions: [
          BoutonBarre(
            icone: estSombre ? Icons.light_mode : Icons.dark_mode,
            onTap: () => ref
                .read(themeModeProvider.notifier)
                .basculer(theme.brightness),
            infobulle: estSombre ? 'Thème clair' : 'Thème sombre',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.safeMargin,
          AppSpacing.md,
          AppSpacing.safeMargin,
          AppSpacing.xl * 2,
        ),
        children: const [
          _SectionCouleurs(),
          _SectionTypographie(),
          _SectionBoutons(),
          _SectionSaisie(),
          _SectionIndicateurs(),
          _SectionCartes(),
          _SectionCarte(),
          _SectionEtats(),
          _SectionFormatage(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Structure de section
// ---------------------------------------------------------------------------

class _Section extends StatelessWidget {
  const _Section({required this.titre, required this.enfants, this.note});

  final String titre;
  final List<Widget> enfants;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Text(
          titre,
          style: AppTypography.headlineMd.copyWith(color: couleurs.primary),
        ),
        if (note != null) ...[
          const SizedBox(height: AppSpacing.base),
          Text(
            note!,
            style: AppTypography.bodySm.copyWith(
              color: couleurs.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        ...enfants,
        const SizedBox(height: AppSpacing.xs),
        Divider(color: couleurs.outlineVariant.withValues(alpha: 0.3)),
      ],
    );
  }
}

class _Etiquette extends StatelessWidget {
  const _Etiquette(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.md,
        bottom: AppSpacing.xs,
      ),
      child: Text(
        texte.toUpperCase(),
        style: AppTypography.labelCaps.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sections
// ---------------------------------------------------------------------------

class _SectionCouleurs extends StatelessWidget {
  const _SectionCouleurs();

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final categories = Theme.of(context).extension<CategoryColors>()!;

    return _Section(
      titre: 'Couleurs',
      note: 'Les couleurs de catégorie sont identiques dans les deux thèmes : '
          'ce sont des repères de marque, pas des surfaces tonales.',
      enfants: [
        const _Etiquette('Rôles principaux'),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            _Pastille('primary', c.primary, c.onPrimary),
            _Pastille('primaryContainer', c.primaryContainer, c.onPrimaryContainer),
            _Pastille('secondary', c.secondary, c.onSecondary),
            _Pastille('secondaryContainer', c.secondaryContainer, c.onSecondaryContainer),
            _Pastille('tertiary', c.tertiary, c.onTertiary),
            _Pastille('tertiaryContainer', c.tertiaryContainer, c.onTertiaryContainer),
            _Pastille('error', c.error, c.onError),
          ],
        ),
        const _Etiquette('Surfaces'),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            _Pastille('surface', c.surface, c.onSurface),
            _Pastille('containerLowest', c.surfaceContainerLowest, c.onSurface),
            _Pastille('containerLow', c.surfaceContainerLow, c.onSurface),
            _Pastille('container', c.surfaceContainer, c.onSurface),
            _Pastille('containerHigh', c.surfaceContainerHigh, c.onSurface),
            _Pastille('containerHighest', c.surfaceContainerHighest, c.onSurface),
            _Pastille('inverseSurface', c.inverseSurface, c.onInverseSurface),
          ],
        ),
        const _Etiquette('Catégories (invariantes)'),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            _Pastille('alimentation', categories.alimentationFond, categories.alimentationContenu),
            _Pastille('vêtements', categories.vetementsFond, categories.vetementsContenu),
            _Pastille('objets', categories.objetsFond, categories.objetsContenu),
          ],
        ),
      ],
    );
  }
}

class _Pastille extends StatelessWidget {
  const _Pastille(this.nom, this.fond, this.contenu);

  final String nom;
  final Color fond;
  final Color contenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 64,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: fond,
        borderRadius: AppRadius.smRadius,
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            nom,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelCaps.copyWith(color: contenu, fontSize: 10),
          ),
          Text(
            '#${(fond.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
            style: AppTypography.bodySm.copyWith(color: contenu, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _SectionTypographie extends StatelessWidget {
  const _SectionTypographie();

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    return _Section(
      titre: 'Typographie',
      note: 'Plus Jakarta Sans, embarquée. Jamais de texte de contenu sous 14 px.',
      enfants: [
        Text('display-lg · 32/40 · 700', style: AppTypography.displayLg.copyWith(color: c.onSurface)),
        const SizedBox(height: AppSpacing.xs),
        Text('headline-md · 24/32 · 600', style: AppTypography.headlineMd.copyWith(color: c.onSurface)),
        const SizedBox(height: AppSpacing.xs),
        Text('title-sm · 18/24 · 600', style: AppTypography.titleSm.copyWith(color: c.onSurface)),
        const SizedBox(height: AppSpacing.xs),
        Text('body-lg · 16/24 · 400', style: AppTypography.bodyLg.copyWith(color: c.onSurface)),
        const SizedBox(height: AppSpacing.xs),
        Text('body-sm · 14/20 · 400', style: AppTypography.bodySm.copyWith(color: c.onSurface)),
        const SizedBox(height: AppSpacing.xs),
        Text('LABEL-CAPS · 12/16 · 700', style: AppTypography.labelCaps.copyWith(color: c.onSurface)),
      ],
    );
  }
}

class _SectionBoutons extends StatefulWidget {
  const _SectionBoutons();

  @override
  State<_SectionBoutons> createState() => _SectionBoutonsState();
}

class _SectionBoutonsState extends State<_SectionBoutons> {
  EtatBoutonAction _etat = EtatBoutonAction.repos;

  Future<void> _simuler() async {
    setState(() => _etat = EtatBoutonAction.chargement);
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() => _etat = EtatBoutonAction.succes);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _etat = EtatBoutonAction.repos);
  }

  @override
  Widget build(BuildContext context) {
    return _Section(
      titre: 'Boutons',
      note: 'Appuyer sur le bouton principal joue la séquence complète : '
          'repos → chargement → succès.',
      enfants: [
        const _Etiquette('Principal — séquence des maquettes'),
        PartagePrimaryButton(
          libelle: 'Réserver ce don',
          icone: Icons.check_circle,
          libelleChargement: 'Réservation…',
          libelleSucces: 'Réservé !',
          etat: _etat,
          onPressed: _simuler,
        ),
        const _Etiquette('Principal — désactivé'),
        const PartagePrimaryButton(libelle: 'Publier le don'),
        const _Etiquette('Secondaire'),
        Row(
          children: [
            PartageSecondaryButton(libelle: 'Voir profil', onPressed: () {}),
            const SizedBox(width: AppSpacing.xs),
            const PartageSecondaryButton(libelle: 'Désactivé'),
          ],
        ),
      ],
    );
  }
}

class _SectionSaisie extends StatefulWidget {
  const _SectionSaisie();

  @override
  State<_SectionSaisie> createState() => _SectionSaisieState();
}

class _SectionSaisieState extends State<_SectionSaisie> {
  bool _carteActive = true;

  @override
  Widget build(BuildContext context) {
    return _Section(
      titre: 'Saisie et contrôles',
      note: 'Le champ « Soft-Well » se soulève de 2 px au focus, avec une ombre '
          'verte. Cliquez dedans pour l\'observer.',
      enfants: [
        const SoftWellField(
          libelle: 'Titre de l\'annonce',
          indication: 'Ex : Panier de légumes bio',
          icone: Icons.title,
        ),
        const SizedBox(height: AppSpacing.md),
        const SoftWellField(
          libelle: 'Description',
          indication: 'Décrivez votre don en quelques mots…',
          icone: Icons.description,
          lignes: 3,
        ),
        const SizedBox(height: AppSpacing.md),
        SoftWellField(
          libelle: 'Lieu de collecte',
          indication: 'Adresse ou ville',
          icone: Icons.location_on,
          suffixe: TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.my_location, size: 18),
            label: const Text('Ma position'),
          ),
        ),
        const _Etiquette('Bascule segmentée'),
        SegmentedToggle<bool>(
          valeur: _carteActive,
          onChange: (v) => setState(() => _carteActive = v),
          options: const [
            OptionSegment(valeur: true, libelle: 'Carte', icone: Icons.map),
            OptionSegment(valeur: false, libelle: 'Liste', icone: Icons.list),
          ],
        ),
      ],
    );
  }
}

class _SectionIndicateurs extends StatelessWidget {
  const _SectionIndicateurs();

  @override
  Widget build(BuildContext context) {
    return _Section(
      titre: 'Indicateurs',
      enfants: [
        const _Etiquette('Chips de catégorie'),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final categorie in CategorieDon.values)
              CategoryChip(categorie: categorie, avecIcone: true),
          ],
        ),
        const _Etiquette('Badges de statut'),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final statut in StatutDon.values) StatusBadge(statut: statut),
          ],
        ),
      ],
    );
  }
}

class _SectionCartes extends StatelessWidget {
  const _SectionCartes();

  @override
  Widget build(BuildContext context) {
    final maintenant = DateTime.now();

    return _Section(
      titre: 'Cartes de don',
      note: 'DonCard est prévue pour une grille à 2 colonnes (image 1:1). '
          'DonListTile sert aux listes en une colonne.',
      enfants: [
        const _Etiquette('DonCard — grille 2 colonnes'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DonCard(
                titre: 'Panier de légumes bio',
                categorie: CategorieDon.nourriture,
                distanceMetres: 500,
                dateExpiration: maintenant.add(const Duration(hours: 2)),
                onTap: () {},
              ),
            ),
            const SizedBox(width: AppSpacing.gutter),
            Expanded(
              child: DonCard(
                titre: 'Manteau d\'hiver taille M',
                categorie: CategorieDon.vetements,
                distanceMetres: 1200,
                dateExpiration: maintenant.add(const Duration(days: 3)),
                onTap: () {},
              ),
            ),
          ],
        ),
        const _Etiquette('DonCardSkeleton — chargement'),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: DonCardSkeleton()),
            SizedBox(width: AppSpacing.gutter),
            Expanded(child: DonCardSkeleton()),
          ],
        ),
        const _Etiquette('DonListTile — les trois états'),
        DonListTile(
          titre: 'Panier de fruits bio',
          sousTitre: 'À récupérer avant 19h',
          statut: StatutDon.disponible,
          iconeMeta: Icons.location_on,
          texteMeta: '350 m · Lyon 03',
          onTap: () {},
        ),
        const SizedBox(height: AppSpacing.sm),
        DonListTile(
          titre: 'Pains de campagne',
          sousTitre: 'Réservé par Marie L.',
          statut: StatutDon.reserve,
          iconeMeta: Icons.schedule,
          texteMeta: 'RDV à 18:30 aujourd\'hui',
          onTap: () {},
        ),
        const SizedBox(height: AppSpacing.sm),
        DonListTile(
          titre: 'Produits laitiers',
          sousTitre: 'Expire demain',
          statut: StatutDon.archive,
          action: TextButton(
            onPressed: () {},
            child: const Text('Réactiver ›'),
          ),
          onTap: () {},
        ),
      ],
    );
  }
}

class _SectionCarte extends StatelessWidget {
  const _SectionCarte();

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;

    return _Section(
      titre: 'Marqueurs de carte',
      note: 'La bordure blanche est volontairement invariante : les marqueurs '
          'se posent sur des tuiles cartographiques, pas sur une surface de '
          'l\'application.',
      enfants: [
        Container(
          height: 140,
          decoration: BoxDecoration(
            color: couleurs.surfaceDim,
            borderRadius: AppRadius.cardRadius,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              DonMarker(
                categorie: CategorieDon.nourriture,
                onTap: () {},
              ),
              DonMarker(
                categorie: CategorieDon.vetements,
                decalageAnimation: const Duration(milliseconds: 200),
                onTap: () {},
              ),
              DonMarker(
                categorie: CategorieDon.objets,
                decalageAnimation: const Duration(milliseconds: 400),
                selectionne: true,
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionEtats extends StatelessWidget {
  const _SectionEtats();

  @override
  Widget build(BuildContext context) {
    return _Section(
      titre: 'États',
      enfants: [
        const _Etiquette('Hors ligne'),
        ClipRRect(
          borderRadius: AppRadius.smRadius,
          child: OfflineBanner(
            dateDonnees: DateTime.now().subtract(const Duration(hours: 3)),
            onReessayer: () {},
          ),
        ),
        const _Etiquette('État vide'),
        SizedBox(
          height: 280,
          child: EmptyState(
            icone: Icons.shopping_basket_outlined,
            message: 'Aucune réservation en cours',
            detail: 'Les dons que vous réservez apparaîtront ici.',
            libelleAction: 'Explorer les dons',
            onAction: () {},
          ),
        ),
      ],
    );
  }
}

class _SectionFormatage extends StatelessWidget {
  const _SectionFormatage();

  @override
  Widget build(BuildContext context) {
    final maintenant = DateTime.now();
    final couleurs = Theme.of(context).colorScheme;

    final exemples = <String, String>{
      '350 m': Formatage.distance(347),
      '1,2 km': Formatage.distance(1234),
      '12 km': Formatage.distance(12040),
      '45 min': Formatage.tempsRestant(maintenant.add(const Duration(minutes: 45))),
      '2 h': Formatage.tempsRestant(maintenant.add(const Duration(hours: 2))),
      '3 j': Formatage.tempsRestant(maintenant.add(const Duration(days: 3))),
      'expiré': Formatage.tempsRestant(maintenant.subtract(const Duration(hours: 1))),
      'expire dans': Formatage.expireDans(maintenant.add(const Duration(hours: 2))),
    };

    return _Section(
      titre: 'Formatage français',
      note: 'Virgule décimale, espace avant l\'unité. Sous le kilomètre, la '
          'distance est arrondie à 50 m — afficher « 347 m » suggérerait une '
          'précision que la localisation floutée n\'a pas.',
      enfants: [
        for (final entree in exemples.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.base),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    entree.key,
                    style: AppTypography.bodySm.copyWith(
                      color: couleurs.onSurfaceVariant,
                    ),
                  ),
                ),
                Text(
                  entree.value,
                  style: AppTypography.bodyLg.copyWith(color: couleurs.onSurface),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
