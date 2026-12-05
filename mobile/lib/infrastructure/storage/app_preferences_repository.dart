import 'dart:convert';

import 'package:aid_presenter/domain/entities/app_preferences.dart';
import 'package:aid_presenter/domain/repositories/app_preferences_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesAppPreferencesRepository
    implements AppPreferencesRepository {
  SharedPreferencesAppPreferencesRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'app_preferences';

  @override
  Future<AppPreferences> load() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return AppPreferences.defaults;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppPreferences.fromJson(decoded);
      }
    } on Object {
      // JSON corrompido volta ao padrão.
    }
    return AppPreferences.defaults;
  }

  @override
  Future<void> save(AppPreferences preferences) =>
      _prefs.setString(_key, jsonEncode(preferences.toJson()));
}
