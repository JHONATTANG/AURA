import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/entities/enums.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/splash_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/forgot_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/devices/devices_screen.dart';
import '../features/device_detail/device_detail_screen.dart';
import '../features/device_detail/device_info_screen.dart';
import '../features/device_detail/event_log_screen.dart';
import '../features/subsystems/subsystem_control_screen.dart';
import '../features/subsystems/automation_config_screen.dart';
import '../features/charts/charts_screen.dart';
import '../features/provisioning/qr_scanner_screen.dart';
import '../features/provisioning/wifi_provisioning_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/support_screen.dart';
import '../features/offline/offline_screen.dart';
import '../shared/widgets/scaffold.dart';

final _rootKey = GlobalKey<NavigatorState>();

SubsystemKey _parseSubsystem(String? raw) => switch (raw) {
      'lighting' => SubsystemKey.lighting,
      'ventilation' => SubsystemKey.ventilation,
      'sound' => SubsystemKey.sound,
      _ => SubsystemKey.climate,
    };

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authControllerProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      const authRoutes = {'/login', '/register', '/forgot'};
      // Splash decide solo.
      if (loc == '/') return null;
      if (!auth.initialized) return null;
      final loggedIn = auth.isLoggedIn;
      if (!loggedIn && !authRoutes.contains(loc)) return '/login';
      if (loggedIn && authRoutes.contains(loc)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forgot', builder: (_, __) => const ForgotScreen()),

      // Shell con bottom nav (MCD §2.2).
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => MainScaffold(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const DashboardScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/devices', builder: (_, __) => const DevicesScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
          ]),
        ],
      ),

      // Rutas full-screen (sobre el bottom nav).
      GoRoute(path: '/qr-scanner', builder: (_, __) => const QrScannerScreen()),
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/about', builder: (_, __) => const AboutScreen()),
      GoRoute(path: '/support', builder: (_, __) => const SupportScreen()),
      GoRoute(path: '/offline', builder: (_, __) => const OfflineScreen()),

      GoRoute(
        path: '/device/:id',
        builder: (_, s) => DeviceDetailScreen(deviceId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/device/:id/wifi',
        builder: (_, s) => WifiProvisioningScreen(deviceId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/device/:id/config',
        builder: (_, s) => AutomationConfigScreen(deviceId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/device/:id/charts',
        builder: (_, s) => ChartsScreen(deviceId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/device/:id/info',
        builder: (_, s) => DeviceInfoScreen(deviceId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/device/:id/logs',
        builder: (_, s) => EventLogScreen(deviceId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/device/:id/subsystem/:key',
        builder: (_, s) => SubsystemControlScreen(
          deviceId: s.pathParameters['id']!,
          subsystem: _parseSubsystem(s.pathParameters['key']),
        ),
      ),
    ],
  );
});
