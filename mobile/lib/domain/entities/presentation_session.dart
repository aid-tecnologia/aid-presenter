/// Registro de uma sessão de apresentação no HOST.
class PresentationSession {
  const PresentationSession({
    required this.id,
    required this.presentationId,
    required this.presentationName,
    required this.startedAt,
    required this.endedAt,
    required this.lastSlideIndex,
    required this.totalSlides,
  });

  final String id;
  final String presentationId;
  final String presentationName;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int lastSlideIndex;
  final int totalSlides;

  bool get isActive => endedAt == null;

  /// Concluída quando o último slide foi alcançado antes de encerrar.
  bool get completed => totalSlides > 0 && lastSlideIndex >= totalSlides - 1;

  Duration durationAt(DateTime now) =>
      (endedAt ?? now).difference(startedAt);

  Duration get duration => durationAt(DateTime.now());

  double get progress {
    if (totalSlides <= 0) return 0;
    return ((lastSlideIndex + 1) / totalSlides).clamp(0.0, 1.0);
  }
}