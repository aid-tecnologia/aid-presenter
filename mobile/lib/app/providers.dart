import 'package:aid_presenter/data/local/app_database.dart' as db;
import 'package:aid_presenter/data/repositories/drift_media_asset_repository.dart';
import 'package:aid_presenter/data/repositories/drift_presentation_repository.dart';
import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/entities/presentation.dart';
import 'package:aid_presenter/domain/repositories/media_asset_repository.dart';
import 'package:aid_presenter/domain/repositories/presentation_repository.dart';
import 'package:aid_presenter/features/library/import_media_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final databaseProvider = Provider<db.AppDatabase>((ref) {
  final database = db.AppDatabase.defaults();
  ref.onDispose(database.close);
  return database;
});

final mediaRepositoryProvider = Provider<MediaAssetRepository>(
  (ref) => DriftMediaAssetRepository(ref.watch(databaseProvider)),
);

final presentationRepositoryProvider = Provider<PresentationRepository>(
  (ref) => DriftPresentationRepository(ref.watch(databaseProvider)),
);

final mediaAssetsProvider = StreamProvider<List<MediaAsset>>(
  (ref) => ref.watch(mediaRepositoryProvider).watchAll(),
);

final presentationsProvider = StreamProvider<List<Presentation>>(
  (ref) => ref.watch(presentationRepositoryProvider).watchAll(),
);

final importServiceProvider = Provider<ImportMediaService>(
  (ref) => ImportMediaService(ref.watch(mediaRepositoryProvider)),
);
