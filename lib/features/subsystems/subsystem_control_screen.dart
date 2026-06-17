import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../domain/entities/device_config.dart';
import '../../domain/entities/enums.dart';
import '../../shared/shared.dart';
import '../devices/device_providers.dart';

class SubsystemControlScreen extends ConsumerStatefulWidget {
  final String deviceId;
  final SubsystemKey subsystem;
  const SubsystemControlScreen(
      {super.key, required this.deviceId, required this.subsystem});

  @override
  ConsumerState<SubsystemControlScreen> createState() => _State();
}

class _State extends ConsumerState<SubsystemControlScreen> {
  DeviceConfig? _cfg;
  bool _saving = false;

  Future<void> _save() async {
    if (_cfg == null) return;
    setState(() => _saving = true);
    try {
      final saved = await ref.read(deviceRepositoryProvider).saveConfig(widget.deviceId, _cfg!);
      ref.invalidate(deviceConfigProvider(widget.deviceId));
      setState(() => _cfg = saved);
      if (mounted) AppFeedback.snack(context, 'Cambios enviados a la incubadora.');
    } catch (e) {
      if (mounted) AppFeedback.failure(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final configAsync = ref.watch(deviceConfigProvider(widget.deviceId));
    return Scaffold(
      appBar: AppBar(title: Text(widget.subsystem.label)),
      body: configAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorStateView(
            message: e.toString(),
            onRetry: () => ref.invalidate(deviceConfigProvider(widget.deviceId))),
        data: (loaded) {
          _cfg ??= loaded;
          final cfg = _cfg!;
          return ListView(
            padding: const EdgeInsets.all(AuraSpacing.lg),
            children: [
              ..._controls(cfg),
              const SizedBox(height: AuraSpacing.xl),
              PrimaryButton(label: 'Guardar', loading: _saving, onPressed: _save),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _controls(DeviceConfig cfg) {
    switch (widget.subsystem) {
      case SubsystemKey.lighting:
        return [
          Section(
            title: 'Control manual',
            child: AppCard(
              child: Column(children: [
                AppToggleRow(
                  label: 'Modo automático',
                  value: cfg.lightAuto,
                  onChanged: (v) => setState(() => _cfg = cfg.copyWith(lightAuto: v)),
                ),
                AppToggleRow(
                  label: 'Luz encendida',
                  value: cfg.lightManualOn,
                  onChanged: cfg.lightAuto
                      ? (_) {}
                      : (v) => setState(() => _cfg = cfg.copyWith(lightManualOn: v)),
                ),
                AppSliderRow(
                  label: 'Intensidad',
                  value: cfg.lightIntensity.toDouble(),
                  min: 0,
                  max: 100,
                  unit: '%',
                  onChanged: (v) => setState(() => _cfg = cfg.copyWith(lightIntensity: v.round())),
                ),
                const SizedBox(height: AuraSpacing.sm),
                SegmentedControl<String>(
                  options: const [('full', 'Completo'), ('veg', 'Vegetativo'), ('bloom', 'Floración')],
                  value: cfg.lightSpectrum,
                  onChanged: (v) => setState(() => _cfg = cfg.copyWith(lightSpectrum: v)),
                ),
              ]),
            ),
          ),
        ];
      case SubsystemKey.ventilation:
        return [
          Section(
            title: 'Control manual',
            child: AppCard(
              child: Column(children: [
                AppToggleRow(
                  label: 'Modo automático',
                  value: cfg.fanAuto,
                  onChanged: (v) => setState(() => _cfg = cfg.copyWith(fanAuto: v)),
                ),
                AppToggleRow(
                  label: 'Ventilador encendido',
                  value: cfg.fanManualOn,
                  onChanged: cfg.fanAuto
                      ? (_) {}
                      : (v) => setState(() => _cfg = cfg.copyWith(fanManualOn: v)),
                ),
                AppSliderRow(
                  label: 'Velocidad',
                  value: cfg.fanSpeed.toDouble(),
                  min: 0,
                  max: 100,
                  unit: '%',
                  onChanged: (v) => setState(() => _cfg = cfg.copyWith(fanSpeed: v.round())),
                ),
              ]),
            ),
          ),
        ];
      case SubsystemKey.sound:
        return [
          Section(
            title: 'Frecuencias sonoras',
            child: AppCard(
              child: Column(children: [
                AppToggleRow(
                  label: 'Activar estimulación sonora',
                  value: cfg.soundEnabled,
                  onChanged: (v) => setState(() => _cfg = cfg.copyWith(soundEnabled: v)),
                ),
                AppSliderRow(
                  label: 'Frecuencia',
                  value: cfg.soundFrequencyHz.toDouble(),
                  min: 200,
                  max: 5000,
                  unit: 'Hz',
                  onChanged: (v) => setState(() => _cfg = cfg.copyWith(soundFrequencyHz: v.round())),
                ),
                AppSliderRow(
                  label: 'Intensidad',
                  value: cfg.soundIntensity.toDouble(),
                  min: 0,
                  max: 100,
                  unit: '%',
                  onChanged: (v) => setState(() => _cfg = cfg.copyWith(soundIntensity: v.round())),
                ),
              ]),
            ),
          ),
        ];
      case SubsystemKey.climate:
        return [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Para ajustar umbrales y reglas de temperatura, humedad y riego usa la configuración de automatizaciones.',
                    style: TextStyle(color: context.colors.textSecondary)),
                const SizedBox(height: AuraSpacing.md),
                SecondaryButton(
                  label: 'Ir a automatizaciones',
                  onPressed: () =>
                      GoRouter.of(context).push('/device/${widget.deviceId}/config'),
                ),
              ],
            ),
          ),
        ];
    }
  }
}
