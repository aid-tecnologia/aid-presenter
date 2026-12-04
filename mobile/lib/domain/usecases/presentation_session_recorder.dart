import 'dart:async';

import '../repositories/presentation_history_repository.dart';

/// Registra a sessão de uma apresentação no histórico enquanto o HOST controla.
///
/// Compartilhado pelos três HOSTs (Wi-Fi, Bluetooth e Relay) para que qualquer
/// apresentação conduzida apareça no histórico. O repositório garante que só
/// existe uma sessão ativa por vez; este recorte apenas evita chamadas
/// redundantes e mantém o índice do último slide conhecido.
class PresentationSessionRecorder {
  PresentationSessionRecorder(this._repository);

  final PresentationHistoryRepository _repository;

  String? _sessionId;
  int _lastIndex = 0;
  bool _starting = false;

  String? get sessionId => _sessionId;

  bool get isRecording => _sessionId != null;

  /// Abre uma sessão. Repetir a chamada enquanto já há sessão ativa é ignorado.
  ///
  /// Falhas de persistência não podem impedir a apresentação de começar.
  Future<void> start({
    required String presentationId,
    required String presentationName,
    required int totalSlides,
    required int initialIndex,
  }) async {
    if (_sessionId != null || _starting) return;
    _starting = true;
    _lastIndex = initialIndex;
    try {
      _sessionId = await _repository.startSession(
        presentationId: presentationId,
        presentationName: presentationName,
        totalSlides: totalSlides,
        initialIndex: initialIndex,
      );
    } on Object {
      // O histórico é acessório: nunca bloqueia o controle.
    } finally {
      _starting = false;
    }
  }

  /// Atualiza o slide atual, se mudou e há sessão ativa.
  Future<void> updateSlide(int index) async {
    final sessionId = _sessionId;
    if (sessionId == null || index == _lastIndex) return;
    _lastIndex = index;
    try {
      await _repository.updateSlide(sessionId, index);
    } on Object {
      // Ignora falhas pontuais de persistência.
    }
  }

  /// Encerra a sessão. Idempotente: chamar de novo não faz nada.
  Future<void> finish({int? lastSlideIndex}) async {
    final sessionId = _sessionId;
    if (sessionId == null) return;
    _sessionId = null;
    try {
      await _repository.finishSession(
        sessionId,
        lastSlideIndex: lastSlideIndex ?? _lastIndex,
      );
    } on Object {
      // Ignora falhas pontuais de persistência.
    }
  }
}
