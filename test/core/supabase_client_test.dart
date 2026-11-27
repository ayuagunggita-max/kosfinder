import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/supabase_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SupabaseConfig Tests', () {
    test('Environment variables should be of String type', () {
      expect(SupabaseConfig.supabaseUrl, isA<String>());
      expect(SupabaseConfig.supabaseAnonKey, isA<String>());
    });

    test('isConfigured returns false when --dart-define is not supplied', () {
      if (const String.fromEnvironment('SUPABASE_URL').isEmpty) {
        expect(SupabaseConfig.isConfigured, isFalse);
      }
    });

    test('initialize executes cleanly when credentials are missing', () async {
      if (!SupabaseConfig.isConfigured) {
        await expectLater(SupabaseConfig.initialize(), completes);
      }
    });
  });
}
