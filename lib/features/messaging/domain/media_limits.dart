/// Centralized upload limits and MIME allowlists.
abstract final class MediaLimits {
  static const avatarBytes = 10 * 1024 * 1024;
  static const imageBytes = 15 * 1024 * 1024;
  static const videoBytes = 100 * 1024 * 1024;
  static const audioBytes = 25 * 1024 * 1024;

  static const avatarMimeTypes = {'image/jpeg', 'image/png', 'image/webp'};
  static const imageMimeTypes = avatarMimeTypes;
  static const videoMimeTypes = {'video/mp4', 'video/quicktime'};
  static const audioMimeTypes = {
    'audio/mp4',
    'audio/m4a',
    'audio/aac',
    'audio/mpeg',
  };
}
