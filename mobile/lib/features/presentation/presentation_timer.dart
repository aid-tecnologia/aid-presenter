import 'package:flutter/foundation.dart';

import '../../domain/entities/timer_preferences.dart';

enum TimerAlertKind { interval, target }

/// Alerta disparado pelo [PresentationTimer].
@immutable
class TimerAlert {
  const TimerAlert({required this.kind, required this.total});

  final TimerAlertKind kind;

  /// Tempo total decorrido no momento do alerta.
  final Duration total;
}

/// Cronômetro de apresentação com tempo total e tempo por slide.
///
/// O relógio é alimentado por [tick] em vez de criar timers internos, para que
/// a lógica seja testável com instantes controlados. A interface chama [tick]
/// a cada segundo.
class PresentationTimer extends ChangeNotifier {
  PresentationTimer({
    TimerPreferences initialPreferences = TimerPreferences.none,
    int initialIndex = 0,
  }) : _preferences = initialPreferences,
       _index = initialIndex {
    _scheduleNextInterval();
  }

  TimerPreferences _preferences;
  int _index;
  Duration _total = Duration.zero;
  final Map<int, Duration> _slideTimes = {};
  DateTime? _lastTick;
  bool _running = true;
  bool _targetAlerted = false;
  Duration _nextInterval = Duration.zero;

  /// Chamado quando um alerta de tempo é atingido.
  void Function(TimerAlert alert)? onAlert;

  TimerPreferences get preferences => _preferences;
  Duration get total => _total;
  Duration get slideTime => _slideTimes[_index] ?? Duration.zero;
  int get index => _index;
  bool get running => _running;

  Map<int, Duration> snapshot() => Map.unmodifiable(_slideTimes);

  /// Acumula o tempo decorrido desde o último tick.
  void tick(DateTime now) {
    final last = _lastTick;
    _lastTick = now;
    if (last == null || !_running) return;
    final delta = now.difference(last);
    if (delta <= Duration.zero) return;

    _total += delta;
    _slideTimes[_index] = (_slideTimes[_index] ?? Duration.zero) + delta;
    _checkAlerts();
    notifyListeners();
  }

  /// Pausa ou retoma o cronômetro, acumulando o tempo pendente antes.
  void setPaused(bool paused, DateTime now) {
    if (_running == !paused) return;
    if (paused) tick(now);
    _running = !paused;
    _lastTick = now;
    notifyListeners();
  }

  /// Move o cronômetro para outro slide, acumulando o tempo no slide anterior.
  void enterSlide(int index, DateTime now) {
    if (index == _index) return;
    tick(now);
    _index = index;
    notifyListeners();
  }

  /// Atualiza os alertas sem zerar o tempo já decorrido.
  void setPreferences(TimerPreferences updated) {
    _preferences = updated;
    _targetAlerted =
        updated.target > Duration.zero && _total >= updated.target;
    _scheduleNextInterval();
    notifyListeners();
  }

  void _scheduleNextInterval() {
    final interval = _preferences.alertInterval;
    if (interval <= Duration.zero) {
      _nextInterval = Duration.zero;
      return;
    }
    final step = interval.inMilliseconds;
    _nextInterval = Duration(
      milliseconds: (_total.inMilliseconds ~/ step + 1) * step,
    );
  }

  void _checkAlerts() {
    final interval = _preferences.alertInterval;
    if (interval > Duration.zero &&
        _nextInterval > Duration.zero &&
        _total >= _nextInterval) {
      onAlert?.call(TimerAlert(kind: TimerAlertKind.interval, total: _total));
      _scheduleNextInterval();
    }

    final target = _preferences.target;
    if (target > Duration.zero && !_targetAlerted && _total >= target) {
      _targetAlerted = true;
      onAlert?.call(TimerAlert(kind: TimerAlertKind.target, total: _total));
    }
  }
}

/// Formata uma duração como `mm:ss` ou `h:mm:ss`.
String formatTimerDuration(Duration duration) {
  final totalSeconds = duration.inSeconds;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final paddedSeconds = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$paddedSeconds';
  }
  return '${minutes.toString().padLeft(2, '0')}:$paddedSeconds';
}
