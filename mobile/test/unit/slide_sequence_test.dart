import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/entities/presentation_item.dart';
import 'package:aid_presenter/domain/entities/slide_ref.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'sequência unificada respeta intervalos de página e ordem dos itens',
    () {
      final items = [
        PresentationItem(
          id: 'pdf',
          presentationId: 'p',
          mediaAssetId: 'a1',
          position: 1,
          pageStart: 3,
          pageEnd: 5,
        ),
        PresentationItem(
          id: 'image',
          presentationId: 'p',
          mediaAssetId: 'a2',
          position: 0,
          pageStart: 1,
          pageEnd: 1,
        ),
      ];

      final slides = buildSlideSequence(items);

      expect(slides, [
        const SlideRef(presentationItemId: 'image', pageNumber: 1),
        const SlideRef(presentationItemId: 'pdf', pageNumber: 3),
        const SlideRef(presentationItemId: 'pdf', pageNumber: 4),
        const SlideRef(presentationItemId: 'pdf', pageNumber: 5),
      ]);
    },
  );

  test('extensões aceitas mapeiam para o tipo correto', () {
    expect(MediaTypeX.fromExtension('pdf'), MediaType.pdf);
    expect(MediaTypeX.fromExtension('JPG'), MediaType.image);
    expect(MediaTypeX.fromExtension('webp'), MediaType.image);
    expect(MediaTypeX.fromExtension('txt'), isNull);
  });
}
