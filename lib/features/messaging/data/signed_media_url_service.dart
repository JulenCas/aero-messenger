import 'package:aero_messenger/features/messaging/domain/media_exceptions.dart';

typedef SignedUrlLoader = Future<String> Function(
  String storagePath,
  Duration timeToLive,
);

class SignedMediaUrlService {
  SignedMediaUrlService({
    required SignedUrlLoader loader,
    this.timeToLive = const Duration(hours: 1),
    this.refreshBefore = const Duration(minutes: 5),
    DateTime Function()? clock,
  })  : _loader = loader,
        _clock = clock ?? DateTime.now;

  final SignedUrlLoader _loader;
  final Duration timeToLive;
  final Duration refreshBefore;
  final DateTime Function() _clock;
  final Map<String, _CachedSignedUrl> _cache = {};

  Future<String> resolve(String storagePath) async {
    final now = _clock();
    final cached = _cache[storagePath];
    if (cached != null && cached.expiresAt.difference(now) >= refreshBefore) {
      return cached.url;
    }
    try {
      final url = await _loader(storagePath, timeToLive);
      _cache[storagePath] = _CachedSignedUrl(url, now.add(timeToLive));
      return url;
    } on MediaStorageException {
      rethrow;
    } catch (error) {
      throw SignedUrlException(error);
    }
  }

  void invalidate(String storagePath) => _cache.remove(storagePath);
  void clear() => _cache.clear();
}

class _CachedSignedUrl {
  const _CachedSignedUrl(this.url, this.expiresAt);
  final String url;
  final DateTime expiresAt;
}
