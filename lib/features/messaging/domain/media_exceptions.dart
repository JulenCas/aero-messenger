sealed class MediaStorageException implements Exception {
  const MediaStorageException(this.cause);
  final Object? cause;
}

final class MediaTooLargeException extends MediaStorageException {
  const MediaTooLargeException({required this.maximumBytes}) : super(null);
  final int maximumBytes;
}

final class UnsupportedMediaTypeException extends MediaStorageException {
  const UnsupportedMediaTypeException(this.mimeType) : super(null);
  final String mimeType;
}

final class MediaUploadException extends MediaStorageException {
  const MediaUploadException(super.cause);
}

final class MediaDownloadException extends MediaStorageException {
  const MediaDownloadException(super.cause);
}

final class MediaAccessDeniedException extends MediaStorageException {
  const MediaAccessDeniedException(super.cause);
}

final class SignedUrlException extends MediaStorageException {
  const SignedUrlException(super.cause);
}
