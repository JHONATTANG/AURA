# arranque.md — Implementación Inicial (USO ÚNICO)

> ⚠ **Este documento se usa una sola vez** para construir el sistema AURA completo desde cero, exactamente como lo define `mcd.md`. Una vez ejecutado, **no debe volver a usarse ni referenciarse**. Los documentos de trabajo permanentes son `mcd.md` (fuente de verdad) y `integracion.md` (consulta/cambios).
>
> Cada paso es **numerado, autocontenido, verificable y referenciado al MCD**. Sigue el orden estricto.

---

## 1. Verificación previa (prerrequisitos)

Antes de comenzar, confirma:

- [ ] **Flutter SDK** ≥ 3.27 (Dart ≥ 3.11) — `flutter --version`.
- [ ] **Node.js** ≥ 20 LTS y **pnpm/npm** — `node -v`.
- [ ] **Git** y repositorio creado (monorepo recomendado: `app/`, `backend/`, `web/`, `firmware/`, `docs/`).
- [ ] **Cuenta Neon** (PostgreSQL serverless, free tier) → connection string.
- [ ] **Cuenta Railway** (deploy backend).
- [ ] **Cuenta EMQX Cloud** (broker MQTT, free tier) o Mosquitto local con TLS.
- [ ] **Proyecto Firebase** + FCM (Server Key + `google-services.json` / `GoogleService-Info.plist`).
- [ ] **Android Studio** + **Xcode** (para builds nativos y permisos BLE/cámara).
- [ ] Dispositivo físico (BLE no funciona en emulador) para pruebas de §6.
- [ ] Lectura previa de `mcd.md` §1–§14 disponible como referencia.

✅ **Comprobación:** todos los `flutter doctor` y `node -v` sin errores; credenciales (Neon, Railway, EMQX, FCM) guardadas en un gestor de secretos / `.env` no versionado.

---

## 2. Repositorio y estructura del proyecto · (MCD §2.3)

