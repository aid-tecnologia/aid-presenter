import 'package:aid_presenter/domain/entities/media_asset.dart' as domain;
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class MediaAssetEntries extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => textEnum<domain.MediaType>()();
  TextColumn get localPath => text()();
  IntColumn get fileSize => integer()();
  TextColumn get checksum => text()();
  IntColumn get pageCount => integer()();
  TextColumn get thumbnailPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class PresentationEntries extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get lastSlideIndex => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class PresentationItemEntries extends Table {
  TextColumn get id => text()();
  TextColumn get presentationId => text()();
  TextColumn get mediaAssetId => text()();
  IntColumn get position => integer()();
  IntColumn get pageStart => integer()();
  IntColumn get pageEnd => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class PresentationSessionEntries extends Table {
  TextColumn get id => text()();
  TextColumn get presentationId => text()();
  TextColumn get presentationName => text()();
  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer().nullable()();
  IntColumn get lastSlideIndex => integer()();
  IntColumn get totalSlides => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    MediaAssetEntries,
    PresentationEntries,
    PresentationItemEntries,
    PresentationSessionEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.defaults() : super(driftDatabase(name: 'aid_presenter'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(presentationSessionEntries);
      }
    },
  );
}
