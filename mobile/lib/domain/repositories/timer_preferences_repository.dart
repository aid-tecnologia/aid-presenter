import '../entities/timer_preferences.dart';

/// Preferências de alerta do cronômetro, compartilhadas entre apresentações.
abstract interface class TimerPreferencesRepository {
  Future<TimerPreferences> load();

  Future<void> save(TimerPreferences preferences);
}
