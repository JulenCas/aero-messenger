import 'package:aero_messenger/features/chats/domain/direct_chat_membership.dart';
import 'package:aero_messenger/features/messaging/data/signed_media_url_service.dart';
import 'package:aero_messenger/features/messaging/domain/media_exceptions.dart';
import 'package:aero_messenger/features/messaging/domain/media_limits.dart';
import 'package:aero_messenger/features/messaging/domain/media_validation.dart';
import 'package:aero_messenger/features/messaging/domain/message.dart';
import 'package:aero_messenger/features/messaging/domain/uploaded_media.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Supabase storage paths', () {
    test('creates a controlled avatar path', () {
      expect(MediaStoragePaths.avatar('firebase-uid', '.jpg'),
          'firebase-uid/avatar.jpg');
    });

    for (final entry in {
      StoredMediaKind.image: 'image.jpg',
      StoredMediaKind.video: 'video.mp4',
      StoredMediaKind.thumbnail: 'thumbnail.jpg',
      StoredMediaKind.audio: 'audio.m4a',
    }.entries) {
      test('creates ${entry.key.name} path', () {
        final extension = entry.value.split('.').last;
        expect(
          MediaStoragePaths.chatMedia(
            chatId: 'a_b',
            uid: 'a',
            messageId: 'message-1',
            kind: entry.key,
            extension: extension,
          ),
          'a_b/a/message-1/${entry.value}',
        );
      });
    }

    test('rejects an uncontrolled extension', () {
      expect(
        () => MediaStoragePaths.avatar('uid', '../secret'),
        throwsArgumentError,
      );
    });
  });

  group('media validation', () {
    test('accepts a supported image within its limit', () {
      expect(
        () => MediaValidation.validate(
          sizeBytes: MediaLimits.imageBytes,
          mimeType: 'image/jpeg',
          maximumBytes: MediaLimits.imageBytes,
          supportedTypes: MediaLimits.imageMimeTypes,
        ),
        returnsNormally,
      );
    });

    test('throws a typed size error', () {
      expect(
        () => MediaValidation.validate(
          sizeBytes: MediaLimits.audioBytes + 1,
          mimeType: 'audio/m4a',
          maximumBytes: MediaLimits.audioBytes,
          supportedTypes: MediaLimits.audioMimeTypes,
        ),
        throwsA(isA<MediaTooLargeException>()),
      );
    });

    test('throws a typed MIME error', () {
      expect(
        () => MediaValidation.validate(
          sizeBytes: 1,
          mimeType: 'application/x-msdownload',
          maximumBytes: MediaLimits.imageBytes,
          supportedTypes: MediaLimits.imageMimeTypes,
        ),
        throwsA(isA<UnsupportedMediaTypeException>()),
      );
    });
  });

  test('maps sorted members to the idempotent membership RPC', () {
    final membership = DirectChatMembership.fromUnordered('zoe', 'ana');
    expect(membership.memberA, 'ana');
    expect(membership.memberB, 'zoe');
    expect(membership.chatId, 'ana_zoe');
    expect(membership.toRpcParameters()['requested_chat_id'], 'ana_zoe');
  });

  test('reads legacy mediaUrl without writing it back', () {
    final message = ChatMessage.fromMap({
      'id': 'message',
      'chatId': 'chat',
      'senderId': 'uid',
      'type': 'image',
      'mediaUrl': 'https://legacy.example/image.jpg',
      'clientCreatedAt': null,
    });
    expect(message.usesLegacyMediaUrl, isTrue);
    expect(message.toMap().containsKey('mediaUrl'), isFalse);
  });

  group('signed URL cache', () {
    test('reuses a fresh signed URL', () async {
      var calls = 0;
      final service = SignedMediaUrlService(
        loader: (path, ttl) async => 'signed-${++calls}',
      );
      expect(await service.resolve('chat/path'), 'signed-1');
      expect(await service.resolve('chat/path'), 'signed-1');
      expect(calls, 1);
    });

    test('refreshes inside the five minute window', () async {
      var now = DateTime.utc(2026, 8, 7);
      var calls = 0;
      final service = SignedMediaUrlService(
        loader: (path, ttl) async => 'signed-${++calls}',
        clock: () => now,
      );
      await service.resolve('chat/path');
      now = now.add(const Duration(minutes: 56));
      expect(await service.resolve('chat/path'), 'signed-2');
    });

    test('wraps loader failures in SignedUrlException', () async {
      final service = SignedMediaUrlService(
        loader: (path, ttl) => Future.error(StateError('offline')),
      );
      expect(service.resolve('chat/path'), throwsA(isA<SignedUrlException>()));
    });
  });
}
