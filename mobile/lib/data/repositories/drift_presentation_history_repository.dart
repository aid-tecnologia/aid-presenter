import 'package:aid_presenter/data/local/app_database.dart' as db;
import 'package:aid_presenter/domain/entities/presentation_session.dart';
import 'package:aid_presenter/domain/repositories/presentation_history_repository.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Histórico de apresentações persistido em SQLite via Drift.
class DriftPresentationHistoryRepository
    implements PresentationHistoryRepository {
  const DriftPresentationHistoryRepository(this._database);

  final db.AppDatabase _database;
  static const _uuid = Uuid();

  @override
  Future<String> startSession({
    required String presentationId,
    required String presentationName,
    required int totalSlides,
    required int initialIndex,
  }) async {
    final now = DateTime.now();
    final nowMillis = now.millisecondsSinceEpoch;
    final id = _uuid.v4();
    await _database.transaction(() async {
      // Uma sessão ativa por vez; sessões órfãs de uma queda são encerradas.
      await (_database.update(_database.presentationSessionEntries)
            ..where((table) => table.endedAt.isNull()))
          .write(
            db.PresentationSessionEntriesCompanion(endedAt: Value(nowMillis)),
          );
      await _database
          .into(_database.presentationSessionEntries)
          .insert(
            db.PresentationSessionEntriesCompanion.insert(
              id: id,
              presentationId: presentationId,
              presentationName: presentationName,
              startedAt: nowMillis,
              lastSlideIndex: initialIndex,
              totalSlides: totalSlides,
            ),
          );
    });
    return id;
  }

  @override
  Future<void> updateSlide(String sessionId, int slideIndex) async {
    await (_database.update(_database.presentationSessionEntries)
          ..where((table) => table.id.equals(sessionId)))
        .write(
          db.PresentationSessionEntriesCompanion(
            lastSlideIndex: Value(slideIndex),
          ),
        );
  }

  @override
  Future<void> finishSession(String sessionId, {int? lastSlideIndex}) async {
    await (_database.update(_database.presentationSessionEntries)
          ..where(
            (table) => table.id.equals(sessionId) & table.endedAt.isNull(),
          ))
        .write(
          db.PresentationSessionEntriesCompanion(
            endedAt: Value(DateTime.now().millisecondsSinceEpoch),
            lastSlideIndex: lastSlideIndex == null
                ? const Value.absent()
                : Value(lastSlideIndex),
          ),
        );
  }

  @override
  Stream<List<PresentationSession>> watchAll() {
    final query = _database.select(_database.presentationSessionEntries)
      ..orderBy([(table) => OrderingTerm.desc(table.startedAt)]);
    return query.map(_mapSession).watch();
  }

  @override
  Future<List<PresentationSession>> getAll() async {
    final query = _database.select(_database.presentationSessionEntries)
      ..orderBy([(table) => OrderingTerm.desc(table.startedAt)]);
    return (await query.get()).map(_mapSession).toList();
  }

  @override
  Future<void> delete(String sessionId) async {
    await (_database.delete(_database.presentationSessionEntries)
          ..where((table) => table.id.equals(sessionId)))
        .go();
  }

  @override
  Future<void> clear() => _database.delete(_database.presentationSessionEntries).go();

  PresentationSession _mapSession(db.PresentationSessionEntry row) =>
      PresentationSession(
        id: row.id,
        presentationId: row.presentationId,
        presentationName: row.presentationName,
        startedAt: DateTime.fromMillisecondsSinceEpoch(row.startedAt),
        endedAt: row.endedAt == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(row.endedAt!),
        lastSlideIndex: row.lastSlideIndex,
        totalSlides: row.totalSlides,
      );
}