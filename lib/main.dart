import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO(Phase 9) : initialisation de Firebase pour les notifications push.

  runApp(const ProviderScope(child: PartageApp()));
}
