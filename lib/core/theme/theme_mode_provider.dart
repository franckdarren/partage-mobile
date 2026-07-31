import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Thème actif : système, clair ou sombre.
///
/// Déclaré **manuellement**, sans `riverpod_generator`. Le codegen Riverpod
/// impose actuellement de rétrograder `flutter_riverpod` de 3.4.2 à 3.3.2
/// (conflit d'`analyzer` avec le SDK Flutter 3.44.5) : le coût ne vaut pas
/// l'économie de boilerplate. Cf. CLAUDE.md § Décisions techniques.
///
/// TODO(Phase 8) : persister le choix dans les réglages, pour qu'il survive
/// au redémarrage de l'application.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void definir(ThemeMode mode) => state = mode;

  /// Bascule clair ⇄ sombre. Depuis le mode système, part vers le thème
  /// opposé à celui actuellement rendu.
  void basculer(Brightness luminositeActuelle) {
    state = luminositeActuelle == Brightness.light
        ? ThemeMode.dark
        : ThemeMode.light;
  }
}
