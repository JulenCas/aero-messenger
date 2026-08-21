import 'package:aero_messenger/app/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // BACKEND DISABLED FOR THE UI-FIRST DEBUG PHASE.
  //
  // Keep this block as the single reactivation point. Once Firebase and
  // Supabase have been configured, restore the imports below, uncomment the
  // block and run with `--dart-define=ENABLE_BACKEND=true`.
  //
  // import 'package:aero_messenger/core/constants/backend_config.dart';
  // import 'package:aero_messenger/core/constants/supabase_config.dart';
  // import 'package:aero_messenger/firebase_options.dart';
  // import 'package:firebase_auth/firebase_auth.dart';
  // import 'package:firebase_core/firebase_core.dart';
  // import 'package:supabase_flutter/supabase_flutter.dart';
  //
  // if (BackendConfig.enabled) {
  //   await Firebase.initializeApp(
  //     options: DefaultFirebaseOptions.currentPlatform,
  //   );
  //   SupabaseConfig.validateInDebug();
  //   await Supabase.initialize(
  //     url: SupabaseConfig.url,
  //     anonKey: SupabaseConfig.publishableKey,
  //     accessToken: () => FirebaseAuth.instance.currentUser?.getIdToken(),
  //   );
  // }

  runApp(
    ProviderScope(
      overrides: [backendReadyProvider.overrideWithValue(false)],
      child: const AeroApp(),
    ),
  );
}

/// `false` while the application is running as a database-free UI preview.
final backendReadyProvider = Provider<bool>((_) => false);
