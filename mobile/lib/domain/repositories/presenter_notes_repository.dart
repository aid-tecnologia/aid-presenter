/// Anotações privadas do apresentador, uma por slide de uma apresentação.
abstract interface class PresenterNotesRepository {
  Future<String?> get(String presentationId, int slideIndex);

  Future<void> set(String presentationId, int slideIndex, String text);

  Future<Map<int, String>> allFor(String presentationId);

  Future<void> clear(String presentationId);
}
