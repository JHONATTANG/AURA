import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/entities/device_config.dart';
import '../../shared/shared.dart';
import '../devices/device_providers.dart';

class AutomationConfigScreen extends ConsumerStatefulWidget {
  final String deviceId;
  const AutomationConfigScreen({super.key, required this.deviceId});
  @override
  ConsumerState<AutomationConfigScreen> createState() => _State();
}

class _State extends ConsumerState<AutomationConfigScreen> {
  DeviceConfig? _cfg;
  bool _saving = false;
  String? _error;

  bool _validate(DeviceConfig c) {
    if (c.tempMin >= c.tempMax) {
      setState(() => _error = 'La temperatura mínima no puede ser mayor o igual que la máxima.');
      return false;
    }
    if (c.humidityMin >= c.humidityMax) {
      setState(() => _error = 'La humedad mínima no puede ser mayor o igual que la máxima.');
      return false;
    }
    setState(() => _error = null);
    return true;
  }

  Future<void> _save() async {
    final cfg = _cfg!;
    if (!_validate(cfg)) return;
    setState(() => _saving = true);
    try {
      final saved = await ref.read(deviceRepositoryProvider).saveConfig(widget.deviceId, cfg);
      ref.invalidate(deviceConfigProvider(widget.deviceId));
      setState(() => _cfg = saved);
      if (mounted) AppFeedback.snack(context, '✅ Configuración guardada en la incubadora.');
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
      appBar: AppBar(title: const Text('Automatizaciones')),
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
              Section(
                title: 'Temperatura',
                child: AppCard(
                  child: Column(children: [
                    AppSliderRow(
                        label: 'Mínima',
                        value: cfg.tempMin,
                        min: 5,
                        max: 35,
                        unit: '°C',
                        onChanged: (v) => setState(() => _cfg = cfg.copyWith(tempMin: v))),
                    AppSliderRow(
                        label: 'Máxima',
                        value: cfg.tempMax,
                        min: 5,
                        max: 40,
                        unit: '°C',
                        onChanged: (v) => setState(() => _cfg = cfg.copyWith(tempMax: v))),
                  ]),
                ),
              ),
              const SizedBox(height: AuraSpacing.md),
              Section(
                title: 'Humedad',
                child: AppCard(
                  child: Column(children: [
                    AppSliderRow(
                        label: 'Mínima',
                        value: cfg.humidityMin,
                        min: 0,
                        max: 100,
                        unit: '%',
                        onChanged: (v) => setState(() => _cfg = cfg.copyWith(humidityMin: v))),
                    AppSliderRow(
                        label: 'Máxima',
                        value: cfg.humidityMax,
                        min: 0,
                        max: 100,
                        unit: '%',
                        onChanged: (v) => setState(() => _cfg = cfg.copyWith(humidityMax: v))),
                  ]),
                ),
              ),
              const SizedBox(height: AuraSpacing.md),
              Section(
                title: 'Nivel de agua',
                child: AppCard(
                  child: AppSliderRow(
                      label: 'Umbral de alerta',
                      value: cfg.waterMin,
                      min: 5,
                      max: 60,
                      unit: '%',
                      onChanged: (v) => setState(() => _cfg = cfg.copyWith(waterMin: v))),
                ),
              ),
              const SizedBox(height: AuraSpacing.md),
              Section(
                title: 'Ciclo de iluminación',
                child: AppCard(
                  child: AppSliderRow(
                      label: 'Horas de luz (ON)',
                      value: cfg.lightHoursOn.toDouble(),
                      min: 0,
                      max: 24,
                      unit: 'h',
                      onChanged: (v) => setState(() => _cfg = cfg.copyWith(lightHoursOn: v.round()))),
                ),
              ),
              if (_error != null) InlineError(_error!),
              const SizedBox(height: AuraSpacing.xl),
              PrimaryButton(label: 'Guardar configuración', loading: _saving, onPressed: _save),
            ],
          );
        },
      ),
    );
  }
}
