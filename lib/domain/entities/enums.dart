/// Tipo de conectividad activa con un dispositivo (MCD §4).
enum ConnectivityState { online, ble, offline }

/// Estado de salud general de la incubadora.
enum DeviceHealth { optimal, warning, error }

/// Subsistemas controlables (MCD §7).
enum SubsystemKey { lighting, ventilation, sound, climate }

extension SubsystemKeyX on SubsystemKey {
  String get label => switch (this) {
        SubsystemKey.lighting => 'Iluminación',
        SubsystemKey.ventilation => 'Ventilación',
        SubsystemKey.sound => 'Frecuencias sonoras',
        SubsystemKey.climate => 'Temperatura y humedad',
      };
}

/// Estado de una alerta (MCD §13).
enum AlertStatus { active, resolved, autoResolved }

/// Severidad de evento/alerta.
enum Severity { info, warning, error }
