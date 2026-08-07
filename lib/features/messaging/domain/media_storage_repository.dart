import 'dart:io';

import 'package:aero_messenger/features/messaging/domain/uploaded_media.dart';

typedef UploadProgress = void Function(double progress);

abstract interface class MediaStorageRepository {
  Future<UploadedMedia> uploadImage({
    required File file,
    required String chatId,
    required String uid,
    required String messageId,
    required String mimeType,
    UploadProgress? onProgress,
  });

  Future<UploadedMedia> uploadVideo({
    required File file,
    required File thumbnail,
    required String chatId,
    required String uid,
    required String messageId,
    required String mimeType,
    UploadProgress? onProgress,
  });

  Future<UploadedMedia> uploadAudio({
    required File file,
    required String chatId,
    required String uid,
    required String messageId,
    required String mimeType,
    required int durationMs,
    UploadProgress? onProgress,
  });

  Future<String> uploadAvatar({
    required File file,
    required String uid,
    required String mimeType,
    UploadProgress? onProgress,
  });

  Future<void> deleteMedia(String storagePath);
  Future<void> deleteAvatar(String storagePath);
  Future<String> createMediaSignedUrl(String storagePath);
}
