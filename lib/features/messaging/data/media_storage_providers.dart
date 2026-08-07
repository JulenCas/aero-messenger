import 'package:aero_messenger/core/constants/supabase_config.dart';
import 'package:aero_messenger/features/messaging/data/signed_media_url_service.dart';
import 'package:aero_messenger/features/messaging/data/supabase_media_storage_repository.dart';
import 'package:aero_messenger/features/messaging/domain/media_storage_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final mediaStorageRepositoryProvider = Provider<MediaStorageRepository?>((ref) {
  if (!SupabaseConfig.isConfigured) return null;
  return SupabaseMediaStorageRepository(
    client: Supabase.instance.client,
    firebaseAuth: FirebaseAuth.instance,
  );
});

final signedMediaUrlServiceProvider = Provider<SignedMediaUrlService?>((ref) {
  final repository = ref.watch(mediaStorageRepositoryProvider);
  if (repository == null) return null;
  return SignedMediaUrlService(loader: (path, _) {
    return repository.createMediaSignedUrl(path);
  });
});
