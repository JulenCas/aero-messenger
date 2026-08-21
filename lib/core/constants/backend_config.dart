/// Controls whether the optional remote backend is connected.
///
/// It intentionally defaults to `false`, so a normal `flutter run` starts the
/// complete UI without Firebase or Supabase configuration files.
abstract final class BackendConfig {
  static const enabled = bool.fromEnvironment(
    'ENABLE_BACKEND',
    defaultValue: false,
  );
}
