import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Les trois catégories de dons de la v1.
///
/// [code] est la valeur échangée avec l'API (cf. `docs/API_CONTRACT.md`).
/// Ne pas la modifier sans synchroniser le dépôt `partage-api`.
enum CategorieDon {
  nourriture(
    code: 'nourriture',
    libelle: 'Alimentation',
    icone: Icons.restaurant,
  ),
  vetements(
    code: 'vetements',
    libelle: 'Vêtements',
    icone: Icons.checkroom,
  ),
  objets(
    code: 'objets',
    libelle: 'Objets & Matériel',
    icone: Icons.category,
  );

  const CategorieDon({
    required this.code,
    required this.libelle,
    required this.icone,
  });

  /// Valeur transmise à l'API.
  final String code;

  /// Libellé affiché à l'utilisateur.
  final String libelle;

  final IconData icone;

  /// Libellé court, en capitales, pour les chips et les badges.
  String get libelleCourt => switch (this) {
    CategorieDon.nourriture => 'ALIMENTATION',
    CategorieDon.vetements => 'VÊTEMENTS',
    CategorieDon.objets => 'OBJETS',
  };

  /// Reconstruit une catégorie depuis le code renvoyé par l'API.
  ///
  /// Retombe sur [CategorieDon.objets] si le code est inconnu : un don doit
  /// rester affichable même si le backend introduit une catégorie que cette
  /// version de l'application ne connaît pas encore.
  static CategorieDon depuisCode(String code) {
    return CategorieDon.values.firstWhere(
      (categorie) => categorie.code == code,
      orElse: () => CategorieDon.objets,
    );
  }

  /// Couleur de fond de la pastille, identique dans les deux thèmes.
  Color fond(CategoryColors couleurs) => switch (this) {
    CategorieDon.nourriture => couleurs.alimentationFond,
    CategorieDon.vetements => couleurs.vetementsFond,
    CategorieDon.objets => couleurs.objetsFond,
  };

  /// Couleur du texte et de l'icône posés sur [fond].
  Color contenu(CategoryColors couleurs) => switch (this) {
    CategorieDon.nourriture => couleurs.alimentationContenu,
    CategorieDon.vetements => couleurs.vetementsContenu,
    CategorieDon.objets => couleurs.objetsContenu,
  };
}
