import 'package:aero_messenger/app/app.dart';
import 'package:aero_messenger/core/constants/supabase_config.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseConfig.validateInDebug();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } on FirebaseException catch (error) {
    if (kDebugMode) debugPrint('Firebase is not configured: ${error.code}');
  }
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.publishableKey,
      accessToken: () => FirebaseAuth.instance.currentUser?.getIdToken(),
    );
  }
  runApp(ProviderScope(overrides: [firebaseReadyProvider.overrideWithValue(firebaseReady)], child: const AeroApp()));
}

final firebaseReadyProvider = Provider<bool>((_) => false);
