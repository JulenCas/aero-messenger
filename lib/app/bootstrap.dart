import 'package:aero_messenger/app/app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } on FirebaseException catch (error) {
    if (kDebugMode) debugPrint('Firebase is not configured: ${error.code}');
  }
  runApp(ProviderScope(overrides: [firebaseReadyProvider.overrideWithValue(firebaseReady)], child: const AeroApp()));
}

final firebaseReadyProvider = Provider<bool>((_) => false);
