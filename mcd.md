# MCD — Master Context Document

# Sistema IoT AURA — Incubadoras Inteligentes de Plantas

> **Estado:** Fuente de verdad absoluta (v1.0 — 2026-06-15).
> **Regla de oro:** El MCD manda siempre. Ninguna integración, actualización o decisión puede contradecir este documento sin modificarlo explícitamente primero (ver `integracion.md`).
> **Alcance del documento:** Sistema completo, con foco en la aplicación móvil Flutter multiplataforma. Todas las decisiones aquí están **tomadas y justificadas**, no planteadas como opciones.

---

## FASE 1 — Análisis del proyecto Flutter actual (insumo del MCD)

Antes de las decisiones, se documenta el análisis crítico del proyecto Flutter existente (`AURA.1.0.0/`). Postura: **toda decisión técnica del front actual es sospechosa por defecto**. Solo los colores y la intención de producto se conservan como insumo.

### 1.1 Inventario extraído

**Dependencias en uso** (`pubspec.yaml`, nombre interno del paquete: `antigravity`):
`flutter_riverpod 3.3.1`, `go_router 17.1.0`, `hive` + `hive_flutter`, `shared_preferences`, `flutter_blue_plus`, `flutter_ble_peripheral`, `wifi_iot`, `wifi_scan`, `network_info_plus`, `device_info_plus`, `battery_plus`, `fl_chart`, `google_fonts`, `lucide_icons`, `mobile_scanner`, `qr_flutter`, `permission_handler`.

**Paletas de color (DOS sistemas en conflicto):**

| Sistema | Archivo | Colores |
|---|---|---|
| Neón oscuro (en uso real) | `utils/app_colors.dart` | Fondo `#0F1117` / `#1A1D29`; verde neón `#39FF14`; cian `#00E5FF`; texto `#FFFFFF` / `#9CA3AF` / `#6B7280`; superficies blanco 5–10% alpha |
| Verde claro (legacy huérfano) | `utils/constants.dart` + `utils/theme.dart` | Verde `#2E7D32`; azul `#1E88E5`; fondo `#F5F5F5`; texto `#212121` |

**Pantallas existentes (24 archivos en `lib/screens/`):** Splash, Login, Home (dashboard), Menu, AppData, Graphs, Logs, DeviceProvisioning, Devices (tabs vacías), DeviceDetail, DeviceConfig, IncubatorData, QRScanner, Configuration, BluetoothSync, WifiConfig, UserConfig, Sponsors, Support.

**Componentes/widgets:** `CustomAppBar`, `BottomNavBar` (legacy, 3 tabs), `MainScaffold` (4 tabs activo), `DeviceCard`, `ChartWidget` (datos hardcodeados), `SensorWidget` (card con sparkline `fl_chart`).

**Navegación:** `go_router` con `ShellRoute` + `MainScaffold` (bottom nav: Config / Home / Usuario / Incubadoras).

**Estado:** Riverpod (`Provider`, `StateNotifierProvider`).

**Servicios:** `DualConnectionModule` (stubs `TODO`, prioriza WiFi y cae a BLE), `SyncEngine` (LWW, lógica comentada/`print`), `ConflictResolver` (Last-Write-Wins por timestamp), `LocalDbService` (Hive, 3 boxes), `NetworkService`, `MockSensorDB` (20 puntos `fl_chart` con seed fijo).

**Backend:** Inexistente. `local_backend` con `AuthUseCases` mock (credencial fija `demo@antigravity.com` / `123456`), `DeviceRepository` con 2 dispositivos hardcodeados. Cero llamadas reales a API.

**Subsistemas IoT que el front insinúa:** temperatura, humedad, pH, conductividad (EC), nivel de agua, iluminación (ciclo ON/OFF), bomba/riego, ventilación.

### 1.2 Veredicto crítico por área (Mantener / Reemplazar / Descartar)

| # | Decisión del front actual | Veredicto | Justificación |
|---|---|---|---|
| 1 | **Colores neón oscuros** (`app_colors.dart`) | **MANTENER** | Gustan y son on-brand (cultivo/tecnología). Se conservan como base del tema oscuro y se derivan tokens de tema claro (§9, §10). |
| 2 | Segunda paleta verde claro (`constants.dart`/`theme.dart`) | **DESCARTAR** | Duplicado huérfano que genera dos `AppTheme` con el mismo nombre. Se unifica todo en un único sistema de tokens. |
| 3 | **Flutter + Material 3** | **MANTENER** | Decisión multiplataforma válida (iOS/Android/Web). Alineado con el backlog (US-001→005). |
| 4 | **Riverpod** como gestor de estado | **MANTENER** | Correcto, testeable, sin `BuildContext`. Se estandariza con `Notifier`/`AsyncNotifier` (Riverpod 3). |
| 5 | **go_router** | **MANTENER** | Adecuado para rutas tipadas y deep-links de provisioning. |
| 6 | **Hive** como DB local | **REEMPLAZAR por Drift (SQLite)** | El historial de telemetría exige consultas por rango de fecha, agregaciones y pruning a 30 días. Hive (key-value) no resuelve esto eficientemente. Drift da SQL tipado y particionado lógico. Tokens sensibles pasan a `flutter_secure_storage`. |
| 7 | `shared_preferences` para token de auth | **REEMPLAZAR por `flutter_secure_storage`** | Tokens JWT y API keys no deben vivir en texto plano. `shared_preferences` queda solo para preferencias no sensibles (tema, idioma). |
| 8 | Forzado a **dark-only** (`themeMode: ThemeMode.dark`) | **REEMPLAZAR** | El sistema exige modo claro y oscuro con persistencia (§10). |
| 9 | **Backend mock** (`local_backend`, credencial fija, `MockSensorDB`) | **DESCARTAR** | Reemplazado por backend real (§12) + capa de datos con Dio y seed de demostración para primer arranque. |
| 10 | `DualConnectionModule` / `SyncEngine` / `ConflictResolver` (stubs y `print`) | **REEMPLAZAR** | La arquitectura de conectividad se redefine por completo en §4 (modelo QR + WiFi-primario + BLE-fallback). El concepto LWW se conserva pero refinado (telemetría inmutable, config con reloj). |
| 11 | `fl_chart` como única librería de gráficas | **REEMPLAZAR PARCIALMENTE** | `fl_chart` se conserva **solo** para sparklines nativos baratos en las cards. Las gráficas históricas, mapas de calor y drill-down se hacen con **Apache ECharts** vía `flutter_echarts` (§8), tal como exige el alcance. |
| 12 | Branding inconsistente (`antigravity`, `Antigravity`, `HydroTech`) | **DESCARTAR** | Se unifica todo a **AURA** (Noxum Soluciones). Nombre de paquete, títulos y assets. |
| 13 | `ChartWidget` con datos hardcodeados, `BottomNavBar` legacy, tabs vacías en `DevicesScreen` | **DESCARTAR** | Violan "nada vacío / sin datos". Se rehacen como componentes `shared` parametrizados. |
| 14 | Pantallas y flujos (Splash, Login, Dashboard, Detalle, QR, Config WiFi/BT, etc.) | **MANTENER COMO REFERENCIA DE INTENCIÓN** | La intención de producto es válida; la implementación se rehace bajo §6. |

