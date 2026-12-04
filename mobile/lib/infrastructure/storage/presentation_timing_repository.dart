import 'dart:convert';

import 'package:aid_presenter/domain/entities/timer_preferences.dart';
import 'package:aid_presenter/domain/repositories/slide_timing_repository.dart';
import 'package:aid_presenter/domain/repositories/timer_preferences_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persiste o tempo por slide em SharedPreferences, separado por apresentação.
class SharedPreferencesSlideTimingRepository implements SlideTimingRepository {
  SharedPreferencesSlideTimingRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'slide_timing';

  Map<String, dynamic> _read() {
    final raw = _prefs.getString(_key);
    if (raw == null) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } on Object {
      // JSON corrompido é descartado.
    }
    return <String, dynamic>{};
  }

  Future<void> _write(Map<String, dynamic> data) =>
      _prefs.setString(_key, jsonEncode(data));

  @override
  Future<Map<int, Duration>> allFor(String presentationId) async {
    final byPresentation = _read()[presentationId];
    if (byPresentation is! Map<String, dynamic>) return const {};
    return {
      for (final entry in byPresentation.entries)
        if (int.tryParse(entry.key) != null && entry.value is num)
          int.parse(entry.key): Duration(
            seconds: (entry.value as num).toInt(),
          ),
    };
  }

  @override
  Future<void> save(String presentationId, Map<int, Duration> times) async {
    final data = _read();
    if (times.isEmpty) {
      data.remove(presentationId);
    } else {
      data[presentationId] = {
        for (final entry in times.entries)
          entry.key.toString(): entry.value.inSeconds,
      };
    }
    await _write(data);
  }

  @override
  Future<void> clear(String presentationId) async {
    final data = _read()..remove(presentationId);
    await _write(data);
  }
}

/// Preferências globais de alerta do cronômetro.
class SharedPreferencesTimerPreferencesRepository
    implements TimerPreferencesRepository {
  SharedPreferencesTimerPreferencesRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'presentation_timer_preferences';

  @override
  Future<TimerPreferences> load() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return TimerPreferences.none;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return TimerPreferences.fromJson(decoded);
      }
    } on Object {
      // JSON corrompido volta ao padrão.
    }
    return TimerPreferences.none;
  }

  @override
  Future<void> save(TimerPreferences preferences) =>
      _prefs.setString(_key, jsonEncode(preferences.toJson()));
}
