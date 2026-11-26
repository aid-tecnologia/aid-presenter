import 'package:aid_presenter/data/local/app_database.dart' as db;
import 'package:aid_presenter/domain/entities/media_asset.dart' as domain;
import 'package:aid_presenter/domain/repositories/media_asset_repository.dart';
import 'package:drift/drift.dart';

/// Repositório de biblioteca persistido em SQLite via Drift.
class DriftMediaAssetRepository implements MediaAssetRepository {
  const DriftMediaAssetRepository(this._database);

  final db.AppDatabase _database;

  @override
  Stream<List<domain.MediaAsset>> watchAll() {
    final query = _database.select(_database.mediaAssetEntries)
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)]);
    return query.map(_map).watch();
  }

  @override
  Future<List<domain.MediaAsset>> getAll() =>
      _database.select(_database.mediaAssetEntries).map(_map).get();

  @override
  Future<domain.MediaAsset?> getById(String id) async {
    final query = _database.select(_database.mediaAssetEntries)
      ..where((table) => table.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<void> insert(domain.MediaAsset asset) async {
    await _database
        .into(_database.mediaAssetEntries)
        .insert(
          db.MediaAssetEntriesCompanion.insert(
            id: asset.id,
            name: asset.name,
            type: asset.type,
            localPath: asset.localPath,
            fileSize: asset.fileSize,
            checksum: asset.checksum,
            pageCount: asset.pageCount,
            thumbnailPath: Value(asset.thumbnailPath),
            createdAt: asset.createdAt,
          ),
        );
  }

  @override
  Future<void> rename(String id, String name) async {
    await (_database.update(_database.mediaAssetEntries)
          ..where((table) => table.id.equals(id)))
        .write(db.MediaAssetEntriesCompanion(name: Value(name)));
  }

  @override
  Future<void> delete(String id) async {
    await (_database.delete(
      _database.mediaAssetEntries,
    )..where((table) => table.id.equals(id))).go();
  }

  domain.MediaAsset _map(db.MediaAssetEntry row) => domain.MediaAsset(
    id: row.id,
    name: row.name,
    type: row.type,
    localPath: row.localPath,
    fileSize: row.fileSize,
    checksum: row.checksum,
    pageCount: row.pageCount,
    thumbnailPath: row.thumbnailPath,
    createdAt: row.createdAt,
  );
}