### 1.3 Reconciliación de conflicto crítico (Prompt vs Backlog Fase 0)

El prompt define **conectividad QR-primaria + WiFi-primario + BLE solo como fallback**. El backlog Fase 0 define **emparejamiento BLE-primario (`AURA-[XXXX]`) + WiFi como canal de nube**. Son contradictorios. **Decisión vinculante del MCD (gana el prompt, enriquecido con el backlog):**

- El **QR de fábrica** es la identidad única e irrepetible y el **único** mecanismo de vinculación de propiedad (reemplaza el emparejamiento BLE abierto por proximidad, que no garantiza exclusividad ni anti-robo).
- El **WiFi + Internet** es el canal principal una vez registrado.
- El **BLE** cumple **dos** roles: (a) canal transitorio de *provisioning* durante el registro QR (entrega de credenciales WiFi), y (b) canal *fallback* de sincronización/comandos cuando el WiFi del dispositivo no tiene Internet, solo para dispositivos ya registrados en ese teléfono.
- Se conserva del backlog: autonomía del ESP32, motor de reglas **sin IA en V1**, persistencia en NVS, buffer de telemetría con backoff, deduplicación/auto-resolución de alertas, autenticación de dispositivo por API Key, JWT de usuario, retención indefinida de telemetría en nube.

---

## SECCIÓN 1 — Visión del producto y alcance

### 1.1 Propósito
**AURA** es un ecosistema IoT para **incubadoras inteligentes de plantas** (cultivo indoor con enfoque hidropónico) de Noxum Soluciones. Cada incubadora es un nodo físico autónomo (ESP32) que regula su microclima; la app móvil Flutter es la interfaz principal para configurar, monitorear y controlar las incubadoras, **funcionando al 100% offline** vía BLE y sincronizando a la nube vía WiFi.

### 1.2 Usuarios objetivo
- **Propietario / cultivador recreativo premium** (rol principal: `owner`). Compra una o varias incubadoras, las vincula a su cuenta y las gestiona.
- **Invitado** (rol `viewer`, V1.1): acceso de solo lectura compartido por el `owner`.
- **Soporte Noxum** (rol `support`, backend/portal interno): no opera dispositivos del cliente.

### 1.3 Dispositivos gestionados
Incubadoras AURA con núcleo **ESP32**, escalables en tamaño, con subsistemas: iluminación, ventilación, frecuencias sonoras, control de temperatura/humedad, bomba de riego y depósito de agua hidropónico (sensores temperatura, humedad, nivel de agua, pH, EC).

### 1.4 Qué hace el sistema (alcance V1)
- Vinculación de dispositivos por **QR único de fábrica**.
- Provisioning de WiFi a la incubadora desde la app.
- Monitoreo en tiempo real (WiFi y BLE) y control manual de subsistemas.
- Automatización por **reglas y umbrales** (sin IA).
- Historial local (≤ 30 días) e histórico ilimitado en nube.
- Gráficas interactivas y mapas de calor.
- Alertas push (nube) y locales (BLE).
- Multiplataforma: iOS, Android y Web (la app Flutter compila a las tres; el portal web de monitoreo es de solo lectura).

### 1.5 Qué NO hace (límites explícitos)
- **No hay IA / Machine Learning en V1** (reconocimiento de plagas, predicciones): es scope V2.
- **No hay control de actuadores desde el portal web** en V1 (solo lectura).
- **No gestiona pagos, e-commerce ni inventario de fábrica** (eso vive en el portal interno de Noxum, fuera de este MCD).
- **No soporta WiFi empresarial (WPA2-Enterprise)** en V1, solo doméstico (WPA2/WPA3-Personal y abierto).
- **No soporta multi-tenant entre cuentas**: un dispositivo pertenece a exactamente una cuenta `owner`.

---

## SECCIÓN 2 — Decisiones de arquitectura general

### 2.1 Capas del sistema (decididas)

```
┌──────────────────────────────────────────────────────────────┐
│  CLIENTES                                                      │
│  • App Móvil Flutter (iOS / Android / Web)  ← foco del MCD     │
│  • Portal Web React/Next.js (solo lectura, monitoreo)         │
└───────────────┬──────────────────────────────┬───────────────┘
                │ REST/HTTPS (JWT)              │ WebSocket (realtime)
┌───────────────▼──────────────────────────────▼───────────────┐
│  BACKEND CLOUD — NestJS (Node.js + TypeScript) en Railway     │
│  • API REST /api/v1  • Gateway WebSocket  • Servicio Alertas  │
│  • Servicio Auth (JWT)  • Evaluador de umbrales               │
└───────┬───────────────────────┬───────────────────┬──────────┘
        │ SQL                    │ MQTT(TLS) ingest   │ FCM
┌───────▼─────────┐   ┌──────────▼──────────┐  ┌─────▼─────────┐
│ Neon PostgreSQL │   │  EMQX (MQTT broker) │  │ Firebase FCM  │
│ (relacional +   │   │  ingestión ESP32    │  │ push          │
│ telemetría part.)│  └──────────▲──────────┘  └───────────────┘
└─────────────────┘              │ MQTT/TLS
                      ┌──────────┴──────────┐
                      │  DISPOSITIVO ESP32  │  (Edge, autónomo, reglas)
                      │  BLE  ←→ App         │
                      └─────────────────────┘
```

### 2.2 Decisiones definitivas

