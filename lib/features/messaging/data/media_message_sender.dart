import 'dart:io';

import 'package:aero_messenger/features/chats/data/chat_repository.dart';
import 'package:aero_messenger/features/messaging/domain/media_storage_repository.dart';
import 'package:aero_messenger/features/messaging/domain/message.dart';
import 'package:aero_messenger/features/messaging/domain/uploaded_media.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

enum MediaSendPhase { preparing, uploading, sent, failed }

class MediaSendState {
  const MediaSendState(this.phase, {this.progress = 0, this.error});
  final MediaSendPhase phase;
  final double progress;
  final Object? error;
}

typedef MediaSendStateListener = void Function(MediaSendState state);

/// Uploads bytes first and persists only stable Supabase paths in Firestore.
class MediaMessageSender {
  const MediaMessageSender({
    required this.storage,
    required this.chats,
    required this.auth,
    this.uuid = const Uuid(),
  });

  final MediaStorageRepository storage;
  final ChatRepository chats;
  final FirebaseAuth auth;
  final Uuid uuid;

  Future<ChatMessage> sendImage({
    required File file,
    required String chatId,
    required String mimeType,
    MediaSendStateListener? onState,
    String? retryMessageId,
  }) => _send(
        chatId: chatId,
        type: MessageType.image,
        retryMessageId: retryMessageId,
        onState: onState,
        upload: (uid, messageId, progress) => storage.uploadImage(
          file: file,
          chatId: chatId,
          uid: uid,
          messageId: messageId,
          mimeType: mimeType,
          onProgress: progress,
        ),
      );

  Future<ChatMessage> sendVideo({
    required File file,
    required File thumbnail,
    required String chatId,
    required String mimeType,
    MediaSendStateListener? onState,
    String? retryMessageId,
  }) => _send(
        chatId: chatId,
        type: MessageType.video,
        retryMessageId: retryMessageId,
        onState: onState,
        upload: (uid, messageId, progress) => storage.uploadVideo(
          file: file,
          thumbnail: thumbnail,
          chatId: chatId,
          uid: uid,
          messageId: messageId,
          mimeType: mimeType,
          onProgress: progress,
        ),
      );

  Future<ChatMessage> sendAudio({
    required File file,
    required String chatId,
    required String mimeType,
    required int durationMs,
    MediaSendStateListener? onState,
    String? retryMessageId,
  }) => _send(
        chatId: chatId,
        type: MessageType.audio,
        retryMessageId: retryMessageId,
        onState: onState,
        upload: (uid, messageId, progress) => storage.uploadAudio(
          file: file,
          chatId: chatId,
          uid: uid,
          messageId: messageId,
          mimeType: mimeType,
          durationMs: durationMs,
          onProgress: progress,
        ),
      );

  Future<ChatMessage> _send({
    required String chatId,
    required MessageType type,
    required Future<UploadedMedia> Function(
      String uid,
      String messageId,
      UploadProgress progress,
    ) upload,
    required MediaSendStateListener? onState,
    String? retryMessageId,
  }) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw StateError('Firebase authentication required');
    final messageId = retryMessageId ?? uuid.v4();
    onState?.call(const MediaSendState(MediaSendPhase.preparing));
    try {
      final media = await upload(
        uid,
        messageId,
        (value) => onState?.call(
          MediaSendState(MediaSendPhase.uploading, progress: value),
        ),
      );
      final message = ChatMessage(
        id: messageId,
        chatId: chatId,
        senderId: uid,
        type: type,
        clientCreatedAt: DateTime.now(),
        storageProvider: 'supabase',
        bucket: media.bucket,
        storagePath: media.storagePath,
        thumbnailPath: media.thumbnailPath,
        mimeType: media.mimeType,
        sizeBytes: media.sizeBytes,
        width: media.width,
        height: media.height,
        durationMs: media.durationMs ?? 0,
        seenBy: [uid],
      );
      await chats.send(message);
      onState?.call(const MediaSendState(MediaSendPhase.sent, progress: 1));
      return message;
    } catch (error) {
      onState?.call(MediaSendState(MediaSendPhase.failed, error: error));
      rethrow;
    }
  }
}
