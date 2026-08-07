import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { text, image, video, audio }

enum UploadState { pending, uploading, complete, failed }

class ChatMessage {
  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
      id: map['id'] as String,
      chatId: map['chatId'] as String,
      senderId: map['senderId'] as String,
      type: MessageType.values.byName(map['type'] as String),
      text: map['text'] as String? ?? '',
      mediaUrl: map['mediaUrl'] as String? ?? '',
      thumbnailUrl: map['thumbnailUrl'] as String? ?? '',
      durationMs: map['durationMs'] as int? ?? 0,
      clientCreatedAt:
          (map['clientCreatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      seenBy: List<String>.from(map['seenBy'] as List? ?? const []),
      uploadState: UploadState.values
          .byName(map['uploadState'] as String? ?? 'complete'));
  const ChatMessage(
      {required this.id,
      required this.chatId,
      required this.senderId,
      required this.type,
      required this.clientCreatedAt,
      this.text = '',
      this.mediaUrl = '',
      this.thumbnailUrl = '',
      this.durationMs = 0,
      this.seenBy = const [],
      this.uploadState = UploadState.complete});
  final String id, chatId, senderId, text, mediaUrl, thumbnailUrl;
  final MessageType type;
  final DateTime clientCreatedAt;
  final int durationMs;
  final List<String> seenBy;
  final UploadState uploadState;
  Map<String, dynamic> toMap() => {
        'id': id,
        'chatId': chatId,
        'senderId': senderId,
        'type': type.name,
        'text': text,
        'mediaUrl': mediaUrl,
        'thumbnailUrl': thumbnailUrl,
        'durationMs': durationMs,
        'clientCreatedAt': Timestamp.fromDate(clientCreatedAt),
        'createdAt': FieldValue.serverTimestamp(),
        'seenBy': seenBy,
        'uploadState': uploadState.name
      };
}