1. Inicializa monorepo y la app Flutter (`app/`) renombrando el paquete a **`aura`** (eliminar branding `antigravity`/`HydroTech`, MCD §1.2-#12).
2. Crea la estructura Clean + feature-first (MCD §2.3): `lib/{app,core,shared,data,domain,features}`.
3. Define `pubspec.yaml`: **conservar** `flutter_riverpod`, `go_router`, `flutter_blue_plus`, `flutter_ble_peripheral`, `wifi_scan`, `network_info_plus`, `device_info_plus`, `permission_handler`, `mobile_scanner`, `qr_flutter`, `google_fonts`, `lucide_icons`, `fl_chart`. **Agregar** `dio`, `drift` + `sqlite3_flutter_libs`, `flutter_secure_storage`, `flutter_echarts`, `local_auth`, `flutter_local_notifications`, `firebase_messaging`, `web_socket_channel`. **Eliminar** `hive`, `hive_flutter`, `shared_preferences` solo para datos sensibles (se mantiene para preferencias).
4. Configura `analysis_options.yaml` (flutter_lints) y CI básico.

✅ **Comprobación:** `flutter pub get` sin errores; `flutter analyze` limpio; el nombre del paquete es `aura` en todas las plataformas.

---

## 3. Base de datos en la nube — Neon PostgreSQL · (MCD §3.1, §3.2)

1. Crea la base en Neon y guarda el `DATABASE_URL`.
2. Aplica el esquema del MCD §3.2: `users`, `refresh_tokens`, `push_tokens`, `devices`, `device_configs`, `telemetry` (PARTITION BY RANGE), `events`, `alerts`. Habilita extensiones `citext` y `pgcrypto`.
3. Crea el job de **particiones mensuales** de `telemetry` + índice BRIN sobre `time`.
4. Carga datos **seed de demostración** (1 usuario demo verificado, 2 dispositivos claimed, ~30 días de telemetría sintética) para que la app no arranque vacía (regla §arranque-inviolable).

✅ **Comprobación:** `SELECT` sobre cada tabla responde; insertar telemetría de prueba cae en la partición del mes correcto; el seed devuelve dispositivos y series.

---

## 4. Backend — NestJS · (MCD §12, §5, §13)

1. Inicializa NestJS en `backend/` con módulos: `auth`, `users`, `devices`, `telemetry`, `alerts`, `events`, `realtime`, `ingest`.
2. Implementa **Auth** (MCD §5): registro, login, refresh, forgot/reset, logout; **argon2id**; JWT access 24h + refresh 30d; verificación de email.
3. Implementa endpoints REST `/api/v1` del MCD §12.3 con **contrato de error** §12.4 (`{code,message,details}`; 400/401/403/404/409/429 mapeados). Aislamiento por `user_id` (403 en acceso ajeno).
4. Implementa **WebSocket gateway** (`realtime`) y **consumidor MQTT** (`ingest`) desde EMQX → persiste telemetría/eventos → reenvía a WebSocket.
5. Implementa **evaluador de umbrales** + **FCM** (MCD §13): dedup por evento, auto-resolución.
6. Añade `@nestjs/throttler`, Helmet, CORS, validación `class-validator`. Despliega en Railway con variables de entorno.

✅ **Comprobación:** `POST /auth/register` + `login` devuelven JWT; `GET /devices` con token ajeno → 403; publicar en `aura/{id}/telemetry` por MQTT persiste y emite por WebSocket; un valor fuera de umbral dispara push FCM una sola vez.

---

## 5. Tema y componentes `shared` en Flutter · (MCD §9, §10)

1. Crea `shared/theme/`: `AuraColors` (ThemeExtension) con los **dos juegos de tokens** (oscuro base neón + claro derivado, MCD §9.1), tipografía Inter (§9.2), espaciados/radios (§9.3).
2. Genera `lightTheme` y `darkTheme` desde los tokens; expón `themeModeProvider` (Riverpod) persistido en `shared_preferences` (`light|dark|system`, default system, MCD §10).
3. Construye el **catálogo `shared/` completo** (MCD §9.4): botones, inputs (incl. `AppSlider`, `RangeSlider`, `TimePickerField`), `AppCard`/`GlassCard`, `SensorCard`, `StatusBadge`, `ConnectivityChip`, `AlertCard`, `EChartsPanel`, `Heatmap`, `Sparkline`, `RangeSelector`, `MainScaffold`, `AuraBottomNav`, `AppBarAura`, y los **obligatorios** `LoadingState`/`EmptyState`/`ErrorState`.
4. Ningún color/medida literal en pantallas: todo desde tokens.

✅ **Comprobación:** una pantalla de catálogo (debug) muestra todos los componentes; alternar tema en `/settings` los recolorea **todos** sin tocar pantallas; ambos temas pasan contraste AA.

---

## 6. Pantallas en orden de dependencia · (MCD §6, §5, §12.4)

> Regla: implementar **auth primero**, luego flujos principales. Cada pantalla con sus estados L/E/D/X/OFF y errores mapeados.

1. **Auth:** Splash/Onboarding → Login → Registro → Recuperar contraseña (MCD §6 #1–#4, §5).
2. **Núcleo:** Dashboard `/home` (#5), Listado `/devices` (#6), Detalle `/device/:id` (#7).
3. **Operación:** Control manual de subsistema (#10), Config de automatizaciones (#11), Specs/OTA (#13).
4. **Datos:** Gráficas `/device/:id/charts` (#12 — diferir render ECharts a §8), Log de eventos (#15), Notificaciones (#14).
5. **Cuenta:** Perfil (#16), Ajustes (#17), Soporte (#18), Acerca de (#20), Offline (#19).
6. Cablea `go_router` con `StatefulShellRoute` y `MainScaffold` (MCD §2.2).

✅ **Comprobación:** navegación completa sin rutas muertas; cada lista muestra su `EmptyState`; forzar un 404/401 muestra `ErrorState`/redirección, nunca error crudo (MCD §12.4).

---

## 7. Sincronización y conectividad · (MCD §4, §3.3, §3.4, §14)

1. Implementa **Drift** local (MCD §3.3): tablas espejo + `outbox` + pruning 30 días (telemetría) / 90 días (eventos).
2. Implementa **claim por QR** (`/qr-scanner` → `POST /devices/claim`, 200/409) (MCD §4.2, §14.1).
3. Implementa **provisioning WiFi por BLE** (GATT cifrado, MCD §4.2/§4.4) en `/device/:id/wifi`.
4. Implementa `SyncEngine` offline-first (MCD §3.4): outbox→REST cuando hay WiFi; **BLE fallback** cuando el WiFi del equipo no tiene Internet (notify/buffer dump ≤200, MCD §4.4).
5. Implementa resolución de conflictos (telemetría=nube, config=mayor `version`, actuadores=dispositivo, MCD §3.4/§14.3).
6. WebSocket para tiempo real (WiFi) y BLE notify (cercanía).

✅ **Comprobación (bloqueante, MCD regla):** registrar un dispositivo de prueba por QR; provisionar WiFi; ver telemetría en vivo; cortar Internet → la UI sigue desde Drift y entra BLE fallback; al reconectar, el `outbox` se vacía en orden y los conflictos se resuelven según §3.4. **No avanzar a §8 hasta que esto funcione.**

---

## 8. Gráficas y visualizaciones · (MCD §8)

1. Integra **Apache ECharts** (`flutter_echarts`) en `EChartsPanel` y `Heatmap`; **fl_chart** solo para `Sparkline` en `SensorCard`.
2. Implementa líneas (temp/humedad con banda de umbral), área (agua), pH/EC, timeline de actuadores.
3. Implementa **mapa de calor hora×día** (MCD §8.3) con escala de color de la paleta y leyenda interactiva.
4. Interactividad: zoom/pan, drill-down, selección de rango, tooltips; rangos RT/horas/día/semana/mes (default 7 días).
5. Tiempo real: append por WebSocket/BLE con ventana deslizante; `LastSyncChip` al congelar.

✅ **Comprobación:** la pantalla de gráficas pinta datos del seed + locales unificados; el mapa de calor muestra hora×día; cambiar rango/métrica re-renderiza; export CSV funciona.

---

## 9. Notificaciones · (MCD §13)

1. Integra **FCM** (registro de token en `PUT /me/push-token`); recibe push en foreground/background.
2. Integra `flutter_local_notifications` para alertas locales vía BLE (modo offline).
3. Implementa "Marcar resuelta" + auto-resolución en `/notifications` (MCD §13, US-014).

✅ **Comprobación:** forzar telemetría fuera de umbral en backend → llega push una sola vez; normalizar → auto-resuelta; en modo BLE sin WiFi, una alerta de firmware genera notificación local.

---

## 10. Modo offline · (MCD §3.4, §6 #19, §14.3)

1. Implementa `connectivityProvider` y `ConnectivityChip` (WiFi/BLE/Offline).
2. Garantiza lecturas desde Drift y escrituras a `outbox` siempre disponibles.
3. Implementa `OfflineBanner`, `/offline` y `LastSyncChip`.

✅ **Comprobación:** en avión, toda la app es navegable con últimos datos; al volver la red, sincroniza sin pérdida.

---

## 11. Pruebas de flujos críticos · (MCD §14)

Ejecuta y valida los cinco flujos del MCD §14:
1. Primer registro (QR→claim→WiFi→online).
2. Sincronización regular.
3. Offline y reconexión.
4. Automatización de subsistema (umbral→firmware→evento→alerta).
5. Visualización de historial.

✅ **Comprobación:** los 5 flujos pasan en dispositivo físico; tests de integración + widget para estados E/X.

---

## 12. Despliegue · (MCD §11, §12.1)

1. Backend → Railway (variables, dominio, TLS). Broker EMQX productivo.
2. App → builds iOS/Android (permisos BLE/cámara/ubicación/notificaciones declarados) + Web.
3. Implementa `GET /app/version` y el gate de actualización forzada/opcional (MCD §11).

✅ **Comprobación:** app instalable apunta al backend productivo; el gate de versión muestra modal forzado cuando `current < minSupported`.

---

## Reglas de implementación que NO pueden violarse

1. **Ninguna pantalla** queda con estado vacío sin manejo: `EmptyState` obligatorio (MCD §6).
2. **Ningún error HTTP** (400/404/401/403/409…) llega crudo al usuario: mapeo a `Failure` + `ErrorState`/`InlineError` (MCD §12.4).
3. **Todo componente reutilizable vive en `shared/` desde el inicio** (MCD §9, ley).
4. **Modo claro y oscuro funcionan desde la primera pantalla** implementada (MCD §10).
5. **El sistema de sincronización (§7) debe probarse y pasar ANTES** de avanzar a gráficas/notificaciones.
6. **El sistema arranca 100% funcional:** datos seed/demo en cada pantalla; sin pestañas vacías ni flujos incompletos al terminar.

---

## Aviso final

> ✅ **Este documento de arranque ha cumplido su función.**
>
> A partir de este momento, **`mcd.md` (fuente de verdad) e `integracion.md` (consulta y cambios) son los únicos documentos de referencia y actualización del sistema AURA.** No vuelvas a usar ni citar `arranque.md`.