| Componente | Decisión | Justificación |
|---|---|---|
| **Frontend móvil** | Flutter (Dart 3.11+), Material 3 | Multiplataforma real iOS/Android/Web con un solo código; ya validado del front. |
| **Estado** | Riverpod 3 (`Notifier`/`AsyncNotifier`) | Testeable, sin `BuildContext`, code-gen opcional. |
| **Navegación** | go_router con `StatefulShellRoute` | Tabs con estado preservado + deep links de provisioning. |
| **HTTP** | Dio + interceptores (auth, retry, refresh) | Manejo central de errores y refresh token. |
| **Realtime cliente** | WebSocket (canal `socket.io`/`ws`) hacia backend | El cliente NO habla MQTT; el backend traduce MQTT→WebSocket. |
| **DB local** | Drift (SQLite) + `flutter_secure_storage` | Consultas por rango, pruning 30 días, tokens cifrados. |
| **Backend** | NestJS (Node + TS) en Railway | Mismo lenguaje que el portal web, modular, despliegue gratuito/barato. |
| **DB nube** | Neon PostgreSQL (serverless, free tier) | Exigido por el alcance; telemetría con particionado nativo por mes. |
| **Ingestión IoT** | MQTT sobre TLS vía EMQX | Estándar industrial IoT, bajo overhead, QoS para telemetría del ESP32. |
| **API cliente** | REST `/api/v1` versionada | Estable, cacheable, fácil de versionar. |
| **Push** | Firebase Cloud Messaging (FCM) | Único servicio para iOS y Android. |
| **Firmware** | ESP32, C/C++ (ESP-IDF/Arduino), reglas if-else, NVS, OTA | Nodo autónomo, future-proof (pines I2C/SPI, OTA). |

### 2.3 Arquitectura de la app (Clean + feature-first)
```
lib/
  app/            # bootstrap, router, theme provider
  core/           # constantes, errores, result<T>, extensiones, env
  shared/         # ★ TODO componente reutilizable (§9). Ley del MCD.
  data/           # dio client, drift db, dtos, mappers, repos impl
  domain/         # entidades, repos abstractos, casos de uso
  features/
    auth/  devices/  device_detail/  subsystems/  charts/
    provisioning/  sync/  notifications/  profile/  settings/  offline/
```
Regla: cada `feature` expone providers Riverpod; **ningún widget reutilizable vive fuera de `shared/`**.

---

## SECCIÓN 3 — Base de datos y persistencia

### 3.1 Motor en la nube: **Neon PostgreSQL**
Free tier inicial. Telemetría con **particionado declarativo por rango mensual** + índice **BRIN** sobre `time` (sustituye TimescaleDB, no disponible en Neon). Retención **indefinida** de telemetría (estratégica para IA V2).

### 3.2 Esquema relacional (nube)

```sql
-- USUARIOS Y AUTENTICACIÓN
CREATE TABLE users (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email         CITEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,              -- argon2id
  full_name     TEXT NOT NULL,
  email_verified BOOLEAN NOT NULL DEFAULT FALSE,
  role          TEXT NOT NULL DEFAULT 'owner', -- owner|viewer|support
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE refresh_tokens (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  revoked    BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE push_tokens (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  fcm_token  TEXT NOT NULL,
  platform   TEXT NOT NULL,                 -- ios|android|web
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, fcm_token)
);

-- DISPOSITIVOS
-- El QR de fábrica codifica: device_id + claim_secret (un solo uso) + serial.
CREATE TABLE devices (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  serial        TEXT UNIQUE NOT NULL,       -- impreso en el QR
  claim_secret  TEXT NOT NULL,              -- hash; valida posesión física del QR
  api_key_hash  TEXT NOT NULL,              -- el ESP32 se autentica con esto (MQTT/REST)
  owner_id      UUID REFERENCES users(id) ON DELETE SET NULL,
  name          TEXT,                       -- alias del usuario (p.ej. "Jardín Norte")
  model         TEXT NOT NULL DEFAULT 'AURA-M',
  firmware_ver  TEXT,
  claimed_at    TIMESTAMPTZ,
  wifi_ssid     TEXT,                        -- última red conocida (no la contraseña)
  last_seen_at  TIMESTAMPTZ,
  online        BOOLEAN NOT NULL DEFAULT FALSE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- CONFIGURACIÓN DE SUBSISTEMAS (versionada para resolución de conflictos)
CREATE TABLE device_configs (
  device_id     UUID PRIMARY KEY REFERENCES devices(id) ON DELETE CASCADE,
  config        JSONB NOT NULL,             -- ver §7 (umbrales, ciclos, etc.)
  version       BIGINT NOT NULL DEFAULT 1,  -- monótona, para LWW determinista
  updated_by    TEXT NOT NULL,              -- 'app'|'device'|'cloud'
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- TELEMETRÍA (particionada por mes; inmutable)
CREATE TABLE telemetry (
  device_id        UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
  time             TIMESTAMPTZ NOT NULL,    -- UTC
  temperature      REAL, humidity REAL, water_level REAL,
  ph               REAL, ec REAL,
  pump_on          BOOLEAN, fan_on BOOLEAN, light_on BOOLEAN,
  PRIMARY KEY (device_id, time)
) PARTITION BY RANGE (time);
-- Particiones mensuales creadas por job; BRIN sobre time.
CREATE INDEX ON telemetry USING BRIN (time);

-- EVENTOS Y ALERTAS
CREATE TABLE events (
  id         BIGSERIAL PRIMARY KEY,
  device_id  UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
  time       TIMESTAMPTZ NOT NULL DEFAULT now(),
  type       TEXT NOT NULL,    -- PUMP_ON, FAN_ON, LIGHT_ON, ERROR_SENSOR_*, WIFI_*, BOOT, CONFIG_RESET_DEFAULTS...
  severity   TEXT NOT NULL,    -- info|warning|error
  message    TEXT NOT NULL
);

CREATE TABLE alerts (
  id           BIGSERIAL PRIMARY KEY,
  device_id    UUID NOT NULL REFERENCES devices(id) ON DELETE CASCADE,
  parameter    TEXT NOT NULL,        -- temperature|humidity|water_level|sensor_*
  status       TEXT NOT NULL,        -- active|resolved|auto_resolved
  opened_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  closed_at    TIMESTAMPTZ,
  resolution_note TEXT
);
```

### 3.3 Esquema local (Drift / SQLite en el dispositivo móvil)
Espejo reducido, **máximo 30 días** de histórico:
- `devices` (id, serial, name, model, firmware_ver, online, last_seen_at).
- `telemetry_local` (device_id, time, temperature, humidity, water_level, ph, ec, pump_on, fan_on, light_on) — **pruning automático > 30 días**.
- `events_local` (≤ 90 días, alineado con backlog US-013).
- `alerts_local`.
- `device_configs_local` (config JSON, version, dirty BOOLEAN, source).
- `outbox` (cola offline: id, device_id, action, payload JSON, created_at, status `pending|sent|failed`, attempts) — patrón **Outbox** que reemplaza al `pending_sync_box` de Hive.

