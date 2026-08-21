# Aero Messenger

Cliente privado Android/iOS en Flutter, inspirado en Frutiger Aero y construido con widgets reales. Firebase conserva identidad y mensajería en tiempo real; Supabase Storage almacena todos los archivos.

> **Estado del backend:** este repositorio no contiene credenciales. La app muestra su interfaz sin Firebase en debug, pero los flujos remotos requieren ejecutar FlutterFire con un proyecto propio.

## Iniciar ahora: modo UI sin bases de datos

La conexión remota está **comentada y desactivada por defecto**. No necesita crear Firebase, Firestore, Realtime Database ni Supabase para revisar la navegación y el diseño:

```bash
flutter pub get
flutter run
```

En este modo:

- no se ejecuta `Firebase.initializeApp`;
- no se inicializa Supabase;
- login, registro, chats, conversación y ajustes usan la navegación/datos de demostración existentes;
- elegir un avatar mantiene una previsualización local y no intenta subirlo;
- no hacen falta `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart` ni `--dart-define`.

Los bloques conservados y comentados están en `lib/app/bootstrap.dart`, `lib/features/messaging/data/media_storage_providers.dart` y `lib/features/profile/presentation/profile_screen.dart`. Cuando se quiera conectar el backend, siga las guías de Firebase y Supabase, restaure esos imports/bloques y ejecute con `--dart-define=ENABLE_BACKEND=true` además de las variables públicas de Supabase.

## Requisitos e instalación

- Flutter estable y Dart incluidos en Flutter; Xcode/CocoaPods para iOS; Android Studio/JDK 17+ para Android.
- Node 22, npm, Firebase CLI y FlutterFire CLI.

```bash
flutter --version && dart --version && flutter doctor -v
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs # al añadir modelos generados
flutter run
```

Las dependencias principales son Riverpod, go_router, Firebase Auth/Firestore/RTDB/Messaging/App Check, Supabase Storage, `image_picker`, `record`, `just_audio`, `video_player`, `video_thumbnail`, notificaciones locales, permisos y preferencias.

## Arquitectura de servicios

```text
Firebase Authentication ── identidad y Firebase ID token
          ├── Cloud Firestore ── perfiles, chats, mensajes y paths
          ├── Realtime Database ── presencia
          ├── Cloud Messaging ── notificaciones
          └── Supabase Third-Party Auth ── valida el mismo Firebase JWT
                         └── Supabase Storage
                             ├── avatars (público)
                             └── chat-media (privado + RLS + signed URLs)
```

Supabase **no sustituye Firebase Auth** y la app nunca llama a los métodos de login de Supabase. `avatars` es público porque forma parte del perfil visible. `chat-media` es privado: RLS comprueba la tabla mínima `direct_chats` y el cliente genera URLs firmadas de una hora, cacheadas en memoria y nunca persistidas en Firestore. Consulte [la configuración de Supabase](supabase/README.md).

Ejecute con configuración pública mediante `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://SU_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxx
```

## Crear y conectar Firebase

Para una explicación paso a paso de cada base de datos, colección, servicio, regla, índice y comprobación, consulte **[Configuración de Firebase y bases de datos](docs/FIREBASE_SETUP_ES.md)**.

1. Cree un proyecto en Firebase Console, actualice Firebase CLI y compruebe la sesión:
   ```bash
   firebase login
   firebase login:list
   dart pub global activate flutterfire_cli
   flutterfire configure --project=SU_PROJECT_ID --platforms=android,ios \
     --android-package-name=com.example.aero_messenger \
     --ios-bundle-id=com.example.aero_messenger
   ```
   El último comando genera `lib/firebase_options.dart`, `android/app/google-services.json` y `ios/Runner/GoogleService-Info.plist`, además de ajustar plugins nativos. Importe `DefaultFirebaseOptions.currentPlatform` en `bootstrap.dart` si FlutterFire no lo hace automáticamente.
