import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sans cette initialisation, tout `DateFormat(..., 'fr_FR')` lève une
  // exception : les données de locale non anglaises ne sont pas chargées
  // par défaut.
  await initializeDateFormatting('fr_FR');

  // TODO(Phase 9) : initialisation de Firebase pour les notifications push.

  runApp(const ProviderScope(child: PartageApp()));
}
