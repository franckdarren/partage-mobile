import 'package:flutter/material.dart';

/// Cycle de vie d'un don.
///
/// ```
/// disponible ──réserver──> reserve ──honorer──> recupere
///      │
///      ├──(tâche planifiée)──> expire
///      └──archiver──> archive ──réactiver──> disponible
/// ```
///
/// [code] est la valeur échangée avec l'API (cf. `docs/API_CONTRACT.md`).
enum StatutDon {
  disponible(code: 'disponible', libelle: 'DISPONIBLE'),
  reserve(code: 'reserve', libelle: 'RÉSERVÉ'),
  recupere(code: 'recupere', libelle: 'RÉCUPÉRÉ'),
  expire(code: 'expire', libelle: 'EXPIRÉ'),
  archive(code: 'archive', libelle: 'ARCHIVÉ');

  const StatutDon({required this.code, required this.libelle});

  final String code;

  /// Libellé du badge, déjà en capitales.
  final String libelle;

  static StatutDon depuisCode(String code) {
    return StatutDon.values.firstWhere(
      (statut) => statut.code == code,
      orElse: () => StatutDon.archive,
    );
  }

  /// Un don qui n'est plus proposé s'affiche estompé et en niveaux de gris
  /// (cf. maquette `design/mon_profil/screen.png`).
  bool get estInactif =>
      this == StatutDon.expire || this == StatutDon.archive;

  /// Icône accolée au libellé, quand il y en a une.
  IconData? get icone => switch (this) {
    StatutDon.recupere => Icons.check_circle,
    StatutDon.reserve => Icons.schedule,
    _ => null,
  };
}
