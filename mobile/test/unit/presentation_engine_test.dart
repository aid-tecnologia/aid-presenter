import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/entities/presentation.dart';
import 'package:aid_presenter/domain/entities/presentation_item.dart';
import 'package:aid_presenter/domain/usecases/presentation_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late PresentationEngine engine;
  final changes = <int>[];

  setUp(() {
    changes.clear();
    final now = DateTime(2026);
    final pdf = MediaAsset(
      id: 'pdf',
      name: 'sample.pdf',
      type: MediaType.pdf,
      localPath: '/tmp/sample.pdf',
      fileSize: 100,
      checksum: 'abc',
      pageCount: 3,
      createdAt: now,
    );
    final image = MediaAsset(
      id: 'image',
      name: 'abertura.png',
      type: MediaType.image,
      localPath: '/tmp/abertura.png',
      fileSize: 50,
      checksum: 'def',
      pageCount: 1,
      createdAt: now,
    );
    engine = PresentationEngine(
      presentation: Presentation(
        id: 'p',
        name: 'Apresentação',
        createdAt: now,
        updatedAt: now,
        lastSlideIndex: 1,
      ),
      items: [
        PresentationItem(
          id: 'item-pdf',
          presentationId: 'p',
          mediaAssetId: 'pdf',
          position: 0,
          pageStart: 1,
          pageEnd: 3,
        ),
        PresentationItem(
          id: 'item-image',
          presentationId: 'p',
          mediaAssetId: 'image',
          position: 1,
          pageStart: 1,
          pageEnd: 1,
        ),
      ],
      assets: {'pdf': pdf, 'image': image},
      onIndexChanged: (index) async => changes.add(index),
    );
  });

  test('restaura o último slide e navega pela sequência unificada', () {
    expect(engine.total, 4);
    expect(engine.index, 1);

    engine.next();
    expect(engine.index, 2);
    expect(engine.current.asset.id, 'pdf');
    expect(engine.current.pageNumber, 3);

    engine.next();
    expect(engine.index, 3);
    expect(engine.current.asset.id, 'image');

    engine.previous();
    expect(engine.index, 2);
    expect(changes, [2, 3, 2]);
  });

  test('avança e retrocede entre arquivos', () {
    engine.goto(1);
    engine.nextFile();
    expect(engine.index, 3);

    engine.previousFile();
    expect(engine.index, 2);
  });

  test('goto, pausa e SYNC_STATE respeitam os limites', () {
    engine.goto(99);
    expect(engine.index, 1);

    engine.goto(-1);
    expect(engine.index, 1);

    engine.togglePause();
    expect(engine.paused, isTrue);

    engine.applySync(0);
    expect(engine.index, 0);
    expect(engine.current.pageNumber, 1);
  });
}
