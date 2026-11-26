import '../entities/presentation.dart';
import '../entities/presentation_item.dart';

/// Contrato de persistência das apresentações.
abstract interface class PresentationRepository {
  Stream<List<Presentation>> watchAll();

  Future<List<Presentation>> getAll();

  Future<Presentation?> getById(String id);

  Stream<List<PresentationItem>> watchItems(String presentationId);

  Future<List<PresentationItem>> getItems(String presentationId);

  Future<String> create(String name, List<PresentationItemDraft> items);

  Future<void> update(
    String id,
    String name,
    List<PresentationItemDraft> items,
  );

  Future<void> setLastSlide(String id, int index);

  Future<void> delete(String id);
}
