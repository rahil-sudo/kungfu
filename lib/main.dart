// lib/main.dart
// DragonFist — Application entry point.
// Initialises Supabase, then starts the Flutter app inside a ProviderScope.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Initialise Supabase ────────────────────────────────────────────────
  // Replace these placeholder values with your actual Supabase project details.
  // See README.md for setup instructions.
  await Supabase.initialize(
    url: 'https://qysugjpjwkuxesuqxsit.supabase.co',
    anonKey: 'sb_publishable_h4RnaxgwPodCT4_-CJ9dCw_9jk0QJdH',
  );

  runApp(
    const ProviderScope(
      child: DragonFistApp(),
    ),
  );
}
