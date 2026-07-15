import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sanay3e/core/di/injection.dart';
import 'package:sanay3e/app/app.dart';
import 'package:sanay3e/app/router.dart';

void main() {
  setUp(() async {
    // Reset service locator to prevent duplicate registration issues in tests
    await sl.reset();
    
    // Mock shared preferences
    SharedPreferences.setMockInitialValues({});
    
    // Load mock environment variables
    dotenv.testLoad(fileInput: '''
SUPABASE_URL=https://usngrliywuxtqyzhzuio.supabase.co
SUPABASE_ANON_KEY=sb_publishable_yPWhAV5uOhjBTA2yTlA5ig_LdLXp9fa
''');
    
    // Initialize Supabase in test environment if not already initialized
    try {
      await Supabase.initialize(
        url: 'https://usngrliywuxtqyzhzuio.supabase.co',
        publishableKey: 'sb_publishable_yPWhAV5uOhjBTA2yTlA5ig_LdLXp9fa',
      );
    } catch (_) {
      // Already initialized
    }
    
    // Initialize dependencies
    await initDependencies();
  });

  testWidgets('Design System Showcase Page Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    
    // Pump frames to complete dependency injection and GoRouter initialization
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Navigate to showcase page directly for design system testing
    router.go('/');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify that the showcase page header exists, confirming rendering success
    expect(find.text('Design System & Theme Showcase'), findsOneWidget);
  });
}