### 3.4 Sincronización local↔nube
- **Estrategia offline-first:** la UI lee SIEMPRE de Drift; la red actualiza Drift; la UI reacciona vía streams de Drift. Nunca se bloquea la UI esperando red.
- **Escrituras:** patrón Outbox. Toda intención del usuario se persiste en `outbox` con estado `pending` y se aplica optimistamente a la UI; el `SyncEngine` la envía cuando hay canal (WiFi→REST; BLE→GATT).
- **Lecturas:** al recuperar WiFi, *delta sync* por `updated_at`/`version`; la telemetría se descarga por rango faltante.
- **Resolución de conflictos** (refina el LWW del front, ver §14.3):
  - **Telemetría:** inmutable, append-only; la nube es autoridad. No hay conflicto.
  - **Config de subsistemas:** **versión monótona** (`version` en `device_configs`) como árbitro determinista en lugar de timestamps de relojes desincronizados. Gana la `version` mayor; empate ⇒ gana `device` (el firmware es la verdad física del actuador).
  - **Estado de actuadores:** el dispositivo es siempre autoridad (refleja la realidad física).

---

## SECCIÓN 4 — Sincronización y conectividad del dispositivo IoT

### 4.1 Modelo de canales (decisión vinculante)
- **Canal principal:** WiFi + Internet. Tras el registro, el ESP32 publica telemetría por MQTT/TLS y la app consulta vía REST/WebSocket.
- **Canal de provisioning (transitorio):** BLE GATT durante el registro QR, para entregar credenciales WiFi.
- **Canal fallback:** BLE, **solo** cuando el WiFi del dispositivo no tiene Internet, y **solo** para dispositivos ya registrados en ese teléfono. Permite sincronizar datos acumulados y enviar comandos de configuración.

### 4.2 Registro inicial del dispositivo (vinculación por QR)
1. El dispositivo trae un **QR único e irrepetible** generado en fábrica. El QR codifica un payload firmado: `{ serial, device_id, claim_secret }` (`claim_secret` de un solo uso).
2. El usuario escanea el QR en la app (pantalla `QRScanner`).
3. La app llama `POST /api/v1/devices/claim { serial, claim_secret }`:
   - Si el dispositivo **no tiene `owner_id`** → se asocia a la cuenta del usuario, se invalida `claim_secret` y se genera/asocia la `api_key` del dispositivo. **200 OK**.
   - Si **ya tiene `owner_id` distinto** → **409 Conflict** (`DEVICE_ALREADY_CLAIMED`): "Este dispositivo ya está vinculado a otra cuenta. Contacta a soporte para transferir la propiedad."
4. La app inicia **provisioning WiFi por BLE**: se conecta al GATT del ESP32 (`AURA-[XXXX]` por MAC), envía SSID+contraseña por una característica cifrada; el ESP32 intenta conectar (≤ 15 s) y responde `WiFi: [SSID] ✅` o error.
5. Tras conexión exitosa, el dispositivo aparece en el Dashboard como **Conectado/Online** y **se comunica por Internet (WiFi)** en adelante.

### 4.3 Sincronización regular
- Canal principal WiFi+Internet (REST + WebSocket realtime).
- La sincronización **puede iniciarse re-escaneando el QR** del dispositivo en cualquier momento (acción "Sincronizar ahora"): el QR actúa como **autenticador de posesión**; sin él, otra persona no puede forzar sincronización ni reconfigurar el equipo.
- Telemetría en tiempo real: WebSocket push desde backend (origen MQTT del ESP32). Frecuencia de muestreo del firmware: 60 s a nube; 5 s por BLE en detalle activo.

### 4.4 Modo Bluetooth (fallback)
- **Activación:** solo cuando el WiFi del dispositivo no tiene Internet (el ESP32 anuncia BLE; la app detecta ausencia de telemetría reciente en nube).
- **Restricción:** solo dispositivos previamente registrados en ese teléfono (el `device_id` claimed se guarda en Drift; se valida contra el GATT).
- **Protocolo de datos BLE (GATT):**
  - Servicio `AURA-SVC` (UUID propietario). Características:
    - `TELEMETRY` (notify): paquete binario `{seq, ts_rel, temp, hum, water, ph, ec, flags}`.
    - `COMMAND` (write, cifrada): `{cmd, params}` (set umbrales, ciclo luz, toggles).
    - `CONFIG` (read/write): snapshot de configuración + `version`.
    - `BUFFER_DUMP` (notify): vaciado por lotes de telemetría acumulada offline (FIFO, máx. 200 registros, alineado backlog US-011).
- **Seguridad del canal BLE:** emparejamiento con **LE Secure Connections (pairing numérico/passkey)** + cifrado de payload de comandos con clave derivada del `claim_secret` (la app la posee tras claim; un teléfono no autorizado no puede emitir comandos válidos aunque escuche el GATT).
- **Límites en modo offline:** se permite leer telemetría/estado, cambiar umbrales y ciclos, y volcar buffer. **No** se permite: re-claim (cambio de propietario), actualizaciones OTA, ni ver histórico > el buffer local.

### 4.5 Seguridad del sistema de conectividad
- **Exclusividad por QR:** `claim_secret` de un solo uso garantiza que solo quien posee físicamente el equipo (ve el QR) puede vincularlo. Tras el primer claim, el secreto se invalida.
- **Uso del QR desde otra cuenta:** `409 DEVICE_ALREADY_CLAIMED`; la transferencia requiere flujo de soporte (`POST /api/v1/devices/{id}/transfer`, validado por Noxum).
- **Tokens del dispositivo:** la `api_key` del ESP32 se guarda hasheada en nube; es **rotable** (`POST /api/v1/devices/{id}/rotate-key`) y **revocable** (al des-vincular). Expira si el dispositivo permanece > 180 días sin `last_seen_at` y requiere re-provisioning.
- **JWT de usuario:** access 24 h + refresh 30 d (§5).

---

## SECCIÓN 5 — Autenticación, seguridad y gestión de usuarios

### 5.1 Autenticación (decisión)
- **Auth propio JWT** (no Firebase Auth): access token **24 h** + refresh token **30 d** (rotación silenciosa vía interceptor Dio). Alineado backlog US-017/US-020.
- **Hashing:** **argon2id** server-side (nunca texto plano).
- **Cuenta unificada** app móvil ↔ portal web.
- **Verificación de email** obligatoria para vincular dispositivos o ver datos en nube.
- **Biometría en móvil:** `local_auth` desbloquea el reingreso a la app (Face ID / huella) protegiendo el refresh token en `flutter_secure_storage`. No reemplaza el login server-side; lo agiliza.

### 5.2 Pantallas de cuenta
- **Login:** email + contraseña; errores inline (401 → "Credenciales incorrectas"); enlace a recuperación y registro.
- **Registro:** nombre, email, contraseña (≥ 8 chars alfanumérica); 409 si email existe → "Este correo ya está registrado. ¿Olvidaste tu contraseña?".
- **Recuperación de contraseña:** `POST /api/v1/auth/forgot` envía email con token de un solo uso (15 min) → pantalla de nueva contraseña.

