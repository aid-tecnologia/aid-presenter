import 'package:aid_presenter/data/local/app_database.dart';
import 'package:aid_presenter/data/repositories/drift_media_asset_repository.dart';
import 'package:aid_presenter/data/repositories/drift_presentation_repository.dart';
import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/entities/presentation_item.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'biblioteca e apresentações persistem e restauram intervalos de página',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      final mediaRepository = DriftMediaAssetRepository(database);
      final presentationRepository = DriftPresentationRepository(database);

      await mediaRepository.insert(
        MediaAsset(
          id: 'asset-1',
          name: 'Conexões que movem.pdf',
          type: MediaType.pdf,
          localPath: '/tmp/sample.pdf',
          fileSize: 1024,
          checksum: 'abc',
          pageCount: 8,
          createdAt: DateTime.now(),
        ),
      );

      final id = await presentationRepository.create('Minha apresentação', [
        const PresentationItemDraft(
          mediaAssetId: 'asset-1',
          position: 0,
          pageStart: 1,
          pageEnd: 5,
        ),
      ]);

      final items = await presentationRepository.getItems(id);
      expect(items, hasLength(1));
      expect(items.first.pageStart, 1);
      expect(items.first.pageEnd, 5);

      await mediaRepository.rename('asset-1', 'Novo nome.pdf');
      final renamed = await mediaRepository.getById('asset-1');
      expect(renamed?.name, 'Novo nome.pdf');

      final assets = await mediaRepository.getAll();
      expect(assets, hasLength(1));
    },
  );
}
