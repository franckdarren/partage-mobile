import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/categorie_don.dart';
import '../../../core/theme/app_colors.dart';

/// Marqueur de don posé sur la carte.
///
/// Pastille ronde à bordure blanche épaisse, prolongée d'une petite tige :
/// c'est la forme en goutte des maquettes. La couleur encode la catégorie.
///
/// La bordure reste **blanche dans les deux thèmes** : le marqueur se pose sur
/// des tuiles cartographiques, pas sur une surface de l'application, et doit
/// se détacher quel que soit le fond.
class DonMarker extends StatefulWidget {
  const DonMarker({
    required this.categorie,
    this.selectionne = false,
    this.anime = true,
    this.decalageAnimation = Duration.zero,
    this.onTap,
    super.key,
  });

  final CategorieDon categorie;

  /// Agrandit le marqueur et le fait passer au premier plan.
  final bool selectionne;

  /// Rebond continu. À couper pour les captures et les tests.
  final bool anime;

  /// Décale le départ du rebond, pour éviter que tous les marqueurs
  /// n'ondulent à l'unisson.
  final Duration decalageAnimation;

  final VoidCallback? onTap;

  @override
  State<DonMarker> createState() => _DonMarkerState();
}

class _DonMarkerState extends State<DonMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controleur;
  late final Animation<double> _rebond;

  @override
  void initState() {
    super.initState();
    _controleur = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _rebond = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(0), weight: 40),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: -5).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -5, end: 0).chain(
          CurveTween(curve: Curves.easeIn),
        ),
        weight: 40,
      ),
    ]).animate(_controleur);

    if (widget.anime) unawaited(_demarrer());
  }

  Future<void> _demarrer() async {
    await Future<void>.delayed(widget.decalageAnimation);
    if (mounted) unawaited(_controleur.repeat());
  }

  @override
  void didUpdateWidget(DonMarker ancien) {
    super.didUpdateWidget(ancien);
    if (widget.anime != ancien.anime) {
      if (widget.anime) {
        unawaited(_controleur.repeat());
      } else {
        _controleur.stop();
      }
    }
  }

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final couleursCategories = Theme.of(context).extension<CategoryColors>()!;
    final fond = widget.categorie.fond(couleursCategories);
    final contenu = widget.categorie.contenu(couleursCategories);
    final taille = widget.selectionne ? 52.0 : 44.0;

    return Semantics(
      button: widget.onTap != null,
      label: 'Don — ${widget.categorie.libelle}',
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _rebond,
          builder: (context, enfant) => Transform.translate(
            offset: Offset(0, _rebond.value),
            child: enfant,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: taille,
                height: taille,
                decoration: BoxDecoration(
                  color: fond,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  widget.categorie.icone,
                  color: contenu,
                  size: widget.selectionne ? 24 : 20,
                ),
              ),
              // Tige reliant la pastille au point exact.
              Container(width: 4, height: 8, color: fond),
            ],
          ),
        ),
      ),
    );
  }
}
