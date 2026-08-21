import 'package:aero_messenger/features/messaging/data/signed_media_url_service.dart';
import 'package:aero_messenger/features/messaging/domain/media_storage_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Returns no remote storage while the application is in UI-preview mode.
final mediaStorageRepositoryProvider = Provider<MediaStorageRepository?>((ref) {
  // BACKEND DISABLED FOR UI PREVIEW.
  // Restore these imports when enabling the backend:
  // - core/constants/backend_config.dart
  // - core/constants/supabase_config.dart
  // - data/supabase_media_storage_repository.dart
  // - firebase_auth/firebase_auth.dart
  // - supabase_flutter/supabase_flutter.dart
  //
  // if (BackendConfig.enabled && SupabaseConfig.isConfigured) {
  //   return SupabaseMediaStorageRepository(
  //     client: Supabase.instance.client,
  //     firebaseAuth: FirebaseAuth.instance,
  //   );
  // }
  return null;
});

final signedMediaUrlServiceProvider = Provider<SignedMediaUrlService?>((ref) {
  final repository = ref.watch(mediaStorageRepositoryProvider);
  if (repository == null) return null;
  return SignedMediaUrlService(loader: (path, _) {
    return repository.createMediaSignedUrl(path);
  });
});
