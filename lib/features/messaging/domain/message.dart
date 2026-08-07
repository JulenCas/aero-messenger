import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { text, image, video, audio }
enum UploadState { preparing, pending, uploading, complete, failed }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.type,
    required this.clientCreatedAt,
    this.text = '',
    this.storageProvider = '',
    this.bucket = '',
    this.storagePath = '',
    this.thumbnailPath = '',
    this.mimeType = '',
    this.sizeBytes = 0,
    this.width,
    this.height,
    this.mediaUrl = '',
    this.durationMs = 0,
    this.seenBy = const [],
    this.uploadState = UploadState.complete,
  });

  final String id;
  final String chatId;
  final String senderId;
  final String text;
  final String storageProvider;
  final String bucket;
  final String storagePath;
  final String thumbnailPath;
  final String mimeType;

  /// Read-only compatibility with messages written before Supabase migration.
  final String mediaUrl;
  final MessageType type;
  final DateTime clientCreatedAt;
  final int sizeBytes;
  final int? width;
  final int? height;
  final int durationMs;
  final List<String> seenBy;
  final UploadState uploadState;

  bool get usesLegacyMediaUrl => storagePath.isEmpty && mediaUrl.isNotEmpty;

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
        id: map['id'] as String,
        chatId: map['chatId'] as String,
        senderId: map['senderId'] as String,
        type: MessageType.values.byName(map['type'] as String),
        text: map['text'] as String? ?? '',
        storageProvider: map['storageProvider'] as String? ?? '',
        bucket: map['bucket'] as String? ?? '',
        storagePath: map['storagePath'] as String? ?? '',
        thumbnailPath: map['thumbnailPath'] as String? ?? '',
        mimeType: map['mimeType'] as String? ?? '',
        sizeBytes: map['sizeBytes'] as int? ?? 0,
        width: map['width'] as int?,
        height: map['height'] as int?,
        mediaUrl: map['mediaUrl'] as String? ?? '',
        durationMs: map['durationMs'] as int? ?? 0,
        clientCreatedAt:
            (map['clientCreatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        seenBy: List<String>.from(map['seenBy'] as List? ?? const []),
        uploadState: UploadState.values.byName(
          map['uploadState'] as String? ?? 'complete',
        ),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'chatId': chatId,
        'senderId': senderId,
        'type': type.name,
        'text': text,
        if (storagePath.isNotEmpty) ...{
          'storageProvider': 'supabase',
          'bucket': bucket,
          'storagePath': storagePath,
          'thumbnailPath': thumbnailPath,
          'mimeType': mimeType,
          'sizeBytes': sizeBytes,
          'width': width,
          'height': height,
        },
        'durationMs': durationMs,
        'clientCreatedAt': Timestamp.fromDate(clientCreatedAt),
        'createdAt': FieldValue.serverTimestamp(),
        'seenBy': seenBy,
        'uploadState': uploadState.name,
      };
}
