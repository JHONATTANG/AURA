import 'package:flutter/material.dart';

/// Set de iconografía de AURA (MCD §9.6).
///
/// El paquete `lucide_icons 0.257.0` es incompatible con Flutter 3.44+
/// (`IconData` pasó a ser `final class` y el paquete intenta extenderlo),
/// por lo que se respalda la API `LucideIcons.x` con iconos Material
/// equivalentes. Las pantallas siguen usando `LucideIcons.x` sin cambios.
/// Para volver a Lucide nativo, sustituir por `lucide_icons_flutter` (mantenido)
/// vía `integracion.md` (tipo "modificar componente shared").
class LucideIcons {
  LucideIcons._();

  static const IconData home = Icons.home_outlined;
  static const IconData box = Icons.inventory_2_outlined;
  static const IconData bell = Icons.notifications_outlined;
  static const IconData settings = Icons.settings_outlined;
  static const IconData wifi = Icons.wifi;
  static const IconData bluetooth = Icons.bluetooth;
  static const IconData wifiOff = Icons.wifi_off_outlined;
  static const IconData clock = Icons.schedule_outlined;
  static const IconData chevronRight = Icons.chevron_right;
  static const IconData sun = Icons.wb_sunny_outlined;
  static const IconData thermometer = Icons.thermostat_outlined;
  static const IconData check = Icons.check;
  static const IconData activity = Icons.monitor_heart_outlined;
  static const IconData droplet = Icons.water_drop_outlined;
  static const IconData mail = Icons.mail_outline;
  static const IconData shieldCheck = Icons.verified_user_outlined;
  static const IconData lock = Icons.lock_outline;
  static const IconData user = Icons.person_outline;
  static const IconData info = Icons.info_outline;
  static const IconData logOut = Icons.logout;
  static const IconData alertCircle = Icons.error_outline;
  static const IconData plus = Icons.add;
  static const IconData phone = Icons.phone_outlined;
  static const IconData inbox = Icons.inbox_outlined;
  static const IconData alertTriangle = Icons.warning_amber_rounded;
  static const IconData refreshCw = Icons.refresh;
}