### 5.3 Seguridad de datos
- **En tránsito:** TLS 1.2+ en todo (HTTPS REST, WSS, MQTTS, BLE cifrado).
- **En reposo:** contraseñas argon2id; tokens/API keys hasheados en nube; tokens del cliente en Keystore/Keychain vía `flutter_secure_storage`.
- **Aislamiento por cuenta:** todo endpoint filtra por `user_id`; acceso a dispositivo de otra cuenta → **403** (backlog US-020).

### 5.4 Roles
`owner` (control total de sus dispositivos), `viewer` (solo lectura, compartido — V1.1), `support` (interno Noxum, sin control de actuadores del cliente).

### 5.5 Privacidad y permisos del móvil
Permisos solicitados **just-in-time** con explicación previa: Cámara (escaneo QR), Bluetooth + Bluetooth Scan/Connect (BLE), Ubicación (requerida por Android para escaneo BLE/WiFi), Notificaciones (push), red WiFi. Política de privacidad accesible desde Ajustes y Onboarding.

---

## SECCIÓN 6 — Pantallas y flujos de la aplicación móvil

Notación de estados por pantalla: **L** loading · **E** vacío · **D** con datos · **X** error · **OFF** comportamiento offline.

| # | Pantalla | Ruta | Propósito | Componentes (todos `shared/`) | Acciones → destino | Estados |
|---|---|---|---|---|---|---|
| 1 | **Splash / Onboarding** | `/` | Branding AURA, decide sesión; onboarding primera vez (3 slides + permisos) | Logo animado, `PrimaryButton`, page indicators | Sesión válida → `/home`; si no → `/login` | L,D |
| 2 | **Login** | `/login` | Autenticación | `AppTextField`, `PrimaryButton`, `InlineError` | Login OK → `/home`; "Crear cuenta" → `/register`; "Olvidé" → `/forgot` | L,D,X |
| 3 | **Registro** | `/register` | Crear cuenta | `AppTextField` (x3), `PrimaryButton` | OK → pantalla "verifica tu correo"; 409 inline | L,D,X |
| 4 | **Recuperar contraseña** | `/forgot` | Reset por email | `AppTextField`, `PrimaryButton` | Envío OK → confirmación | L,D,X |
| 5 | **Dashboard principal** | `/home` | Estado global de todas las incubadoras | `DeviceCard` (lista), `StatusBadge`, `AlertBanner`, `EmptyState`, `AppBarAura` | Card → `/device/:id`; FAB QR → `/qr-scanner`; campana → `/notifications` | L,E,D,X,OFF |
| 6 | **Listado/Gestión de dispositivos** | `/devices` | Administrar incubadoras (renombrar, des-vincular) | `DeviceCard`, `ContextMenu`, `EmptyState` | Card → `/device/:id`; "+" → `/qr-scanner`; menú → renombrar/desvincular | L,E,D,X,OFF |
| 7 | **Detalle del dispositivo** | `/device/:id` | Tiempo real + acceso a subsistemas | `SensorCard`(+sparkline), `SubsystemTile`, `ConnectivityChip`(WiFi/BLE/Offline), `StatusBadge` | Subsistema → `/device/:id/subsystem/:key`; gráficas → `/device/:id/charts`; config → `/device/:id/config`; specs → `/device/:id/info` | L,E,D,X,OFF |
| 8 | **Escaneo QR (registro/sync)** | `/qr-scanner` | Vincular o sincronizar por QR | `QrScannerView`, overlay marco, `PrimaryButton` | QR nuevo → flujo claim+provisioning → `/device/:id`; QR conocido → "Sincronizar ahora" | L,D,X |
| 9 | **Provisioning WiFi** | `/device/:id/wifi` | Enviar credenciales WiFi por BLE | `WifiNetworkTile`, `AppTextField`(pass), `PrimaryButton`, `StepIndicator` | Conexión OK → `/device/:id`; bloquea si no hay BLE activo | L,E,D,X,OFF |
| 10 | **Control manual de subsistema** | `/device/:id/subsystem/:key` | Operar manualmente un subsistema | `AppSlider`, `AppToggle`, `SegmentedControl`, `StatusBadge` | Comando → outbox/optimista; toggle Auto/Manual | L,D,X,OFF |
| 11 | **Configuración de automatizaciones** | `/device/:id/config` | Umbrales, ciclos, reglas | `RangeSlider`, `TimePickerField`, `AppTextField`, `PrimaryButton`, `InlineError` | Guardar → outbox; validación min<max inline | L,D,X,OFF |
| 12 | **Gráficas / históricos** | `/device/:id/charts` | Visualización avanzada + mapa de calor | `EChartsPanel`, `RangeSelector`, `MetricChips`, `Heatmap` | Cambiar rango/métrica; drill-down; export CSV | L,E,D,X,OFF |
| 13 | **Specs del dispositivo** | `/device/:id/info` | Ficha técnica, sensores, firmware, OTA | `InfoRow`, `SensorStatusTile`, `PrimaryButton`(OTA), `Timeline` | Buscar/aplicar OTA (solo WiFi) | L,D,X,OFF |
| 14 | **Notificaciones y alertas** | `/notifications` | Centro de alertas | `AlertCard`, `FilterChips`, `EmptyState` | "Marcar resuelta"; tap → `/device/:id` | L,E,D,X,OFF |
| 15 | **Log de eventos** | `/device/:id/logs` | Historial cronológico de eventos | `EventRow`, `FilterChips`, `EmptyState` | Filtrar; export | L,E,D,X,OFF |
| 16 | **Perfil de usuario** | `/profile` | Datos, contraseña, 2FA, sesiones | `InfoRow`, `AppTextField`, `AppToggle`, `PrimaryButton` | Guardar; cerrar sesión; cerrar otras sesiones | L,D,X |
| 17 | **Ajustes globales** | `/settings` | Tema, idioma, notificaciones, privacidad, soporte | `SettingTile`, `ThemeModeSelector`, `AppToggle` | Tema → claro/oscuro/sistema; soporte → `/support` | D |
| 18 | **Soporte** | `/support` | Contacto y solicitud de mantenimiento | `ContactTile`, `AppDropdown`, `AppTextField`, `PrimaryButton` | Enviar solicitud; canales (tel/email/chat) | L,D,X |
| 19 | **Modo offline** | overlay/route `/offline` | Estado degradado sin conexión | `OfflineBanner`, `EmptyState`, `LastSyncChip` | Reintentar; ir a BLE | OFF |
| 20 | **Acerca de / Datos de la app** | `/about` | Versión, licencias, legal | `InfoRow`, `PrimaryButton` | Buscar updates (§11); legal | D |

