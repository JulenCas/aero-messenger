import 'package:flutter/foundation.dart';

/// Compile-time public configuration for the Supabase Storage client.
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  /// Reports missing public configuration without ever logging its values.
  static void validateInDebug() {
    if (kDebugMode && !isConfigured) {
      debugPrint(
        'Supabase Storage is disabled. Provide SUPABASE_URL and '
        'SUPABASE_PUBLISHABLE_KEY with --dart-define.',
      );
    }
  }
}
