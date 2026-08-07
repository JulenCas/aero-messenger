import 'dart:io';

import 'package:aero_messenger/features/messaging/domain/media_exceptions.dart';
import 'package:aero_messenger/features/messaging/domain/media_limits.dart';
import 'package:aero_messenger/features/messaging/domain/media_storage_repository.dart';
import 'package:aero_messenger/features/messaging/domain/media_validation.dart';
import 'package:aero_messenger/features/messaging/domain/uploaded_media.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseMediaStorageRepository implements MediaStorageRepository {
  SupabaseMediaStorageRepository({
    required SupabaseClient client,
    required FirebaseAuth firebaseAuth,
  })  : _client = client,
        _firebaseAuth = firebaseAuth;

  static const avatarsBucket = 'avatars';
  static const chatMediaBucket = 'chat-media';

  final SupabaseClient _client;
  final FirebaseAuth _firebaseAuth;

  @override
  Future<String> uploadAvatar({
    required File file,
    required String uid,
    required String mimeType,
    UploadProgress? onProgress,
  }) async {
    _requireCurrentUser(uid);
    await _validate(
      file,
      mimeType,
      MediaLimits.avatarBytes,
      MediaLimits.avatarMimeTypes,
    );
    final path = MediaStoragePaths.avatar(uid, _extensionFor(mimeType));
    await _upload(
      bucket: avatarsBucket,
      path: path,
      file: file,
      mimeType: mimeType,
      upsert: true,
      onProgress: onProgress,
    );
    final stalePaths = {'jpg', 'png', 'webp'}
        .map((extension) => MediaStoragePaths.avatar(uid, extension))
        .where((candidate) => candidate != path)
        .toList();
    try {
      await _client.storage.from(avatarsBucket).remove(stalePaths);
    } on StorageException {
      // The new avatar is valid; stale cleanup can be retried on the next upload.
    }
    return _client.storage.from(avatarsBucket).getPublicUrl(path);
  }

  @override
  Future<UploadedMedia> uploadImage({
    required File file,
    required String chatId,
    required String uid,
    required String messageId,
    required String mimeType,
    UploadProgress? onProgress,
  }) async {
    _requireCurrentUser(uid);
    final size = await _validate(
      file,
      mimeType,
      MediaLimits.imageBytes,
      MediaLimits.imageMimeTypes,
    );
    final path = MediaStoragePaths.chatMedia(
      chatId: chatId,
      uid: uid,
      messageId: messageId,
      kind: StoredMediaKind.image,
      extension: _extensionFor(mimeType),
    );
    await _upload(
      bucket: chatMediaBucket,
      path: path,
      file: file,
      mimeType: mimeType,
      onProgress: onProgress,
    );
    return UploadedMedia(
      bucket: chatMediaBucket,
      storagePath: path,
      mimeType: mimeType,
      sizeBytes: size,
    );
  }

  @override
  Future<UploadedMedia> uploadVideo({
    required File file,
    required File thumbnail,
    required String chatId,
    required String uid,
    required String messageId,
    required String mimeType,
    UploadProgress? onProgress,
  }) async {
    _requireCurrentUser(uid);
    final size = await _validate(
      file,
      mimeType,
      MediaLimits.videoBytes,
      MediaLimits.videoMimeTypes,
    );
    await _validate(
      thumbnail,
      'image/jpeg',
      MediaLimits.imageBytes,
      MediaLimits.imageMimeTypes,
    );
    final videoPath = MediaStoragePaths.chatMedia(
      chatId: chatId,
      uid: uid,
      messageId: messageId,
      kind: StoredMediaKind.video,
      extension: _extensionFor(mimeType),
    );
    final thumbnailPath = MediaStoragePaths.chatMedia(
      chatId: chatId,
      uid: uid,
      messageId: messageId,
      kind: StoredMediaKind.thumbnail,
      extension: 'jpg',
    );
    onProgress?.call(0);
    await _upload(
      bucket: chatMediaBucket,
      path: videoPath,
      file: file,
      mimeType: mimeType,
      onProgress: (value) => onProgress?.call(value * .9),
    );
    await _upload(
      bucket: chatMediaBucket,
      path: thumbnailPath,
      file: thumbnail,
      mimeType: 'image/jpeg',
      onProgress: (value) => onProgress?.call(.9 + value * .1),
    );
    return UploadedMedia(
      bucket: chatMediaBucket,
      storagePath: videoPath,
      thumbnailPath: thumbnailPath,
      mimeType: mimeType,
      sizeBytes: size,
    );
  }

  @override
  Future<UploadedMedia> uploadAudio({
    required File file,
    required String chatId,
    required String uid,
    required String messageId,
    required String mimeType,
    required int durationMs,
    UploadProgress? onProgress,
  }) async {
    _requireCurrentUser(uid);
    final size = await _validate(
      file,
      mimeType,
      MediaLimits.audioBytes,
      MediaLimits.audioMimeTypes,
    );
    final path = MediaStoragePaths.chatMedia(
      chatId: chatId,
      uid: uid,
      messageId: messageId,
      kind: StoredMediaKind.audio,
      extension: _extensionFor(mimeType),
    );
    await _upload(
      bucket: chatMediaBucket,
      path: path,
      file: file,
      mimeType: mimeType,
      onProgress: onProgress,
    );
    return UploadedMedia(
      bucket: chatMediaBucket,
      storagePath: path,
      mimeType: mimeType,
      sizeBytes: size,
      durationMs: durationMs,
    );
  }

  @override
  Future<String> createMediaSignedUrl(String storagePath) async {
    try {
      return await _client.storage
          .from(chatMediaBucket)
          .createSignedUrl(storagePath, 3600);
    } on StorageException catch (error) {
      if (error.statusCode == '403') {
        throw MediaAccessDeniedException(error);
      }
      throw SignedUrlException(error);
    } catch (error) {
      throw SignedUrlException(error);
    }
  }

  @override
  Future<void> deleteAvatar(String storagePath) =>
      _remove(avatarsBucket, storagePath);

  @override
  Future<void> deleteMedia(String storagePath) =>
      _remove(chatMediaBucket, storagePath);

  void _requireCurrentUser(String uid) {
    if (_firebaseAuth.currentUser?.uid != uid) {
      throw const MediaAccessDeniedException('Firebase user mismatch');
    }
  }

  Future<int> _validate(
    File file,
    String mimeType,
    int maximumBytes,
    Set<String> supportedTypes,
  ) async {
    final size = await file.length();
    MediaValidation.validate(
      sizeBytes: size,
      mimeType: mimeType,
      maximumBytes: maximumBytes,
      supportedTypes: supportedTypes,
    );
    return size;
  }

  Future<void> _upload({
    required String bucket,
    required String path,
    required File file,
    required String mimeType,
    bool upsert = false,
    UploadProgress? onProgress,
  }) async {
    try {
      onProgress?.call(0);
      await _client.storage.from(bucket).upload(
            path,
            file,
            fileOptions: FileOptions(contentType: mimeType, upsert: upsert),
          );
      onProgress?.call(1);
    } on StorageException catch (error) {
      if (error.statusCode == '401' || error.statusCode == '403') {
        throw MediaAccessDeniedException(error);
      }
      throw MediaUploadException(error);
    } catch (error) {
      throw MediaUploadException(error);
    }
  }

  Future<void> _remove(String bucket, String path) async {
    try {
      await _client.storage.from(bucket).remove([path]);
    } on StorageException catch (error) {
      if (error.statusCode == '401' || error.statusCode == '403') {
        throw MediaAccessDeniedException(error);
      }
      throw MediaUploadException(error);
    }
  }

  String _extensionFor(String mimeType) => switch (mimeType) {
        'image/jpeg' => 'jpg',
        'image/png' => 'png',
        'image/webp' => 'webp',
        'video/mp4' => 'mp4',
        'video/quicktime' => 'mov',
        'audio/mp4' || 'audio/m4a' => 'm4a',
        'audio/aac' => 'aac',
        'audio/mpeg' => 'mp3',
        _ => throw UnsupportedMediaTypeException(mimeType),
      };
}