> **Regla anti-vacío (global):** toda pantalla con lista define explícitamente su `EmptyState` con copy y CTA. Toda llamada define su `X` (error) con mensaje y reintento. El primer arranque inyecta **datos de demostración seedeados** para que ninguna pantalla aparezca vacía sin propósito.

---

## SECCIÓN 7 — Subsistemas del dispositivo IoT y sus controles

Cada subsistema define **Automatización** (reglas), **Control manual** y **Estado en tiempo real**. La configuración vive en `device_configs.config` (JSONB en nube / JSON en NVS del ESP32 / Drift local).

### 7.1 Iluminación
- **Automatización:** ciclo único diario ON/OFF (V1). Campos: `light.startHour` (HH:mm), `light.hoursOn` (default 18), `light.hoursOff` (default 6), `light.intensity` (0–100% PWM), `light.spectrum` (`full|veg|bloom`). Reloj por NTP; sin WiFi opera en tiempo relativo al arranque (`SIN_NTP`).
- **Control manual:** toggle ON/OFF, slider intensidad, selector de espectro. Toggle Auto/Manual.
- **Estado RT:** `light_on`, intensidad actual, espectro, fuente (auto/manual), próxima transición.

### 7.2 Ventilación
- **Automatización:** histéresis 2°C fija (V1) sobre `temp.max`. Campos: `fan.speed` (0–100%), `fan.tempThreshold` (= `temp.max`), `fan.co2Threshold` (V1.1, opcional). Enciende a > max, apaga a ≤ max−2.
- **Control manual:** toggle, slider velocidad.
- **Estado RT:** `fan_on`, velocidad, disparador (temp/CO2/manual).

### 7.3 Frecuencias sonoras (estimulación acústica)
- **Automatización:** programación de barridos por horario. Campos: `sound.enabled`, `sound.frequencyHz` (default 1000), `sound.waveform` (`sine|square`), `sound.intensity` (0–100%), `sound.schedule` (lista de bloques HH:mm–HH:mm).
- **Control manual:** toggle, slider de frecuencia (200–5000 Hz), slider intensidad.
- **Estado RT:** `sound_on`, frecuencia e intensidad actuales, bloque activo.

### 7.4 Temperatura y humedad
- **Automatización:** umbrales `temp.min`/`temp.max` (default 18–28°C), `humidity.min`/`humidity.max` (default 40–80%). Riego por humedad: ciclo (default 5 min) + cooldown (default 10 min); **no riega si nivel de agua < umbral** (protección de bomba en seco).
- **Control manual:** disparo manual de bomba (respetando bloqueo por agua baja).
- **Estado RT:** `temperature`, `humidity`, `water_level`, `ph`, `ec`, `pump_on`. Lecturas inválidas (NaN / fuera de rango físico) → no actúa, registra `ERROR_SENSOR_*`, emite alerta.

### 7.5 Depósito de agua / hidroponía (sensores)
- **Automatización (alerta):** `water.min` (default 20%). Bajo umbral → evento `AGUA_NIVEL_BAJO` + alerta; al reponer → `AGUA_NIVEL_OK`.
- **Control manual:** ninguno directo (es depósito físico); recordatorio de relleno.
- **Estado RT:** `water_level`, `ph`, `ec`.

> **Sensores V1 mandatorios:** temperatura, humedad, nivel de agua. **Incluidos por enfoque hidropónico y referencia del front:** pH, EC. Modelos: **SHT31** (temp+humedad, I2C), sensor **ultrasónico** de nivel, sondas **pH** y **EC** analógicas. (Modelos exactos a confirmar por hardware; no bloquea la app.)

---

## SECCIÓN 8 — Visualización de datos y gráficas

### 8.1 Librería (decisión)
- **Apache ECharts** vía `flutter_echarts` (render en WebView) para todas las gráficas históricas, mapas de calor, drill-down y rangos. Cumple el requisito explícito del alcance ("Apache ECharts o equivalente con alta interactividad").
- **fl_chart** se conserva **solo** para *sparklines* nativos ligeros dentro de `SensorCard` (rendimiento, sin WebView).

### 8.2 Gráficas por subsistema/métrica
- **Temperatura / Humedad:** línea temporal con banda de umbral min/max sombreada.
- **Nivel de agua:** área temporal con marca de umbral mínimo.
- **pH / EC:** línea con zona objetivo.
- **Estados de actuadores (bomba/ventilador/luz):** timeline de barras (step).

### 8.3 Mapas de calor (obligatorios)
- **Dimensiones:** eje X = **hora del día (0–23)**, eje Y = **día** (en el rango), color = valor de la métrica seleccionada (temperatura/humedad por defecto).
- **Config visual:** escala de color secuencial sobre la paleta AURA (cian→verde→ámbar→rojo según umbrales), leyenda interactiva, tooltip con valor/celda, selección de métrica.

### 8.4 Interactividad
Zoom y pan (`dataZoom`), drill-down (mes→semana→día→hora), selección de rangos temporales, tooltips detallados (`trackball`), toggle de series por leyenda.

### 8.5 Tiempo real en gráficas
La vista "Tiempo real" recibe puntos por WebSocket (WiFi) o BLE notify y los **appendea** al stream de ECharts (ventana deslizante). Al perder conexión, congela con `LastSyncChip`.

### 8.6 Rangos de visualización
Tiempo real · Últimas horas · Día · Semana · Mes. Default **7 días** (alineado backlog US-005/US-016). Fuente: Drift local (≤30 d) unificado con nube (histórico ilimitado), priorizando datos locales donde existan ambos.

---

## SECCIÓN 9 — Sistema de diseño y componentes compartidos

> **LEY DEL MCD:** todo componente reutilizable vive en `lib/shared/`. Si se actualiza un componente `shared`, toda la app refleja el cambio automáticamente. Ningún color, tamaño o espaciado se escribe "a mano" en una pantalla: se consume desde los tokens del tema.

### 9.1 Paleta de colores (tokens) — base neón del front conservada

**Tema oscuro (base, conservado del front):**
| Token | Valor | Uso |
|---|---|---|
| `bg.base` | `#0F1117` | Fondo principal |
| `bg.elevated` | `#1A1D29` | Superficies elevadas |
| `surface` | `#FFFFFF @ 5%` | Cards |
| `border` | `#FFFFFF @ 10%` | Bordes sutiles |
| `accent.primary` | `#39FF14` (verde neón) | Acción principal, estado óptimo |
| `accent.secondary` | `#00E5FF` (cian) | Métricas secundarias, info |
| `text.primary` | `#FFFFFF` | Texto principal |
| `text.secondary` | `#9CA3AF` | Texto secundario |
| `text.muted` | `#6B7280` | Texto deshabilitado |
| `status.warning` | `#FFB020` | Alerta moderada |
| `status.danger` | `#FF4D4D` | Crítico/fuera de rango |
| `status.success` | `#39FF14` | OK |

