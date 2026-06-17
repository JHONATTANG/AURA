import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../theme/aura_colors.dart';

/// Scaffold con bottom nav persistente (MCD §2.2, §9.4).
class MainScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const MainScaffold({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.bgElevated,
          border: Border(top: BorderSide(color: c.border)),
        ),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          indicatorColor: c.accentPrimary.withValues(alpha: 0.18),
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (i) => navigationShell.goBranch(
            i,
            initialLocation: i == navigationShell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(icon: Icon(LucideIcons.home), label: 'Inicio'),
            NavigationDestination(icon: Icon(LucideIcons.box), label: 'Dispositivos'),
            NavigationDestination(icon: Icon(LucideIcons.bell), label: 'Alertas'),
            NavigationDestination(icon: Icon(LucideIcons.settings), label: 'Ajustes'),
          ],
        ),
      ),
    );
  }
}
