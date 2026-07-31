/// Échelle d'espacement de Partage+.
///
/// Grille 8pt alignée sur une ligne de base de 4px, conformément à
/// `design/partage/DESIGN.md` § Layout & Spacing.
///
/// Convention d'usage issue du design system :
/// - [lg] (24) sépare deux sections fonctionnelles distinctes ;
/// - [sm] (12) groupe des contenus liés à l'intérieur d'une carte ;
/// - [safeMargin] (20) est la marge latérale obligatoire de tout écran.
abstract final class AppSpacing {
  /// Ligne de base. Tout espacement est un multiple de cette valeur.
  static const double base = 4;

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Marge latérale de sécurité, à gauche et à droite de chaque écran.
  static const double safeMargin = 20;

  /// Gouttière entre deux colonnes d'une grille de cartes.
  static const double gutter = 12;
}
