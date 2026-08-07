enum StoredMediaKind { image, video, thumbnail, audio }

class UploadedMedia {
  const UploadedMedia({
    required this.bucket,
    required this.storagePath,
    required this.mimeType,
    required this.sizeBytes,
    this.thumbnailPath = '',
    this.width,
    this.height,
    this.durationMs,
  });

  final String bucket;
  final String storagePath;
  final String mimeType;
  final int sizeBytes;
  final String thumbnailPath;
  final int? width;
  final int? height;
  final int? durationMs;
}

abstract final class MediaStoragePaths {
  static String avatar(String uid, String extension) =>
      '$uid/avatar.${_safeExtension(extension)}';

  static String chatMedia({
    required String chatId,
    required String uid,
    required String messageId,
    required StoredMediaKind kind,
    required String extension,
  }) =>
      '$chatId/$uid/$messageId/${kind.name}.${_safeExtension(extension)}';

  static String _safeExtension(String value) {
    final normalized = value.toLowerCase().replaceFirst('.', '');
    if (!RegExp(r'^[a-z0-9]{2,5}$').hasMatch(normalized)) {
      throw ArgumentError.value(value, 'extension');
    }
    return normalized;
  }
}
