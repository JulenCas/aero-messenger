import 'package:aero_messenger/features/messaging/domain/media_exceptions.dart';

abstract final class MediaValidation {
  static void validate({
    required int sizeBytes,
    required String mimeType,
    required int maximumBytes,
    required Set<String> supportedTypes,
  }) {
    if (!supportedTypes.contains(mimeType)) {
      throw UnsupportedMediaTypeException(mimeType);
    }
    if (sizeBytes > maximumBytes) {
      throw MediaTooLargeException(maximumBytes: maximumBytes);
    }
  }
}
