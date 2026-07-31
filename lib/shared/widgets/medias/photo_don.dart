import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Photo d'un don, avec cache disque et replis.
///
/// Centralise trois exigences de CLAUDE.md § Performance :
/// - mise en cache (`cached_network_image`) ;
/// - `memCacheWidth` calibré sur la taille d'affichage réelle, pour éviter de
///   décoder une image de 1280 px dans une vignette de 80 px ;
/// - repli propre quand l'URL est absente ou le chargement échoue — un don
///   sans photo doit rester consultable.
class PhotoDon extends StatelessWidget {
  const PhotoDon({
    required this.url,
    required this.largeurAffichee,
    this.hauteurAffichee,
    this.fit = BoxFit.cover,
    this.enNiveauxDeGris = false,
    super.key,
  });

  final String? url;

  /// Largeur de rendu en pixels logiques. Sert à calibrer le décodage.
  final double largeurAffichee;

  final double? hauteurAffichee;
  final BoxFit fit;

  /// Estompe la photo — utilisé pour les dons archivés ou expirés
  /// (cf. `design/mon_profil/screen.png`).
  final bool enNiveauxDeGris;

  @override
  Widget build(BuildContext context) {
    final couleurs = Theme.of(context).colorScheme;
    final ratioPixels = MediaQuery.devicePixelRatioOf(context);
    final largeurCache = (largeurAffichee * ratioPixels).round();

    Widget image;
    if (url == null || url!.isEmpty) {
      image = _Repli(couleurs: couleurs);
    } else {
      image = CachedNetworkImage(
        imageUrl: url!,
        fit: fit,
        width: double.infinity,
        height: hauteurAffichee,
        memCacheWidth: largeurCache,
        fadeInDuration: const Duration(milliseconds: 200),
        placeholder: (context, _) => ColoredBox(
          color: couleurs.surfaceContainer,
          child: const SizedBox.expand(),
        ),
        errorWidget: (context, url, erreur) => _Repli(couleurs: couleurs),
      );
    }

    if (!enNiveauxDeGris) return image;

    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0, 0, 0, 1, 0, //
      ]),
      child: image,
    );
  }
}

class _Repli extends StatelessWidget {
  const _Repli({required this.couleurs});

  final ColorScheme couleurs;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: couleurs.surfaceContainer,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: couleurs.outlineVariant,
          size: 28,
        ),
      ),
    );
  }
}