**Tema claro (derivado, coherente con la marca verde):**
| Token | Valor |
|---|---|
| `bg.base` | `#F4F6F8` |
| `bg.elevated` | `#FFFFFF` |
| `surface` | `#FFFFFF` |
| `border` | `#000000 @ 8%` |
| `accent.primary` | `#1FA31F` (verde profundo legible) |
| `accent.secondary` | `#0094C6` (cian profundo) |
| `text.primary` | `#0F1117` |
| `text.secondary` | `#4B5563` |
| `text.muted` | `#9CA3AF` |
| `status.warning` | `#B26A00` · `status.danger` `#C62828` · `status.success` `#1FA31F` |

> El verde neón `#39FF14` se usa puro en oscuro (gusta, on-brand); en claro se baja a `#1FA31F` por contraste WCAG AA sobre fondos claros.

### 9.2 Tipografía
- **Fuente:** **Inter** (vía `google_fonts`, conservada del front).
- Escala: `display` 32/bold · `h1` 24/bold · `h2` 20/semibold · `title` 16/semibold · `body` 14/regular · `caption` 12/regular · `overline` 10/medium (tracking 1.2). Color por token según jerarquía.

### 9.3 Espaciados, bordes, radios
- **Espaciado base 4:** `xs 4 · sm 8 · md 12 · lg 16 · xl 24 · 2xl 32`.
- **Radios:** `sm 8 · md 12 · lg 16 · pill 999`. Default de cards/inputs/botones: **12** (conservado del front).
- **Bordes:** 1px `border` token; foco: 2px `accent.primary`.

### 9.4 Catálogo de componentes `shared/` (obligatorios)
Botones: `PrimaryButton`, `SecondaryButton`, `IconActionButton`. Inputs: `AppTextField`, `AppDropdown`, `AppSlider`, `RangeSlider`, `AppToggle`, `SegmentedControl`, `TimePickerField`. Contenedores: `AppCard`, `GlassCard`, `Section`. Datos/estado: `SensorCard`, `StatusBadge`, `ConnectivityChip`, `AlertBanner`, `AlertCard`, `EventRow`, `LastSyncChip`. Gráficas: `EChartsPanel`, `Heatmap`, `Sparkline`, `RangeSelector`, `MetricChips`. Navegación/estructura: `AppBarAura`, `AuraBottomNav`, `MainScaffold`, `ContextMenu`. Estados transversales: `LoadingState`, `EmptyState`, `ErrorState` (los tres obligatorios en cada lista/pantalla async). Feedback: `AppSnackbar`, `AppModal`, `ConfirmDialog`, `StepIndicator`. Específicos: `DeviceCard`, `SubsystemTile`, `QrScannerView`, `WifiNetworkTile`, `SensorStatusTile`, `InfoRow`, `Timeline`.

### 9.5 Animaciones y transiciones
- Transición de ruta: fade-through 250 ms.
- Splash: fade+slide (conservado).
- Cards: elevación al press; toggles animados 150 ms.
- Estados de carga: shimmer en `LoadingState`.

### 9.6 Iconografía
**Lucide** (`lucide_icons`, conservado del front) como set único. Tamaños 16/20/24. Color por token.

---

## SECCIÓN 10 — Modo oscuro y modo claro

- **Implementación:** `ThemeData` para claro y oscuro generados desde una única fuente de tokens (`AuraTheme` en `shared/theme/`). `MaterialApp.router(theme:, darkTheme:, themeMode:)` controlado por `themeModeProvider` (Riverpod).
- **Tokens:** §9.1 (dos juegos completos). Acceso vía `Theme.of(context).extension<AuraColors>()` (ThemeExtension), nunca colores literales en pantallas.
- **Persistencia:** preferencia en `shared_preferences` (`theme_mode`: `light|dark|system`). Default **system**.
- **Control del tema:** vive en **Ajustes globales** (`/settings` → `ThemeModeSelector`).
- **Adaptación automática:** todos los componentes `shared` consumen tokens ⇒ cambian de tema sin tocar pantallas. **Desde la primera pantalla** (Splash/Login) ambos temas funcionan (regla de arranque §arranque).

---

## SECCIÓN 11 — Actualizaciones de la aplicación móvil

- **Distribución:** App Store (iOS) y Google Play (Android); Web por despliegue continuo.
- **Versionado semántico** `MAJOR.MINOR.PATCH(+build)`.
- **Chequeo de versión:** al iniciar, `GET /api/v1/app/version` devuelve `{minSupported, latest, url}`.
  - `current < minSupported` → **actualización forzada** (modal bloqueante con CTA a la tienda).
  - `minSupported ≤ current < latest` → **actualización opcional** (banner descartable + aviso en `/about`).
- **Comunicación al usuario:** changelog en `/about`; el modal forzado explica el motivo.

---

## SECCIÓN 12 — Backend y API

### 12.1 Tecnología (decisión)
**NestJS** (Node.js + TypeScript) en **Railway**. Módulos: `auth`, `users`, `devices`, `telemetry`, `alerts`, `events`, `realtime` (WebSocket gateway), `ingest` (consumidor MQTT de EMQX).

### 12.2 Protocolos
- **Cliente ↔ backend:** REST `/api/v1` (JSON) + **WebSocket** (WSS) para tiempo real.
- **ESP32 ↔ backend:** **MQTT sobre TLS** (broker EMQX). Decisión tomada sobre la duda abierta del backlog (REST vs MQTT): MQTT por eficiencia/escala IoT.
- **Push:** FCM.

### 12.3 Endpoints principales (por dominio)
- **Auth:** `POST /auth/register` · `POST /auth/login` · `POST /auth/refresh` · `POST /auth/forgot` · `POST /auth/reset` · `POST /auth/logout`.
- **Users:** `GET /me` · `PATCH /me` · `PUT /me/push-token` · `GET /me/sessions` · `DELETE /me/sessions/:id`.
- **Devices:** `POST /devices/claim` · `GET /devices` · `GET /devices/:id` · `PATCH /devices/:id` (renombrar) · `DELETE /devices/:id` (desvincular) · `POST /devices/:id/transfer` · `POST /devices/:id/rotate-key` · `POST /devices/:id/sync` (QR re-auth) · `POST /devices/:id/ota`.
- **Config:** `GET /devices/:id/config` · `PUT /devices/:id/config` (incrementa `version`).
- **Telemetría:** `GET /devices/:id/telemetry?from&to&bucket` (paginado) · `GET /devices/:id/telemetry/latest`.
- **Eventos/Alertas:** `GET /devices/:id/events` · `GET /alerts?status=` · `PATCH /alerts/:id/resolve`.
- **Ingestión (device, API Key):** vía MQTT topic `aura/{device_id}/telemetry` y `aura/{device_id}/events`; espejo REST `POST /ingest/telemetry` (fallback).
- **App:** `GET /app/version`.