2. En **Authentication**, habilite Email/Password y Google. En Android registre SHA-1 y SHA-256 (`cd android && ./gradlew signingReport`) y descargue de nuevo `google-services.json`. En iOS añada el esquema `REVERSED_CLIENT_ID` que entrega Google.
3. Cree Firestore y Realtime Database. Firebase Storage no se utiliza.
4. Para App Check use Play Integrity en Android y App Attest/DeviceCheck en iOS. Después active enforcement para Functions, Firestore, RTDB y Auth.
5. Instale/despliegue backend:
   ```bash
   npm --prefix functions install
   npm --prefix functions run build
   firebase deploy --only functions
   firebase deploy --only firestore:rules,firestore:indexes,database
   ```

### Push y APNs

En Apple Developer cree una clave APNs, súbala en Firebase **Cloud Messaging**, habilite Push Notifications y Background Modes/Remote notifications en Runner, y pruebe en dispositivo físico. En Android el canal de mensajes debe crearse con importancia alta mediante `flutter_local_notifications`. Registre cada token bajo `devices/{uid}/tokens`, actualícelo en `onTokenRefresh` y elimínelo al cerrar sesión. El payload de Functions contiene `chatId`/`messageId`; el manejador de apertura debe navegar a `/chats/:chatId`. Suprima la notificación foreground cuando ese chat sea la ruta activa y deduplique por `messageId`.

## Arquitectura y datos

La aplicación sigue `lib/features/<feature>/{domain,data,presentation}`. Los IDs de chat directo se calculan ordenando ambos UID. Firestore conserva mensajes históricos al eliminar una cuenta; el perfil se anonimiza. Los objetos Supabase del usuario deben limpiarse mediante un proceso backend seguro documentado antes de habilitar eliminación de cuenta en producción.

Los documentos públicos `users` **no guardan correo**. Los mensajes multimedia nuevos guardan `storageProvider`, `bucket`, `storagePath`, `thumbnailPath`, MIME y tamaño; nunca una signed URL permanente. Existe lectura temporal de `mediaUrl` para mensajes legacy, pero no se vuelve a escribir ese campo.

## Emuladores y comprobaciones

```bash
firebase emulators:start --only auth,functions,firestore,database
firebase emulators:exec --only auth,firestore,database "flutter test"
./scripts/check.sh
```

Las reglas cubren autenticación, pertenencia al chat, remitente, campos mutables, presencia propia, MIME/tamaño y archivos no sobrescribibles. Amplíe `emulator-tests` con `@firebase/rules-unit-testing` cuando conecte un project ID de pruebas.

## Traducciones, identificadores y secretos

- Edite `lib/app/localization/app_es.arb` y `app_en.arb`, ejecute `flutter gen-l10n`, y no edite la salida generada.
- Cambie el identificador provisional `com.example.aero_messenger` en `android/app/build.gradle.kts` (`namespace`/`applicationId`), paquete Kotlin, Xcode Runner (`PRODUCT_BUNDLE_IDENTIFIER`) y vuelva a ejecutar `flutterfire configure`.
- No confirme `GoogleService-Info.plist`, `google-services.json`, `firebase_options.dart`, `.firebaserc`, service accounts, `.env`, claves APNs, keystores ni tokens App Check de debug. Revise `.gitignore` antes de conectar el proyecto.

## Limitaciones conocidas / pasos externos

Sin un proyecto Firebase no se pueden validar credenciales, Google OAuth, entrega FCM/APNs ni despliegues. La UI navegable y los contratos/reglas/backend están incluidos; la integración de selección, compresión y subida multimedia debe validarse en dispositivos reales por diferencias de permisos/codecs. iOS no puede compilarse fuera de macOS. Antes de producción agregue pruebas Emulator Suite con dos usuarios reales, Crashlytics opcional, política/URL legal y pruebas de accesibilidad con los lectores de pantalla.
