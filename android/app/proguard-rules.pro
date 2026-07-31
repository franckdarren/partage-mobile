# Règles ProGuard / R8 — Partage+
#
# La minification et le shrinking sont actifs sur les builds release afin de
# tenir le budget de taille d'APK (< 25 Mo, cf. ROADMAP.md §11).
#
# Le plugin Gradle Flutter fournit déjà les règles nécessaires au moteur.
# Ajouter ici uniquement les règles réclamées par un plugin tiers, au fur et
# à mesure de leur intégration — et documenter systématiquement la raison.

# --- Flutter ---------------------------------------------------------------
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# --- À compléter -----------------------------------------------------------
# Phase 9 (Firebase Cloud Messaging) et Phase 5 (geolocator) pourront exiger
# des règles supplémentaires. Vérifier avec `flutter build apk --release`
# puis un test sur appareil réel : une classe supprimée par R8 ne provoque
# aucune erreur de compilation, seulement un crash à l'exécution.
