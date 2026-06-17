import 'package:flutter/material.dart';

import '../../core/env/app_env.dart';

/// Cinta de entorno (MOCK/DEV) en la esquina; oculta en producción.
class EnvBanner extends StatelessWidget {
  final Widget child;
  const EnvBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!Env.config.showEnvBanner) return child;
    return Banner(
      message: Env.config.label,
      location: BannerLocation.topEnd,
      color: Env.config.env == AppEnv.mock
          ? const Color(0xFF6B7280)
          : const Color(0xFFB26A00),
      child: child,
    );
  }
}