### 12.4 Manejo de errores (regla global: nada 400/404 sin manejo)
- **Contrato de error:** `{ code, message, details? }` con HTTP semántico: 400 (validación, detalla campo), 401 (no auth → cliente redirige a login y refresca), 403 (no autorizado, dispositivo ajeno), 404 (no existe → `EmptyState`/mensaje), 409 (conflicto: email/dispositivo ya existe), 422, 429 (rate limit), 5xx.
- **Cliente Flutter:** interceptor Dio mapea cada código a un `Failure` tipado → la UI muestra `ErrorState`/`InlineError`/`AppSnackbar` con copy y reintento. **Ningún 400/404 llega crudo al usuario.**

### 12.5 Caché
- Cliente: Drift como caché persistente (offline-first); `ETag`/`updated_at` para delta.
- Backend: caché en memoria de `latest telemetry` por dispositivo; respuestas de histórico con `Cache-Control`.

### 12.6 Rate limiting y protección
Rate limit por IP y por usuario (`@nestjs/throttler`), Helmet/CORS, validación con `class-validator`, API Key de dispositivo con scope mínimo, TLS en todos los canales.

---

## SECCIÓN 13 — Notificaciones y alertas

- **Push (nube):** FCM (iOS/Android/Web). El backend evalúa umbrales (US-019) y dispara push: temperatura alta/baja, humedad alta/baja, nivel de agua bajo, fallo de sensor.
- **Deduplicación:** alerta por **evento nuevo**, no por nivel continuo. No se reenvía mientras la alerta esté `active`; al normalizarse se marca `auto_resolved`.
- **Resolución:** auto-resolución cuando el parámetro vuelve al rango; alertas `ERROR_SENSOR_*` solo se resuelven manualmente; el usuario puede marcar "Resuelta" con nota opcional (US-014).
- **Configuración por el usuario:** en `/settings` puede activar/desactivar tipos de alerta (todas activas por defecto).
- **Notificaciones en modo offline:** generadas localmente por el firmware vía BLE → la app crea **notificación local** (`flutter_local_notifications`). Sin BLE ni WiFi no hay notificación remota (se ve al reconectar en el log de eventos).

---

## SECCIÓN 14 — Flujos críticos completos

### 14.1 Primer registro de un dispositivo
1. Usuario autenticado → `/home` → FAB QR → `/qr-scanner`.
2. Escanea QR de fábrica → app decodifica `{serial, device_id, claim_secret}`.
3. `POST /devices/claim`. (200 vincula / 409 ya vinculado → mensaje y stop).
4. App pide permisos BLE/ubicación → conecta GATT `AURA-[XXXX]`.
5. `/device/:id/wifi`: usuario elige SSID e ingresa contraseña → app escribe credenciales por BLE cifrado.
6. ESP32 conecta WiFi (≤15 s) → responde ✅ → sincroniza NTP → empieza a publicar MQTT.
7. App muestra `/device/:id` **Online** con datos en tiempo real. Backend genera API Key del dispositivo.
8. **Errores:** WiFi falla → "Verifica la contraseña" y reintento; sin BLE → bloquea pantalla WiFi con CTA "activa Bluetooth".

### 14.2 Sincronización regular
1. App en `/device/:id` abre WebSocket → recibe telemetría en vivo (origen MQTT).
2. Escrituras del usuario → `outbox` (optimista) → REST `PUT /config` → `version++`.
3. "Sincronizar ahora" (re-escaneo QR) fuerza delta sync y valida posesión.
4. **Error de red:** banner offline, datos desde Drift, reintento con backoff.

### 14.3 Modo offline y reconexión
1. Sin Internet: la UI sirve desde Drift; `ConnectivityChip` = Offline/BLE.
2. Si el equipo está cerca y su WiFi cayó → app activa **BLE fallback**: lee telemetría, vuelca buffer (≤200 reg), permite cambiar umbrales/ciclos (a `outbox`).
3. Al volver WiFi: `SyncEngine` envía `outbox` (orden FIFO), descarga deltas, resuelve conflictos (telemetría=nube; config=mayor `version`; actuadores=dispositivo).
4. Telemetría > 30 días se purga local; queda en nube.

### 14.4 Automatización de un subsistema
1. Usuario en `/device/:id/config` ajusta umbral (ej. temp.max 28°C). Validación `min<max` inline.
2. Guardar → `outbox` + `PUT /config` (`version++`) → backend persiste y publica `aura/{id}/config` → ESP32 guarda en NVS.
3. ESP32 evalúa reglas localmente (autónomo): temp>28 → ventilador ON hasta ≤26 (histéresis 2°C); registra evento; emite telemetría.
4. Si sensor inválido → no actúa, `ERROR_SENSOR_*`, alerta (push si WiFi, local si BLE).

### 14.5 Visualización de historial
1. `/device/:id/charts` → default 7 días, métrica temperatura.
2. Datos: Drift (≤30 d) + `GET /telemetry?from&to&bucket` (nube), unificados (prioridad local).
3. Usuario cambia rango/métrica → ECharts re-renderiza; mapa de calor hora×día.
4. Drill-down mes→día→hora; export CSV.
5. **Vacío:** `EmptyState` "Aún no hay datos. Mantén tu incubadora conectada…". **Error:** `ErrorState` con reintento.

---

## Apéndice A — Trazabilidad con el backlog MVP1
US-001 (claim/provisioning §4.2), US-002 (§6 detalle, §7 RT), US-003 (§7, §14.4), US-004 (§4.2 WiFi BLE), US-005 (§3.3, §8.6), US-006/007/008/009 (§7 reglas firmware), US-010 (NVS/OTA/recuperación §4.5, §13), US-011 (telemetría MQTT §12.2), US-012/013/014 (§13), US-015/016/017 (portal web §1.4/§12), US-018/019/020 (§3.2, §12, §13).

## Apéndice B — Decisiones que cierran dudas abiertas del backlog
Protocolo cloud = **MQTT/TLS** · Backend = **NestJS/Railway** · Time-series = **Neon PostgreSQL particionado** · Auth = **propio JWT (24h+refresh) argon2id** · Push = **FCM** · OTA V1 = **manual desde app** · Móvil = **Flutter** · Web = **React/Next.js (solo lectura)** · Gráficas = **Apache ECharts + fl_chart sparklines** · DB local = **Drift**.
