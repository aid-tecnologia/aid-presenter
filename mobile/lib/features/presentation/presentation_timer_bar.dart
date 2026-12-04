import 'dart:async';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/core/theme/app_spacing.dart';
import 'package:aid_presenter/domain/entities/timer_preferences.dart';
import 'package:aid_presenter/domain/repositories/slide_timing_repository.dart';
import 'package:aid_presenter/domain/repositories/timer_preferences_repository.dart';
import 'package:aid_presenter/features/presentation/presentation_timer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Cronômetro compacto com tempo total, tempo do slide e alertas.
///
/// Funciona tanto sobre o slide em tela cheia quanto dentro das telas de
/// controle do HOST. O tempo é persistido por apresentação a cada 10 s.
class PresentationTimerBar extends ConsumerStatefulWidget {
  const PresentationTimerBar({
    required this.presentationId,
    required this.slideIndex,
    this.paused = false,
    super.key,
  });

  final String presentationId;
  final int slideIndex;
  final bool paused;

  @override
  ConsumerState<PresentationTimerBar> createState() =>
      _PresentationTimerBarState();
}

class _PresentationTimerBarState extends ConsumerState<PresentationTimerBar> {
  late final PresentationTimer _timer;
  Timer? _ticker;
  TimerPreferences _preferences = TimerPreferences.none;
  SlideTimingRepository? _timingRepository;
  TimerPreferencesRepository? _preferencesRepository;
  ScaffoldMessengerState? _messenger;
  bool _saving = false;
  bool _active = true;
  int _ticksSinceSave = 0;

  @override
  void activate() {
    super.activate();
    _active = true;
  }

  @override
  void deactivate() {
    // Evita `setState`/alertas enquanto a rota está saindo.
    _active = false;
    super.deactivate();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Guardado no ciclo de vida: o alerta pode disparar quando a rota já
    // está saindo e `ScaffoldMessenger.of(context)` falharia.
    _messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void initState() {
    super.initState();
    _timer = PresentationTimer(
      initialIndex: widget.slideIndex,
      initialPreferences: _preferences,
    )..onAlert = _showAlert;
    _timer.addListener(_onTimerChanged);
    _timer.setPaused(widget.paused, DateTime.now());
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _timer.tick(DateTime.now()),
    );
    unawaited(_loadState());
  }

  @override
  void didUpdateWidget(covariant PresentationTimerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slideIndex != widget.slideIndex) {
      _timer.enterSlide(widget.slideIndex, DateTime.now());
      unawaited(_persist());
    }
    if (oldWidget.paused != widget.paused) {
      _timer.setPaused(widget.paused, DateTime.now());
      if (widget.paused) unawaited(_persist());
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    unawaited(
      _timingRepository?.save(widget.presentationId, _timer.snapshot()),
    );
    _timer.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final timingRepository = await ref.read(
      slideTimingRepositoryProvider.future,
    );
    final preferencesRepository = await ref.read(
      timerPreferencesRepositoryProvider.future,
    );
    final preferences = await preferencesRepository.load();
    if (!mounted) return;
    _timingRepository = timingRepository;
    _preferencesRepository = preferencesRepository;
    setState(() => _preferences = preferences);
    _timer.setPreferences(preferences);
  }

  void _onTimerChanged() {
    if (!mounted || !_active) return;
    setState(() {});
    _ticksSinceSave++;
    if (_ticksSinceSave >= 10) {
      _ticksSinceSave = 0;
      unawaited(_persist());
    }
  }

  Future<void> _persist() async {
    final repository = _timingRepository;
    if (repository == null || _saving) return;
    _saving = true;
    try {
      await repository.save(widget.presentationId, _timer.snapshot());
    } finally {
      _saving = false;
    }
  }

  Future<void> _openAlertSettings() async {
    final result = await showDialog<TimerPreferences>(
      context: context,
      builder: (_) => _TimerSettingsDialog(initial: _preferences),
    );
    if (result == null || !mounted) return;
    setState(() => _preferences = result);
    _timer.setPreferences(result);
    await _preferencesRepository?.save(result);
  }

  void _showAlert(TimerAlert alert) {
    if (!mounted || !_active) return;
    final messenger = _messenger;
    if (messenger == null || !messenger.mounted) return;
    unawaited(HapticFeedback.mediumImpact());
    final message = switch (alert.kind) {
      TimerAlertKind.interval =>
        'Tempo decorrido: ${formatTimerDuration(alert.total)}.',
      TimerAlertKind.target =>
        'Tempo planejado atingido: ${formatTimerDuration(_preferences.target)}.',
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          content: Row(
            children: [
              const Icon(Icons.alarm, color: Colors.white),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final spoken = StringBuffer(
      'Tempo total ${formatSpokenDuration(_timer.total)}. '
      'Tempo do slide ${formatSpokenDuration(_timer.slideTime)}.',
    );
    if (!_timer.running) spoken.write(' Pausado.');

    return Material(
      color: Colors.black.withValues(alpha: 0.88),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.xs,
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Semantics(
              container: true,
              label: spoken.toString(),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      formatTimerDuration(_timer.total),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      'Slide ${formatTimerDuration(_timer.slideTime)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (!_timer.running) ...[
                      const SizedBox(width: AppSpacing.sm),
                      const Text(
                        'Pausado',
                        style: TextStyle(
                          color: Colors.orangeAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Alertas de tempo',
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: Icon(
                _preferences.hasAlerts ? Icons.alarm_on : Icons.alarm_add,
                color: _preferences.hasAlerts
                    ? Colors.orangeAccent
                    : Colors.white,
                size: 20,
              ),
              onPressed: _openAlertSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerSettingsDialog extends StatefulWidget {
  const _TimerSettingsDialog({required this.initial});

  final TimerPreferences initial;

  @override
  State<_TimerSettingsDialog> createState() => _TimerSettingsDialogState();
}

class _TimerSettingsDialogState extends State<_TimerSettingsDialog> {
  static const _intervalOptions = [0, 1, 5, 10, 15, 20, 30, 45, 60];
  static const _targetOptions = [0, 1, 5, 15, 30, 45, 60, 90, 120];

  late int _interval = widget.initial.alertInterval.inMinutes;
  late int _target = widget.initial.target.inMinutes;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Alertas do cronômetro'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'O apresentador recebe um alerta na tela e vibração quando o '
            'tempo configurado é atingido.',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: AppSpacing.lg),
          DropdownButtonFormField<int>(
            initialValue: _interval,
            decoration: const InputDecoration(
              labelText: 'Avisar a cada',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final minutes in _intervalOptions)
                DropdownMenuItem(
                  value: minutes,
                  child: Text(
                    minutes == 0 ? 'Desativado' : 'A cada $minutes min',
                  ),
                ),
            ],
            onChanged: (value) =>
                setState(() => _interval = value ?? _interval),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<int>(
            initialValue: _target,
            decoration: const InputDecoration(
              labelText: 'Limite total',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final minutes in _targetOptions)
                DropdownMenuItem(
                  value: minutes,
                  child: Text(minutes == 0 ? 'Sem limite' : '$minutes min'),
                ),
            ],
            onChanged: (value) => setState(() => _target = value ?? _target),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            TimerPreferences(
              alertInterval: Duration(minutes: _interval),
              target: Duration(minutes: _target),
            ),
          ),
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
