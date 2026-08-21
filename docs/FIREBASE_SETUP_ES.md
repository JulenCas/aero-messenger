# Configuración de Firebase y bases de datos

> Esta configuración es opcional durante el desarrollo visual. El proyecto arranca con `flutter run` sin ninguna base de datos porque la inicialización remota está comentada en `lib/app/bootstrap.dart`. Complete esta guía únicamente cuando vaya a activar datos reales.

Esta guía conecta **Aero Messenger** con un proyecto Firebase nuevo. La aplicación usa dos bases de datos distintas:

- **Cloud Firestore**: perfiles, nombres únicos, chats, mensajes, dispositivos y preferencias.
- **Realtime Database**: presencia efímera y última conexión.

También necesita Authentication, Cloud Functions, Cloud Messaging y App Check. Los archivos se almacenan exclusivamente en Supabase Storage; consulte `supabase/README.md`. No cree colecciones de Firestore manualmente: Firestore crea una colección cuando la primera escritura válida llega desde la app o desde una Function.

## 1. Crear el proyecto y registrar las aplicaciones

1. Abra [Firebase Console](https://console.firebase.google.com/), pulse **Añadir proyecto** y elija un identificador definitivo.
2. En **Configuración del proyecto → Tus aplicaciones**, registre:
   - Android: `com.example.aero_messenger` mientras conserve el identificador provisional.
   - iOS: `com.example.aero_messenger` mientras conserve el bundle ID provisional.
3. Desde la raíz del repositorio ejecute:

   ```bash
   firebase login
   firebase login:list
   dart pub global activate flutterfire_cli
   flutterfire configure \
     --project=ID_DEL_PROYECTO \
     --platforms=android,ios \
     --android-package-name=com.example.aero_messenger \
     --ios-bundle-id=com.example.aero_messenger
   ```

4. `flutterfire configure` debe generar `lib/firebase_options.dart`, `android/app/google-services.json` y `ios/Runner/GoogleService-Info.plist`. Son configuraciones específicas del proyecto y están ignoradas por Git.
5. Inicialice Firebase con `DefaultFirebaseOptions.currentPlatform` en `lib/app/bootstrap.dart`:

   ```dart
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```

   Importe `package:aero_messenger/firebase_options.dart`. No sustituya este archivo por claves inventadas.

## 2. Activar Authentication

En **Build → Authentication → Sign-in method**:

1. Active **Correo electrónico/contraseña**.
2. Active **Google** y seleccione un correo de soporte.
3. Android: ejecute `cd android && ./gradlew signingReport`, añada SHA-1 y SHA-256 en la aplicación Android de Firebase y vuelva a descargar `google-services.json`.
4. iOS: añada a Runner el URL Scheme cuyo valor es `REVERSED_CLIENT_ID` en `GoogleService-Info.plist`.

El cliente crea la identidad con Firebase Auth. La callable `claimUsername` crea después los documentos `users/{uid}`, `privateUsers/{uid}` y `usernames/{usernameLower}` dentro de una transacción.

## 3. Crear Cloud Firestore

1. Vaya a **Build → Firestore Database → Crear base de datos**.
2. Seleccione **modo producción**, nunca modo prueba.
3. Elija una región cercana a los usuarios. Use la misma región para Functions cuando sea posible; cambiarla posteriormente puede requerir migración.
4. No añada documentos desde la consola. Despliegue reglas e índices:

   ```bash
   firebase use ID_DEL_PROYECTO
   firebase deploy --only firestore:rules,firestore:indexes
   ```

### Colecciones que se crearán

| Ruta | Escritor | Contenido y privacidad |
|---|---|---|
| `users/{uid}` | `claimUsername` y propietario para campos permitidos | Perfil público para usuarios autenticados; nunca contiene correo. |
| `privateUsers/{uid}` | Functions | Correo normalizado y preferencia de novedades; solo propietario/backend. |
| `usernames/{usernameLower}` | `claimUsername` | Reserva atómica case-insensitive; el cliente no puede escribir. |
| `chats/{chatId}` | Miembros | Chat directo, miembros, resumen, contadores y última lectura. |
| `chats/{chatId}/messages/{messageId}` | Miembro remitente | Texto o metadatos de imagen, vídeo y audio. |
| `devices/{uid}/tokens/{tokenId}` | Propietario | Tokens FCM y preferencias del dispositivo. |
| `rateLimits/{uid}_emailSearch` | `searchUserByEmail` | Marca interna de rate limiting; no accesible desde el cliente. |

Para un chat entre UID `ana` y `zoe`, el ID determinista será `ana_zoe`: se ordenan ambos UID y se unen con `_`. Esto impide crear dos conversaciones directas para la misma pareja.

### Índices

`firestore.indexes.json` configura el índice de chats por `memberIds` y `lastMessageAt`. El despliegue puede tardar varios minutos. Si Firestore devuelve `FAILED_PRECONDITION` con un enlace para crear un índice, compruebe primero que el índice ya esté declarado en el archivo; no cree índices ad hoc sin incorporarlos después al repositorio.

## 4. Crear Realtime Database para presencia

1. Vaya a **Build → Realtime Database → Crear base de datos**.
2. Elija una región adecuada y **modo bloqueado**.
3. Despliegue sus reglas:

   ```bash
   firebase deploy --only database
   ```

La app escribirá exclusivamente:

```text
presence/{uid}/connected
presence/{uid}/selectedStatus
presence/{uid}/lastChanged
presence/{uid}/lastSeen
```

Todos los usuarios autenticados pueden leer presencia, pero solo `auth.uid` puede escribir su propio nodo. `onDisconnect()` establece `connected: false` y timestamps del servidor cuando se pierde la conexión.

## 5. Almacenamiento de archivos

Firebase Storage no se activa ni se despliega. Todos los avatares y medios usan Supabase Storage siguiendo `supabase/README.md`.

## 6. Compilar y desplegar Cloud Functions

El proyecto necesita un plan que permita desplegar Functions y acceder a servicios externos de Google. Instale y despliegue:

```bash
npm --prefix functions install
npm --prefix functions run build
firebase deploy --only functions
```

Functions incluidas:

- `claimUsername`: reserva o cambia un username atómicamente.
- `searchUserByEmail`: búsqueda exacta privada, con App Check y rate limiting.
- `onMessageCreated`: envía FCM al destinatario y elimina tokens inválidos.
- `onUserDeleted`: elimina reserva, datos privados y tokens, y anonimiza el perfil. La limpieza de objetos Supabase requiere un proceso backend separado con credenciales de servidor; nunca se ejecuta con `service_role` desde Flutter.

Compruebe en Google Cloud Console que estén habilitadas las APIs que Firebase solicite durante el despliegue, normalmente Cloud Functions, Cloud Build, Artifact Registry, Eventarc y Cloud Run. La CLI suele ofrecer habilitarlas automáticamente.

## 7. Cloud Messaging y notificaciones

1. FCM queda disponible al registrar las aplicaciones Firebase.
2. iOS: en Apple Developer cree una clave APNs `.p8` y súbala en **Configuración del proyecto → Cloud Messaging → Configuración de app Apple**. Active las capacidades **Push Notifications** y **Background Modes → Remote notifications** en Xcode.
3. Android: confirme SHA-1/SHA-256 y que `POST_NOTIFICATIONS` está declarado. Android 13 o posterior requiere permiso en tiempo de ejecución.
4. Cada dispositivo debe registrar su token en `devices/{uid}/tokens/{tokenId}` y eliminarlo al cerrar sesión.

## 8. Activar App Check

1. Registre Android con **Play Integrity** e iOS con **App Attest** y fallback a DeviceCheck.
2. Durante desarrollo use los proveedores debug y registre los tokens en Firebase Console. Nunca confirme esos tokens.
3. Primero supervise métricas. Después active enforcement para Firestore, Realtime Database, Authentication y Functions.
4. Las callables sensibles ya usan `enforceAppCheck: true`; sin token válido devolverán `failed-precondition`.

## 9. Probar con Emulator Suite

La configuración de puertos está en `firebase.json`. Inicie todos los servicios:

```bash
firebase emulators:start --only auth,functions,firestore,database
```

O ejecute una suite y cierre automáticamente:

```bash
firebase emulators:exec --only auth,functions,firestore,database \
  "flutter test"
```

Use exclusivamente un project ID de desarrollo. Verifique al menos: usuario no autenticado rechazado, miembro autorizado, tercero sin acceso al chat, escritura de presencia ajena rechazada, MIME/tamaño inválido rechazado y username duplicado rechazado.

## 10. Verificación final

```bash
flutter pub get
flutter gen-l10n
dart format .
flutter analyze
flutter test
npm --prefix functions test
firebase deploy --only firestore:rules,firestore:indexes,database,functions
```

Después cree dos usuarios de prueba desde la app. Confirme en Firebase Console que el correo solo aparece en Authentication y `privateUsers`, que ambos usuarios comparten exactamente un chat, que presencia se actualiza al desconectar y que FCM abre `/chats/:chatId`.
