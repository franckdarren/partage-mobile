import 'package:flutter/material.dart';

/// Rétrécit légèrement son contenu pendant l'appui.
///
/// Les maquettes appliquent ce retour tactile à presque tous les éléments
/// interactifs (`active:scale-95`, `active:scale-[0.98]`). Il est factorisé
/// ici plutôt que réécrit dans chaque composant.
///
/// Sur un appareil bas de gamme, ce retour immédiat compte : il confirme
/// l'appui avant même que l'écran suivant ait commencé à se charger.
class EchelleAuTap extends StatefulWidget {
  const EchelleAuTap({
    required this.child,
    this.onTap,
    this.echelle = 0.98,
    this.duree = const Duration(milliseconds: 120),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Facteur appliqué pendant l'appui. 0.95 pour les petites cibles,
  /// 0.98 pour les grandes surfaces (cartes, boutons pleine largeur).
  final double echelle;

  final Duration duree;

  @override
  State<EchelleAuTap> createState() => _EchelleAuTapState();
}

class _EchelleAuTapState extends State<EchelleAuTap> {
  bool _enfonce = false;

  void _definirEnfonce(bool valeur) {
    if (_enfonce == valeur) return;
    setState(() => _enfonce = valeur);
  }

  @override
  Widget build(BuildContext context) {
    final actif = widget.onTap != null;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: actif ? (_) => _definirEnfonce(true) : null,
      onTapUp: actif ? (_) => _definirEnfonce(false) : null,
      onTapCancel: actif ? () => _definirEnfonce(false) : null,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _enfonce ? widget.echelle : 1,
        duration: widget.duree,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
