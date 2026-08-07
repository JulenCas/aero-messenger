# Aero Messenger

Cliente privado Android/iOS en Flutter, inspirado en Frutiger Aero y construido con widgets reales (sin reutilizar las capturas ni marcas de terceros). Incluye navegación adaptable, tema claro/oscuro, español/inglés, autenticación preparada para correo/Google, chats Firestore, presencia RTDB, medios Storage, FCM y un backend seguro de Functions.

> **Estado del backend:** este repositorio no contiene credenciales. La app muestra su interfaz sin Firebase en debug, pero los flujos remotos requieren ejecutar FlutterFire con un proyecto propio.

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

Las dependencias principales son Riverpod, go_router, Firebase Auth/Firestore/RTDB/Storage/Messaging/App Check, `image_picker`, `record` (alternativa mantenida a grabadores obsoletos), `just_audio`, `video_player`, `video_thumbnail`, notificaciones locales, permisos y preferencias.

## Crear y conectar Firebase

1. Cree un proyecto en Firebase Console, actualice Firebase CLI y compruebe la sesión:
   ```bash
   firebase login
   firebase login:list
   dart pub global activate flutterfire_cli
   flutterfire configure --project=SU_PROJECT_ID --platforms=android,ios \
     --android-package-name=com.julencas.aeromessenger \
     --ios-bundle-id=com.julencas.aeromessenger
   ```
   El último comando genera `lib/firebase_options.dart`, `android/app/google-services.json` y `ios/Runner/GoogleService-Info.plist`, además de ajustar plugins nativos. Importe `DefaultFirebaseOptions.currentPlatform` en `bootstrap.dart` si FlutterFire no lo hace automáticamente.
2. En **Authentication**, habilite Email/Password y Google. En Android registre SHA-1 y SHA-256 (`cd android && ./gradlew signingReport`) y descargue de nuevo `google-services.json`. En iOS añada el esquema `REVERSED_CLIENT_ID` que entrega Google.
3. Cree Firestore, Realtime Database y Storage en la misma región razonable. No use reglas de modo test.
4. Para App Check use Play Integrity en Android y App Attest/DeviceCheck en iOS. Durante desarrollo registre el token que imprime el proveedor debug; no lo confirme en Git. Después de verificar métricas, active enforcement para Functions, Firestore, RTDB, Storage y Auth.
5. Instale/despliegue backend:
   ```bash
   npm --prefix functions install
   npm --prefix functions run build
   firebase deploy --only functions
   firebase deploy --only firestore:rules,firestore:indexes,database,storage
   ```

### Push y APNs

En Apple Developer cree una clave APNs, súbala en Firebase **Cloud Messaging**, habilite Push Notifications y Background Modes/Remote notifications en Runner, y pruebe en dispositivo físico. En Android el canal de mensajes debe crearse con importancia alta mediante `flutter_local_notifications`. Registre cada token bajo `devices/{uid}/tokens`, actualícelo en `onTokenRefresh` y elimínelo al cerrar sesión. El payload de Functions contiene `chatId`/`messageId`; el manejador de apertura debe navegar a `/chats/:chatId`. Suprima la notificación foreground cuando ese chat sea la ruta activa y deduplique por `messageId`.

## Arquitectura y datos

La aplicación sigue `lib/features/<feature>/{domain,data,presentation}`; `lib/app` contiene router, tema/localización/bootstrap y `lib/core` utilidades/componentes. Los IDs de chat directo se calculan ordenando ambos UID. Firestore conserva mensajes históricos cuando se elimina una cuenta para mantener la conversación de la otra persona; el perfil se anonimiza, y Functions elimina username, datos privados, tokens y avatar.

Los documentos públicos `users` **no guardan correo**. `privateUsers` solo es accesible al propietario/backend; `searchUserByEmail` hace búsqueda exacta, respeta privacidad, limita frecuencia y devuelve campos públicos. `claimUsername` reserva y cambia nombres atómicamente. Los límites iniciales de Storage son avatar 10 MB, imagen 15 MB, vídeo 100 MB y audio 25 MB.

## Emuladores y comprobaciones

```bash
firebase emulators:start --only auth,functions,firestore,database,storage
firebase emulators:exec --only auth,firestore,database,storage "flutter test"
./scripts/check.sh
```

Las reglas cubren autenticación, pertenencia al chat, remitente, campos mutables, presencia propia, MIME/tamaño y archivos no sobrescribibles. Amplíe `emulator-tests` con `@firebase/rules-unit-testing` cuando conecte un project ID de pruebas.

## Traducciones, identificadores y secretos

- Edite `lib/app/localization/app_es.arb` y `app_en.arb`, ejecute `flutter gen-l10n`, y no edite la salida generada.
- Cambie el identificador provisional `com.julencas.aeromessenger` en `android/app/build.gradle.kts` (`namespace`/`applicationId`), paquete Kotlin, Xcode Runner (`PRODUCT_BUNDLE_IDENTIFIER`) y vuelva a ejecutar `flutterfire configure`.
- No confirme `GoogleService-Info.plist`, `google-services.json`, `firebase_options.dart`, `.firebaserc`, service accounts, `.env`, claves APNs, keystores ni tokens App Check de debug. Revise `.gitignore` antes de conectar el proyecto.

## Limitaciones conocidas / pasos externos

Sin un proyecto Firebase no se pueden validar credenciales, Google OAuth, entrega FCM/APNs ni despliegues. La UI navegable y los contratos/reglas/backend están incluidos; la integración de selección, compresión y subida multimedia debe validarse en dispositivos reales por diferencias de permisos/codecs. iOS no puede compilarse fuera de macOS. Antes de producción agregue pruebas Emulator Suite con dos usuarios reales, Crashlytics opcional, política/URL legal y pruebas de accesibilidad con los lectores de pantalla.
