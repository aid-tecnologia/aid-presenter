import 'package:aid_presenter/data/local/app_database.dart' as db;
import 'package:aid_presenter/domain/entities/presentation.dart';
import 'package:aid_presenter/domain/entities/presentation_item.dart';
import 'package:aid_presenter/domain/repositories/presentation_repository.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Repositório de apresentações persistido em SQLite via Drift.
class DriftPresentationRepository implements PresentationRepository {
  const DriftPresentationRepository(this._database);

  final db.AppDatabase _database;
  static const _uuid = Uuid();

  @override
  Stream<List<Presentation>> watchAll() {
    final query = _database.select(_database.presentationEntries)
      ..orderBy([(table) => OrderingTerm.desc(table.updatedAt)]);
    return query.map(_mapPresentation).watch();
  }

  @override
  Future<List<Presentation>> getAll() => _database
      .select(_database.presentationEntries)
      .map(_mapPresentation)
      .get();

  @override
  Future<Presentation?> getById(String id) async {
    final query = _database.select(_database.presentationEntries)
      ..where((table) => table.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _mapPresentation(row);
  }

  @override
  Stream<List<PresentationItem>> watchItems(String presentationId) {
    final query = _database.select(_database.presentationItemEntries)
      ..where((table) => table.presentationId.equals(presentationId))
      ..orderBy([(table) => OrderingTerm.asc(table.position)]);
    return query.map(_mapItem).watch();
  }

  @override
  Future<List<PresentationItem>> getItems(String presentationId) async {
    final query = _database.select(_database.presentationItemEntries)
      ..where((table) => table.presentationId.equals(presentationId))
      ..orderBy([(table) => OrderingTerm.asc(table.position)]);
    return (await query.get()).map(_mapItem).toList();
  }

  @override
  Future<String> create(String name, List<PresentationItemDraft> items) async {
    final now = DateTime.now();
    final id = _uuid.v4();
    await _database.batch((batch) {
      batch.insert(
        _database.presentationEntries,
        db.PresentationEntriesCompanion.insert(
          id: id,
          name: name,
          createdAt: now,
          updatedAt: now,
        ),
      );
      for (final item in items) {
        batch.insert(
          _database.presentationItemEntries,
          _itemCompanion(id, item),
        );
      }
    });
    return id;
  }

  @override
  Future<void> update(
    String id,
    String name,
    List<PresentationItemDraft> items,
  ) async {
    await _database.batch((batch) {
      batch.update(
        _database.presentationEntries,
        db.PresentationEntriesCompanion(
          name: Value(name),
          updatedAt: Value(DateTime.now()),
        ),
        where: (table) => table.id.equals(id),
      );
      batch.deleteWhere(
        _database.presentationItemEntries,
        (table) => table.presentationId.equals(id),
      );
      for (final item in items) {
        batch.insert(
          _database.presentationItemEntries,
          _itemCompanion(id, item),
        );
      }
    });
  }

  @override
  Future<void> setLastSlide(String id, int index) async {
    await (_database.update(_database.presentationEntries)
          ..where((table) => table.id.equals(id)))
        .write(db.PresentationEntriesCompanion(lastSlideIndex: Value(index)));
  }

  @override
  Future<void> delete(String id) async {
    await _database.batch((batch) {
      batch.deleteWhere(
        _database.presentationItemEntries,
        (table) => table.presentationId.equals(id),
      );
      batch.deleteWhere(
        _database.presentationEntries,
        (table) => table.id.equals(id),
      );
    });
  }

  db.PresentationItemEntriesCompanion _itemCompanion(
    String presentationId,
    PresentationItemDraft item,
  ) => db.PresentationItemEntriesCompanion.insert(
    id: _uuid.v4(),
    presentationId: presentationId,
    mediaAssetId: item.mediaAssetId,
    position: item.position,
    pageStart: item.pageStart,
    pageEnd: item.pageEnd,
  );

  Presentation _mapPresentation(db.PresentationEntry row) => Presentation(
    id: row.id,
    name: row.name,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    lastSlideIndex: row.lastSlideIndex,
  );

  PresentationItem _mapItem(db.PresentationItemEntry row) => PresentationItem(
    id: row.id,
    presentationId: row.presentationId,
    mediaAssetId: row.mediaAssetId,
    position: row.position,
    pageStart: row.pageStart,
    pageEnd: row.pageEnd,
  );
}
