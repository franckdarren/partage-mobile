import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../effets/echelle_au_tap.dart';

/// États successifs d'un bouton d'action principale.
enum EtatBoutonAction { repos, chargement, succes }

/// Bouton d'action principale — plein, pleine largeur.
///
/// Reproduit la séquence des maquettes : appui → libellé de chargement avec
/// indicateur tournant → libellé de succès sur fond distinct.
/// (« Réserver ce don » → « Réservation… » → « Réservé ! »)
///
/// Le bouton est **désactivé pendant le chargement et le succès** : sans cela,
/// un double appui sur une connexion lente déclenche deux réservations.
class PartagePrimaryButton extends StatelessWidget {
  const PartagePrimaryButton({
    required this.libelle,
    this.onPressed,
    this.icone,
    this.libelleChargement,
    this.libelleSucces,
    this.iconeSucces = Icons.check_circle,
    this.etat = EtatBoutonAction.repos,
    this.pleineLargeur = true,
    super.key,
  });

  final String libelle;
  final VoidCallback? onPressed;
  final IconData? icone;

  /// Libellé affiché pendant [EtatBoutonAction.chargement].
  final String? libelleChargement;

  /// Libellé affiché pendant [EtatBoutonAction.succes].
  final String? libelleSucces;

  final IconData iconeSucces;
  final EtatBoutonAction etat;
  final bool pleineLargeur;

  bool get _occupe => etat != EtatBoutonAction.repos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final couleurs = theme.colorScheme;
    final enSucces = etat == EtatBoutonAction.succes;

    final fond = enSucces ? couleurs.primaryContainer : couleurs.primary;
    final contenu = enSucces ? couleurs.onPrimaryContainer : couleurs.onPrimary;
    final actif = onPressed != null && !_occupe;

    final bouton = Semantics(
      button: true,
      enabled: actif,
      label: _libelleCourant,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        height: 56,
        width: pleineLargeur ? double.infinity : null,
        decoration: BoxDecoration(
          color: actif || _occupe ? fond : couleurs.onSurface.withValues(alpha: 0.12),
          borderRadius: AppRadius.buttonRadius,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: pleineLargeur ? MainAxisSize.max : MainAxisSize.min,
          children: [
            _prefixe(contenu, couleurs),
            if (_prefixeVisible) const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                _libelleCourant,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleSm.copyWith(
                  color: actif || _occupe
                      ? contenu
                      : couleurs.onSurface.withValues(alpha: 0.38),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return EchelleAuTap(
      onTap: actif ? onPressed : null,
      child: bouton,
    );
  }

  String get _libelleCourant => switch (etat) {
    EtatBoutonAction.repos => libelle,
    EtatBoutonAction.chargement => libelleChargement ?? libelle,
    EtatBoutonAction.succes => libelleSucces ?? libelle,
  };

  bool get _prefixeVisible => switch (etat) {
    EtatBoutonAction.repos => icone != null,
    _ => true,
  };

  Widget _prefixe(Color contenu, ColorScheme couleurs) {
    return switch (etat) {
      EtatBoutonAction.chargement => SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: contenu,
        ),
      ),
      EtatBoutonAction.succes => Icon(iconeSucces, color: contenu, size: 22),
      EtatBoutonAction.repos =>
        icone == null
            ? const SizedBox.shrink()
            : Icon(icone, color: contenu, size: 22),
    };
  }
}
