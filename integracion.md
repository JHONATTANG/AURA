# integracion.md — Documento Integrador (Sistema de consulta quirúrgica del MCD)

> **Propósito:** permitir agregar nuevas funciones, módulos, integraciones de IA o módulos IoT al sistema AURA **sin leer el MCD completo cada vez**. Este documento sabe qué secciones del `mcd.md` son relevantes para cada tipo de cambio y las consulta con precisión.
>
> **Regla suprema:** **El MCD manda siempre.** Si una instrucción contradice el MCD, el integrador **no procede**: responde con el protocolo de conflicto (§4). El MCD solo cambia modificándolo explícitamente primero.

---

## 1. Índice de secciones del MCD

| # | Sección del MCD | Una línea |
|---|---|---|
| 1 | Visión del producto y alcance | Propósito, usuarios (owner/viewer/support), dispositivos, qué hace y qué NO. |
| 2 | Arquitectura general | Capas, stack (Flutter/Riverpod/go_router/Dio/Drift; NestJS/Neon/EMQX/FCM), estructura de carpetas. |
| 3 | Base de datos y persistencia | Esquema Neon (users, devices, telemetry particionada, configs, events, alerts), Drift local, sync offline-first, conflictos. |
| 4 | Conectividad IoT | QR claim, provisioning WiFi por BLE, WiFi primario, BLE fallback, seguridad de canal y tokens. |
| 5 | Autenticación y seguridad | JWT (24h+refresh) argon2id, biometría, roles, permisos del móvil, privacidad. |
| 6 | Pantallas y flujos | Catálogo de 20 pantallas con rutas, componentes, acciones y estados (L/E/D/X/OFF). |
| 7 | Subsistemas IoT | Iluminación, ventilación, frecuencias sonoras, temp/humedad, agua/hidroponía: automatización/manual/RT. |
| 8 | Visualización y gráficas | Apache ECharts + sparklines fl_chart, mapas de calor (hora×día), interactividad, rangos. |
| 9 | Sistema de diseño y `shared` | Tokens de color, tipografía Inter, espaciados, catálogo de componentes `shared` (ley). |
| 10 | Modo claro/oscuro | ThemeExtension, tokens por tema, persistencia, control en `/settings`. |
| 11 | Actualizaciones de la app | SemVer, forzada vs opcional, `GET /app/version`. |
| 12 | Backend y API | NestJS, REST `/api/v1`, WebSocket, MQTT, contrato de error, caché, rate limit. |
| 13 | Notificaciones y alertas | FCM, dedup por evento, auto-resolución, config de usuario, locales BLE offline. |
| 14 | Flujos críticos | Registro, sync regular, offline/reconexión, automatización, historial. |

---

## 2. Matriz de integración por tipo de cambio

Para cada categoría: **secciones del MCD a leer** (quirúrgico) y **artefactos de código afectados**.

| Tipo de cambio | Secciones MCD a leer | Componentes/código afectados |
|---|---|---|
| **Agregar nueva pantalla** | §6 (patrón), §9 (componentes `shared`), §10 (tema), §12.4 (errores) | `features/<x>/`, ruta en go_router, `shared/` (reutilizar, no duplicar), estados L/E/D/X/OFF. |
| **Agregar nuevo subsistema IoT** | §7 (estructura), §3.2/§3.3 (config JSONB + Drift), §4 (canales), §6 (pantalla subsistema), §8 (gráfica), §13 (alertas) | `device_configs.config` schema, `SubsystemTile`, control manual/auto, firmware (regla), endpoint config, serie ECharts. |
| **Integrar módulo de IA** | §1.5 (¡IA es scope V2!), §2 (capas), §3.2 (datos fuente), §12 (API/endpoints), §6 (pantalla) | ⚠ Verifica §4 conflicto: V1 declara "sin IA". Requiere actualizar §1.5 antes de proceder. Nuevo servicio backend + endpoint + pantalla. |
| **Agregar integración de sensor** | §7.5 (sensores), §3.2/§3.3 (campos telemetría), §8 (gráfica), §12.3 (ingest), §13 (umbral/alerta) | Columnas `telemetry` (nube + Drift), payload MQTT, `SensorCard`/`SensorStatusTile`, evaluador de umbrales. |
| **Modificar autenticación** | §5 (completa), §12.3 (endpoints auth), §3.2 (users/tokens), §4.5 (tokens dispositivo) | `features/auth/`, interceptor Dio, `flutter_secure_storage`, backend `auth` module. |
| **Agregar métrica o gráfica** | §8 (completa), §3.2 (origen dato), §6 (pantalla charts) | `EChartsPanel`/`Heatmap`/`Sparkline`, `MetricChips`, endpoint telemetría/bucket. |
| **Modificar componente `shared`** | §9 (catálogo + ley), §10 (tokens) | `lib/shared/...` (cambio se propaga a TODA la app automáticamente). Verificar regresión visual en ambos temas. |
| **Agregar notificación/alerta** | §13 (completa), §7 (parámetro origen), §3.2 (alerts/events), §12.3 (endpoints) | Evaluador de umbrales backend, FCM payload, `AlertCard`, `flutter_local_notifications` (BLE). |
| **Modificar flujo de sincronización** | §4 (canales), §3.4 (sync/conflictos), §14.2/§14.3 (flujos) | `SyncEngine`, `outbox` Drift, resolución de conflictos, GATT BLE, delta REST. |
| **Agregar API o servicio externo** | §12 (completa), §2 (capas), §5.3 (seguridad), §3.2 (persistencia) | Backend module/endpoint, cliente Dio + `Failure` mapping, contrato de error §12.4. |

