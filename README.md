# AURA — Incubadoras Inteligentes IoT · v1.1.0

App móvil Flutter (multiplataforma) + backend NestJS para gestionar incubadoras de plantas.
Construido siguiendo `mcd.md` (fuente de verdad), `integracion.md` (cambios) y `arranque.md` (este build inicial).

> **Branding:** AURA · Noxum Soluciones. Paquete Android `com.noxum.aura`, app `aura`.

---

## 1. Estructura del repositorio

```
AURA.1.1.0/
├── lib/                      # App Flutter (Clean + feature-first, MCD §2.3)
│   ├── main.dart             # entrypoint por defecto = MOCK
│   ├── main_mock.dart        # entorno MOCK  (sin conexiones)
│   ├── main_dev.dart         # entorno DEV   (backend real)
│   ├── main_prod.dart        # entorno PROD
│   ├── core/env/             # selección de entorno (mock/dev/prod)
│   ├── shared/               # ★ sistema de diseño + componentes (ley shared, MCD §9)
│   ├── domain/               # entidades + contratos de repositorio
│   ├── data/                 # mock/  (sin red) + remote/ (Dio→NestJS) + providers
│   └── features/             # auth, dashboard, devices, device_detail, subsystems,
│                             # charts, provisioning, notifications, profile, settings, offline
├── env/                      # configs por entorno para --dart-define-from-file
│   ├── dev.json              # URLs dev (localhost) — versionable
│   └── prod.json.example     # plantilla prod — copia a prod.json (NO se versiona)
├── backend/                  # API NestJS (MCD §12) + Prisma (Neon)
├── android/ ios/ web/ ...    # plataformas nativas (permisos BLE/cámara ya configurados)
├── mcd.md  integracion.md    # documentos de trabajo permanentes
└── arranque.md               # (uso único — ya ejecutado)
```

---

## 2. Tres entornos (dos modos de desarrollo + producción)

| Entorno | Entrypoint | Datos | Para qué |
|---|---|---|---|
| **MOCK** | `lib/main_mock.dart` | Simulados en memoria (seed) | Visualizar/desarrollar la UI **sin backend ni credenciales**. |
| **DEV** | `lib/main_dev.dart` | Backend NestJS real (credenciales) | Desarrollo contra el backend de desarrollo. |
| **PROD** | `lib/main_prod.dart` | Backend de producción | Builds de tienda. |

El selector vive en `lib/core/env/app_env.dart`. En MOCK, `EnvConfig.useMocks == true` y la capa de datos usa los repos `data/mock/`. En DEV/PROD usa `data/remote/` (Dio + WebSocket).

### 2.1 Correr en MOCK (recomendado para empezar — sin credenciales)
```bash
cd AURA.1.1.0
flutter pub get
flutter run -t lib/main_mock.dart
```
> `flutter run` a secas también funciona: `main.dart` por defecto arranca en MOCK.
> Usuario demo precargado: **demo@aura.app / demo1234** (ya viene escrito en el login en MOCK).
> Verás una cinta gris **MOCK** en la esquina superior.

### 2.2 Correr en DEV (contra el backend real)
1. Levanta el backend (sección 4) y deja sus URLs en `env/dev.json`
   (por defecto `http://10.0.2.2:3000` = `localhost` visto desde el emulador Android).
2. Ejecuta:
```bash
flutter run -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```
> Cinta naranja **DEV**. La app ahora hace login/datos reales contra NestJS.

### 2.3 Producción (PROD)
```bash
cp env/prod.json.example env/prod.json   # edita con tus URLs reales
flutter build appbundle -t lib/main_prod.dart --dart-define-from-file=env/prod.json   # Android
flutter build ipa       -t lib/main_prod.dart --dart-define-from-file=env/prod.json   # iOS
```
- PROD **no** muestra cinta de entorno.
- `env/prod.json` está en `.gitignore` (no se versiona).
- Detalle de publicación en tiendas: ver `implementation_apps.md` (en la raíz del repo padre).

---

## 3. ⚠ Credenciales requeridas — qué, dónde obtenerlas y dónde ponerlas

> **MOCK no requiere ninguna credencial.** Lo siguiente es solo para DEV/PROD (backend real).

### 3.1 En la APP Flutter (`env/dev.json` y `env/prod.json`)
La app solo necesita las **URLs del backend** (no maneja secretos de DB ni de terceros — eso vive en el backend, MCD §5.3).

| Clave | Qué es | Dónde se obtiene | Dónde se pone |
|---|---|---|---|
| `AURA_API_BASE_URL` | URL REST del backend | La que exponga tu NestJS (local: `http://10.0.2.2:3000/api/v1`; prod: tu dominio Railway) | `env/dev.json` / `env/prod.json` |
| `AURA_WS_BASE_URL` | URL WebSocket realtime | Igual host, esquema `ws`/`wss`, ruta `/realtime` | `env/dev.json` / `env/prod.json` |

### 3.2 En el BACKEND NestJS (`backend/.env`)
Copia `backend/.env.example` → `backend/.env` y rellena:

