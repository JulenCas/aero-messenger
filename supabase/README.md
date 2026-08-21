# Supabase Storage para Aero Messenger

> Supabase no es necesario para iniciar la UI. Su inicialización y providers remotos permanecen comentados durante la fase UI-first; `flutter run` funciona sin URL ni clave. Siga esta guía cuando vaya a reactivar las subidas reales.

Supabase se usa **solo para archivos**. Firebase Authentication sigue siendo la única identidad; Firestore conserva perfiles, chats y mensajes; Realtime Database conserva presencia y FCM envía notificaciones.

## Configuración manual del Dashboard

1. Cree un proyecto en [Supabase Dashboard](https://supabase.com/dashboard).
2. En **Project Settings → API**, copie Project URL y la **Publishable key**. Nunca copie `service_role` al cliente Flutter.
3. Abra **Authentication → Third-party Auth → Firebase** y configure el Firebase Project ID `aero-messenger-715d7`.
4. Confirme que el proveedor acepta tokens con issuer `https://securetoken.google.com/aero-messenger-715d7` y audience `aero-messenger-715d7`.
5. Ejecute `migrations/202608070001_storage_and_direct_chats.sql` en **SQL Editor**. La migración crea:
   - `avatars`, público, 10 MB, JPEG/PNG/WebP.
   - `chat-media`, privado, 100 MB, MIME de imagen/vídeo/audio controlados.
   - `direct_chats`, que contiene únicamente los dos Firebase UID necesarios para RLS.
   - Políticas RLS de propietario y pertenencia al chat.
6. En **Storage**, compruebe que `avatars` aparece público y `chat-media` privado. No cambie `chat-media` a público para resolver errores.

La migración también fija límites de bucket. La app impone límites más precisos: imagen 15 MB, audio 25 MB, vídeo 100 MB y avatar 10 MB.

## Alternativa con Supabase CLI

La CLI es opcional. Si ya está instalada:

```bash
supabase --version
supabase link --project-ref SU_PROJECT_REF
supabase db push
```

Revise siempre el diff SQL antes de ejecutar un comando contra un proyecto remoto. Esta migración no necesita ninguna Firebase Function adicional ni una clave privada en Flutter.

## Ejecutar Flutter

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://SU_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxx
```

`Supabase.initialize` solicita el Firebase ID token actual mediante un callback. No se crea sesión de Supabase Auth, no se persiste el ID token y no deben llamarse `supabase.auth.signIn*`.

La API estándar `upload(File)` de `supabase_flutter` no expone progreso granular equivalente a `UploadTask`. El repositorio mantiene el contrato `0.0 → 1.0` y las fases preparing/uploading/sent/failed sin inventar APIs: para imágenes y audio informa inicio/fin; para vídeo pondera vídeo y miniatura. Un futuro transporte HTTP con progreso por bytes puede sustituir esta implementación detrás de la misma interfaz.

## Verificación de seguridad

Con tres usuarios Firebase, cree un chat para los dos primeros y confirme:

1. Ambos pueden insertar/leer `chat-media/{chatId}/...`.
2. El tercero recibe 403 al leer el objeto.
3. Un miembro no puede insertar bajo la carpeta UID del otro.
4. Solo el propietario puede actualizar o eliminar su objeto.
5. Un usuario solo puede modificar `avatars/{suUid}/...`.

Si Third-Party Auth no asigna el rol PostgreSQL `authenticated` en la versión de su proyecto, las políticas no se ejecutarán. No lo solucione abriendo buckets, desactivando RLS ni usando `service_role` en Flutter. Confirme primero en la documentación de su versión de Supabase el mapeo de rol para Firebase Third-Party Auth y configure el claim requerido de forma segura antes de producción.
