/// Tempo acumulado por slide em uma apresentação.
abstract interface class SlideTimingRepository {
  Future<Map<int, Duration>> allFor(String presentationId);

  Future<void> save(String presentationId, Map<int, Duration> times);

  Future<void> clear(String presentationId);
}