| Variable | Qué es | **Dónde obtenerla (exacto)** |
|---|---|---|
| `DATABASE_URL` | Cadena de conexión PostgreSQL | **Neon** → https://console.neon.tech → tu proyecto → pestaña **Connection Details** → copia el *connection string* (incluye `?sslmode=require`). |
| `JWT_ACCESS_SECRET` / `JWT_REFRESH_SECRET` | Secretos para firmar JWT | Genera tú mismo: `openssl rand -hex 32` (uno distinto para cada uno). |
| `JWT_ACCESS_TTL` / `JWT_REFRESH_TTL` | Vigencia de tokens | Fijos: `24h` y `30d` (MCD §5.1). |
| `MQTT_URL`, `MQTT_USERNAME`, `MQTT_PASSWORD` | Broker MQTT (telemetría ESP32) | **EMQX Cloud** → https://cloud.emqx.com → crea un *Serverless Deployment* (free) → **Connection** (host/puerto `8883` TLS) y **Authentication** (crea usuario/clave). |
| `FCM_PROJECT_ID`, `FCM_CLIENT_EMAIL`, `FCM_PRIVATE_KEY` | Credenciales push | **Firebase** → https://console.firebase.google.com → crea proyecto → ⚙ **Project settings** → **Service accounts** → *Generate new private key* (descarga el JSON; toma `project_id`, `client_email`, `private_key`). |
| `PORT`, `CORS_ORIGIN` | Servidor | A tu criterio (`3000`, `*` en dev). |

### 3.3 Para PUSH en el dispositivo (Firebase, lado app)
Cuando integres FCM en la app (paso pendiente, MCD §13):
- **Android:** descarga `google-services.json` desde Firebase (Project settings → tus apps → Android) y colócalo en `android/app/google-services.json`.
- **iOS:** descarga `GoogleService-Info.plist` y colócalo en `ios/Runner/GoogleService-Info.plist`.

### 3.4 Para publicar en tiendas (firma)
| Necesitas | Dónde |
|---|---|
| Cuenta **Google Play Console** ($25 único) | https://play.google.com/console |
| Cuenta **Apple Developer** ($99/año) | https://developer.apple.com |
| **Keystore Android** (firma) | Genera con `keytool`; referencia en `android/key.properties` (no versionar). |
| Certificados/Provisioning **iOS** | Xcode → Signing & Capabilities. |

> Regla de seguridad (MCD §5.3): **ninguna credencial de Neon/EMQX/Firebase vive en la app**. La app solo conoce las URLs del backend; el backend custodia los secretos.

---

## 4. Backend NestJS (DEV)

```bash
cd backend
cp .env.example .env          # rellena según §3.2
npm install
npm run prisma:generate
npm run prisma:migrate        # crea el esquema en Neon (MCD §3.2)
npm run seed                  # usuario demo@aura.app / demo1234 + 1 dispositivo
npm run start:dev             # API en http://localhost:3000/api/v1
```
Verifica: `GET http://localhost:3000/api/v1/health` → `{ "status": "ok" }`.

**Implementado en el scaffold:** auth (register/login JWT + argon2), devices (claim/list/get/rename/unbind/config con aislamiento por usuario → 403), telemetry (history/events), health + app/version, ValidationPipe + Helmet + Throttler.
**Pendiente (mismo patrón):** módulos `realtime` (WebSocket), `ingest` (consumidor MQTT EMQX), `alerts`/`events` push (FCM), particionado mensual de `telemetry` (SQL en `prisma/migrations`). Ver MCD §12, §13.

---

## 5. Despliegue de producción (resumen)

1. **Backend → Railway:** conecta el repo `backend/`, define las variables de §3.2 en Railway → Variables, ejecuta `prisma migrate deploy`. Obtén el dominio público.
2. **Broker → EMQX Cloud** productivo (TLS 8883).
3. **App → tiendas:** pon el dominio de Railway en `env/prod.json`, compila con `main_prod.dart` (§2.3) y sube `.aab`/`.ipa` (ver `implementation_apps.md`).
4. **Gate de versión:** `GET /api/v1/app/version` controla actualización forzada/opcional (MCD §11).

---

## 6. Estado de este arranque (qué quedó listo / pendiente)

✅ **App Flutter funcional en MOCK** — 20 pantallas con estados (cargando/vacío/error/datos/offline), tema claro+oscuro desde la primera pantalla, catálogo `shared` completo, navegación con bottom nav, datos demo en cada pantalla (sin pestañas vacías).
✅ **Sistema de 3 entornos** (mock/dev/prod) con selector y banner.
✅ **Capa de datos dual** — repos mock (sin red) + repos API (Dio) intercambiables por entorno.
✅ **Backend NestJS scaffold** — auth, devices, telemetry, health (extensible).
✅ **Branding AURA** en Android/iOS + permisos BLE/cámara/ubicación declarados.

⏳ **Requiere credenciales/cuentas tuyas** (no automatizable aquí): Neon, Railway, EMQX, Firebase (§3).
⏳ **Pendiente de integración** (decisiones del MCD, vía `integracion.md`): Apache ECharts para gráficas avanzadas (hoy se usa fl_chart), persistencia local Drift/SQLCipher, BLE/WiFi nativo real, FCM, módulos realtime/ingest del backend, hardening (cert pinning, ofuscación), CI/CD.

### Estado de verificación (Flutter 3.44.2 / Dart 3.12.2)
- ✅ `flutter pub get` — 111 dependencias resueltas.
- ✅ `flutter analyze` — **No issues found** (0 errores/warnings/infos).
- ✅ `flutter build web -t lib/main_mock.dart` — **compila y enlaza** la app completa.
- ✅ Corre ya en navegador: `flutter run -d chrome -t lib/main_mock.dart`.

> **Para Android/Windows en esta máquina:** activa el **Modo de desarrollador** de Windows
> (`start ms-settings:developers`) — Flutter lo exige para los symlinks de plugins — y conecta
> un teléfono (depuración USB) o inicia un emulador. Web (Chrome/Edge) no lo requiere.
>
> **Cambios durante la verificación:** se reemplazó `lucide_icons 0.257.0` (incompatible con
> Flutter 3.44: `IconData` ahora es `final class`) por un shim Material en `lib/shared/icons.dart`
> que conserva la API `LucideIcons.x`. Para volver a Lucide nativo, usar `lucide_icons_flutter`.