---

## 3. Protocolo de validación antes de integrar (siempre)

El integrador ejecuta estos pasos **antes** de proponer cualquier cambio:

1. **Anti-contradicción:** ¿la instrucción contradice alguna decisión del MCD? (Revisar las secciones de la matriz §2). Si sí → ir a §4 (conflicto).
2. **Dependencias:** identificar módulos/features acoplados (auth↔devices, telemetría↔gráficas↔alertas, config↔firmware↔sync).
3. **Componentes `shared` afectados:** ¿el cambio toca o requiere un componente reutilizable? Si se usa en >1 pantalla, debe vivir/actualizarse en `shared/` (ley §9). Nunca duplicar.
4. **Estados obligatorios:** toda pantalla/lista nueva define L/E/D/X/OFF; toda llamada mapea errores (§12.4) — nada 400/404 crudo.
5. **Temas:** verificar que el cambio respeta tokens y funciona en claro y oscuro (§10).
6. **Secciones del MCD a actualizar:** listar explícitamente qué secciones deben modificarse y redactar el contenido nuevo (§5).

---

## 4. Protocolo de respuesta en caso de conflicto con el MCD

> **Plantilla exacta** que el integrador usa cuando una instrucción contradice o es ambigua respecto al MCD:

```
⛔ CONFLICTO CON EL MCD — No se procede.

Instrucción recibida:
  "<instrucción del usuario en lenguaje natural>"

Sección(es) del MCD en conflicto:
  • §<n> "<título>": <decisión vigente que se contradice>

Por qué la instrucción es inválida / ambigua / contradictoria:
  <explicación concreta>

Opciones para el usuario:
  A) Ajustar la instrucción para que sea compatible con el MCD.
     Sugerencia compatible: <propuesta>
  B) Modificar primero el MCD. Para ello, esta sección debe cambiar:
     • §<n>: cambiar "<texto actual>" por "<texto propuesto>"
     Una vez aprobado y editado el MCD, la integración procede.

No se realizará ningún cambio de código hasta resolver el conflicto.
```

**Ejemplo aplicado** (instrucción: "permite controlar los actuadores desde el portal web"):
- Conflicto: §1.5 ("No hay control de actuadores desde el portal web en V1") y EP-04 (web solo lectura).
- Opción A: limitar la web a visualización (compatible). Opción B: actualizar §1.5 y §12 para habilitar control web (requiere auth de comando + auditoría).

---

## 5. Protocolo de preguntas de precisión (instrucción ambigua, sin contradicción)

> Cuando la instrucción es ambigua pero **no** contradice el MCD, el integrador **pregunta antes de actuar** (no asume). Plantilla:

```
❓ PRECISIÓN REQUERIDA antes de integrar.

Entiendo que quieres: <interpretación>
Secciones del MCD relevantes: §<...>

Para tomar decisiones técnicas concretas necesito definir:
  1. <pregunta específica orientada a decisión> (opciones: A / B / C)
  2. <pregunta específica> (opciones: ...)
  3. <pregunta específica>

Con tus respuestas, propongo: cambios de código en <...> y
actualización del MCD en §<...>.
```

**Ejemplo** (instrucción: "agrega control de CO₂"): preguntar (1) ¿sensor de CO₂ ya existe en hardware o es futuro? (2) ¿umbral dispara ventilación o solo alerta? (3) ¿entra en gráficas y mapa de calor? Secciones: §7.2, §7.5, §3.2, §8, §13.

---

## 6. Registro de integraciones realizadas

> Se actualiza con **cada** integración. Formato fijo.

| Fecha | Descripción del cambio | Secciones MCD afectadas | Módulos de código afectados | Estado |
|---|---|---|---|---|
| 2026-06-15 | Línea base del sistema (MCD v1.0) | Todas (§1–§14) | Proyecto completo (ver `arranque.md`) | Base |
| _(añadir)_ | | | | |

> **Cómo registrar:** una fila por integración aprobada. Si la integración modificó el MCD, indicar la(s) sección(es) y la nueva versión del MCD. Si tocó `shared/`, marcarlo (impacto global).
