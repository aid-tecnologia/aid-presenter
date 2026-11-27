import 'dart:convert';

import 'package:aid_presenter/domain/repositories/presenter_notes_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persiste anotações em SharedPreferences, separadas por apresentação.
class SharedPreferencesPresenterNotesRepository
    implements PresenterNotesRepository {
  SharedPreferencesPresenterNotesRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'presenter_notes';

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
  Future<String?> get(String presentationId, int slideIndex) async {
    final byPresentation = _read()[presentationId];
    if (byPresentation is! Map<String, dynamic>) return null;
    return byPresentation[slideIndex.toString()] as String?;
  }

  @override
  Future<void> set(String presentationId, int slideIndex, String text) async {
    final data = _read();
    final byPresentation =
        data[presentationId] as Map<String, dynamic>? ?? <String, dynamic>{};
    final key = slideIndex.toString();
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      byPresentation.remove(key);
    } else {
      byPresentation[key] = text;
    }
    if (byPresentation.isEmpty) {
      data.remove(presentationId);
    } else {
      data[presentationId] = byPresentation;
    }
    await _write(data);
  }

  @override
  Future<Map<int, String>> allFor(String presentationId) async {
    final byPresentation = _read()[presentationId];
    if (byPresentation is! Map<String, dynamic>) return const {};
    return {
      for (final entry in byPresentation.entries)
        if (int.tryParse(entry.key) != null && entry.value is String)
        int.parse(entry.key): entry.value as String,
    };
  }

  @override
  Future<void> clear(String presentationId) async {
    final data = _read()..remove(presentationId);
    await _write(data);
  }
}
