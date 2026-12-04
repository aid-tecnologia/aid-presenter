import '../entities/presentation_session.dart';

/// Persistência do histórico de apresentações.
abstract interface class PresentationHistoryRepository {
  /// Inicia uma sessão e encerra qualquer sessão ativa anterior.
  Future<String> startSession({
    required String presentationId,
    required String presentationName,
    required int totalSlides,
    required int initialIndex,
  });

  Future<void> updateSlide(String sessionId, int slideIndex);

  Future<void> finishSession(String sessionId, {int? lastSlideIndex});

  Stream<List<PresentationSession>> watchAll();

  Future<List<PresentationSession>> getAll();

  Future<void> delete(String sessionId);

  Future<void> clear();
}