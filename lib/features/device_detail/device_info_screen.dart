import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/shared.dart';
import '../devices/device_providers.dart';

class DeviceInfoScreen extends ConsumerWidget {
  final String deviceId;
  const DeviceInfoScreen({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(deviceProvider(deviceId));
    return Scaffold(
      appBar: AppBar(title: const Text('Ficha técnica')),
      body: async.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorStateView(
            message: e.toString(), onRetry: () => ref.invalidate(deviceProvider(deviceId))),
        data: (d) => ListView(
          padding: const EdgeInsets.all(AuraSpacing.lg),
          children: [
            Section(
              title: 'Dispositivo',
              child: AppCard(
                child: Column(children: [
                  InfoRow(label: 'Nombre', value: d.name),
                  InfoRow(label: 'Modelo', value: d.model),
                  InfoRow(label: 'Serial', value: d.serial),
                  InfoRow(label: 'Firmware', value: d.firmwareVersion),
                  InfoRow(label: 'Plantas', value: '${d.plantCount}'),
                  InfoRow(label: 'WiFi', value: d.wifiSsid ?? 'No configurado'),
                ]),
              ),
            ),
            const SizedBox(height: AuraSpacing.lg),
            const Section(
              title: 'Sensores instalados',
              child: AppCard(
                child: Column(children: [
                  InfoRow(label: 'SHT31 (Temp/Humedad)', value: 'Operativo'),
                  InfoRow(label: 'Ultrasónico (Nivel)', value: 'Operativo'),
                  InfoRow(label: 'Sonda pH', value: 'Operativo'),
                  InfoRow(label: 'Sonda EC', value: 'Operativo'),
                ]),
              ),
            ),
            const SizedBox(height: AuraSpacing.lg),
            Section(
              title: 'Actualización de firmware (OTA)',
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Firmware actual: ${d.firmwareVersion}',
                        style: TextStyle(color: context.colors.textSecondary)),
                    const SizedBox(height: AuraSpacing.md),
                    PrimaryButton(
                      label: 'Buscar actualización',
                      icon: Icons.cloud_download,
                      expand: false,
                      onPressed: d.isOnline
                          ? () => AppFeedback.snack(context, 'Tu firmware ya está actualizado.')
                          : () => AppFeedback.snack(context,
                              'La actualización OTA requiere conexión WiFi.', error: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
