import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'shared/widgets/ecran_amorce.dart';

/// Racine de l'application.
///
/// TODO(Phase 1) : remplacer `home:` par `MaterialApp.router` et le
/// `StatefulShellRoute.indexedStack` de go_router (4 onglets persistants).
class PartageApp extends ConsumerWidget {
  const PartageApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: AppConfig.nomApplication,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.clair,
      darkTheme: AppTheme.sombre,
      themeMode: ref.watch(themeModeProvider),
      home: const EcranAmorce(),
    );
  }
}
