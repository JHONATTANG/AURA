import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/env/app_env.dart';
import '../../data/providers.dart';
import '../../shared/shared.dart';
import '../devices/device_providers.dart';

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});
  @override
  ConsumerState<QrScannerScreen> createState() => _State();
}

class _State extends ConsumerState<QrScannerScreen> {
  bool _handling = false;

  Future<void> _claim(String raw) async {
    if (_handling) return;
    setState(() => _handling = true);
    // El QR codifica {serial, claim_secret}; aceptamos JSON o texto plano.
    String serial = raw;
    String secret = 'factory-secret';
    try {
      final json = jsonDecode(raw);
      if (json is Map) {
        serial = (json['serial'] ?? raw).toString();
        secret = (json['claim_secret'] ?? secret).toString();
      }
    } catch (_) {}

    try {
      final device = await ref.read(deviceRepositoryProvider).claim(serial, secret);
      ref.invalidate(devicesProvider);
      if (!mounted) return;
      AppFeedback.snack(context, 'Dispositivo vinculado. Configura el WiFi.');
      context.pushReplacement('/device/${device.id}/wifi');
    } catch (e) {
      if (mounted) {
        AppFeedback.failure(context, e);
        setState(() => _handling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR')),
      body: Stack(
        children: [
          // En mock o si la cámara falla, mostramos solo el overlay + botón.
          if (!Env.config.useMocks)
            MobileScanner(
              onDetect: (capture) {
                final code = capture.barcodes.firstOrNull?.rawValue;
                if (code != null) _claim(code);
              },
            ),
          Container(color: Env.config.useMocks ? c.bgBase : Colors.transparent),
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: c.accentPrimary, width: 3),
                borderRadius: BorderRadius.circular(AuraRadii.lg),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Padding(
              padding: const EdgeInsets.all(AuraSpacing.xl),
              child: Column(
                children: [
                  Text('Apunta al código QR de tu incubadora AURA.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textPrimary)),
                  const SizedBox(height: AuraSpacing.lg),
                  PrimaryButton(
                    label: 'Simular escaneo (demo)',
                    icon: Icons.qr_code_2,
                    loading: _handling,
                    onPressed: () => _claim(
                        '{"serial":"AURA-DEMO-${DateTime.now().millisecondsSinceEpoch % 9999}","claim_secret":"demo"}'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
