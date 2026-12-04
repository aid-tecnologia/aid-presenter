/// Preferências de alerta do cronômetro de apresentação.
///
/// Durações iguais a [Duration.zero] desativam o alerta correspondente.
class TimerPreferences {
  const TimerPreferences({
    this.alertInterval = Duration.zero,
    this.target = Duration.zero,
  });

  static const none = TimerPreferences();

  /// Alerta recorrente a cada intervalo (ex.: a cada 5 minutos).
  final Duration alertInterval;

  /// Limite total planejado para a apresentação.
  final Duration target;

  bool get hasAlerts =>
      alertInterval > Duration.zero || target > Duration.zero;

  TimerPreferences copyWith({Duration? alertInterval, Duration? target}) {
    return TimerPreferences(
      alertInterval: alertInterval ?? this.alertInterval,
      target: target ?? this.target,
    );
  }

  Map<String, dynamic> toJson() => {
    'alertIntervalMinutes': alertInterval.inMinutes,
    'targetMinutes': target.inMinutes,
  };

  factory TimerPreferences.fromJson(Map<String, dynamic> json) {
    final interval = (json['alertIntervalMinutes'] as num?)?.toInt() ?? 0;
    final target = (json['targetMinutes'] as num?)?.toInt() ?? 0;
    return TimerPreferences(
      alertInterval: Duration(minutes: interval < 0 ? 0 : interval),
      target: Duration(minutes: target < 0 ? 0 : target),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TimerPreferences &&
      other.alertInterval == alertInterval &&
      other.target == target;

  @override
  int get hashCode => Object.hash(alertInterval, target);
}
