import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../../data/providers.dart';
import '../../shared/shared.dart';
import '../devices/device_providers.dart';

class WifiProvisioningScreen extends ConsumerStatefulWidget {
  final String deviceId;
  const WifiProvisioningScreen({super.key, required this.deviceId});
  @override
  ConsumerState<WifiProvisioningScreen> createState() => _State();
}

class _State extends ConsumerState<WifiProvisioningScreen> {
  final _ssid = TextEditingController(text: 'CasaNoxum');
  final _pass = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _ssid.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _provision() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(deviceRepositoryProvider)
          .provisionWifi(widget.deviceId, _ssid.text.trim(), _pass.text);
      ref.invalidate(deviceProvider(widget.deviceId));
      ref.invalidate(devicesProvider);
      if (!mounted) return;
      AppFeedback.snack(context, 'WiFi: ${_ssid.text} ✅');
      context.go('/device/${widget.deviceId}');
    } catch (e) {
      if (mounted) AppFeedback.failure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Configurar WiFi')),
      body: ListView(
        padding: const EdgeInsets.all(AuraSpacing.lg),
        children: [
          Row(
            children: [
              Icon(LucideIcons.bluetooth, size: 16, color: c.accentPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                    'Conectado por Bluetooth a la incubadora. Las credenciales se envían por un canal cifrado.',
                    style: TextStyle(color: c.textSecondary, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: AuraSpacing.xl),
          AppTextField(controller: _ssid, label: 'Red WiFi (SSID)', icon: LucideIcons.wifi),
          const SizedBox(height: AuraSpacing.lg),
          AppTextField(
              controller: _pass,
              label: 'Contraseña',
              icon: LucideIcons.lock,
              obscure: true),
          const SizedBox(height: AuraSpacing.xl),
          PrimaryButton(
              label: 'Conectar a WiFi', loading: _busy, onPressed: _provision),
          const SizedBox(height: AuraSpacing.md),
          TextButton(
            onPressed: () => context.go('/device/${widget.deviceId}'),
            child: Text('Omitir por ahora', style: TextStyle(color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
}
