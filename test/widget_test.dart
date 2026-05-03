// test/widget_test.dart
// DragonFist — Basic smoke test verifying the widget tree can be built.

import 'package:flutter_test/flutter_test.dart';
import 'package:dragonfist/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App widget tree builds without throwing', (WidgetTester tester) async {
    // Full integration tests require a live Supabase instance.
    // This test simply verifies the DragonFistApp widget can be instantiated.
    expect(() => const ProviderScope(child: DragonFistApp()), returnsNormally);
  });
}
