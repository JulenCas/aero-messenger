import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'Aero Messenger'**
  String get appName;

  /// No description provided for @taglineLogin.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para chatear'**
  String get taglineLogin;

  /// No description provided for @taglineRegister.
  ///
  /// In es, this message translates to:
  /// **'Crea tu cuenta para chatear'**
  String get taglineRegister;

  /// No description provided for @emailOrUsername.
  ///
  /// In es, this message translates to:
  /// **'Correo o usuario'**
  String get emailOrUsername;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get email;

  /// No description provided for @username.
  ///
  /// In es, this message translates to:
  /// **'Nombre de usuario'**
  String get username;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmPassword;

  /// No description provided for @rememberMe.
  ///
  /// In es, this message translates to:
  /// **'Recordarme'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Has olvidado tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccount;

  /// No description provided for @google.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get google;

  /// No description provided for @initialStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado inicial'**
  String get initialStatus;

  /// No description provided for @secureConnection.
  ///
  /// In es, this message translates to:
  /// **'Conexión segura'**
  String get secureConnection;

  /// No description provided for @acceptTerms.
  ///
  /// In es, this message translates to:
  /// **'Acepto los términos y condiciones'**
  String get acceptTerms;

  /// No description provided for @news.
  ///
  /// In es, this message translates to:
  /// **'Quiero recibir novedades'**
  String get news;

  /// No description provided for @haveAccount.
  ///
  /// In es, this message translates to:
  /// **'Ya tengo cuenta'**
  String get haveAccount;

  /// No description provided for @search.
  ///
  /// In es, this message translates to:
  /// **'Buscar usuarios o mensajes…'**
  String get search;

  /// No description provided for @chats.
  ///
  /// In es, this message translates to:
  /// **'Conversaciones'**
  String get chats;

  /// No description provided for @noChats.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay conversaciones'**
  String get noChats;

  /// No description provided for @messageHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe un mensaje…'**
  String get messageHint;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @profile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profile;

  /// No description provided for @permissions.
  ///
  /// In es, this message translates to:
  /// **'Permisos'**
  String get permissions;

  /// No description provided for @theme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get dark;

  /// No description provided for @notifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notifications;

  /// No description provided for @privacy.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y seguridad'**
  String get privacy;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @connected.
  ///
  /// In es, this message translates to:
  /// **'Conectado'**
  String get connected;

  /// No description provided for @away.
  ///
  /// In es, this message translates to:
  /// **'Ausente'**
  String get away;

  /// No description provided for @busy.
  ///
  /// In es, this message translates to:
  /// **'No disponible'**
  String get busy;

  /// No description provided for @offline.
  ///
  /// In es, this message translates to:
  /// **'Desconectado'**
  String get offline;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @send.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get send;

  /// No description provided for @findUsers.
  ///
  /// In es, this message translates to:
  /// **'Buscar usuarios'**
  String get findUsers;

  /// No description provided for @displayName.
  ///
  /// In es, this message translates to:
  /// **'Nombre visible'**
  String get displayName;

  /// No description provided for @statusMessage.
  ///
  /// In es, this message translates to:
  /// **'Mensaje personal'**
  String get statusMessage;

  /// No description provided for @allowEmailSearch.
  ///
  /// In es, this message translates to:
  /// **'Permitir búsqueda por correo'**
  String get allowEmailSearch;

  /// No description provided for @readReceipts.
  ///
  /// In es, this message translates to:
  /// **'Confirmaciones de lectura'**
  String get readReceipts;

  /// No description provided for @lastSeen.
  ///
  /// In es, this message translates to:
  /// **'Visibilidad de última conexión'**
  String get lastSeen;

  /// No description provided for @system.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get system;

  /// No description provided for @spanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get spanish;

  /// No description provided for @english.
  ///
  /// In es, this message translates to:
  /// **'Inglés'**
  String get english;

  /// No description provided for @camera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get camera;

  /// No description provided for @photos.
  ///
  /// In es, this message translates to:
  /// **'Fotos'**
  String get photos;

  /// No description provided for @microphone.
  ///
  /// In es, this message translates to:
  /// **'Micrófono'**
  String get microphone;

  /// No description provided for @openSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get openSettings;

  /// No description provided for @completeProfile.
  ///
  /// In es, this message translates to:
  /// **'Completar perfil'**
  String get completeProfile;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @invalidForm.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos introducidos'**
  String get invalidForm;

  /// No description provided for @termsRequired.
  ///
  /// In es, this message translates to:
  /// **'Debes aceptar los términos'**
  String get termsRequired;

  /// No description provided for @passwordMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get passwordMismatch;

  /// No description provided for @passwordShort.
  ///
  /// In es, this message translates to:
  /// **'Usa al menos 8 caracteres'**
  String get passwordShort;

  /// No description provided for @invalidUsername.
  ///
  /// In es, this message translates to:
  /// **'Usa 3–24 letras, números, puntos o guiones bajos'**
  String get invalidUsername;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
