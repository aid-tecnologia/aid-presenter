import 'presentation_item.dart';

/// Identidade estável de um slide na sequência unificada da apresentação.
class SlideRef {
  const SlideRef({required this.presentationItemId, required this.pageNumber});

  final String presentationItemId;
  final int pageNumber;

  @override
  bool operator ==(Object other) =>
      other is SlideRef &&
      other.presentationItemId == presentationItemId &&
      other.pageNumber == pageNumber;

  @override
  int get hashCode => Object.hash(presentationItemId, pageNumber);
}

/// Deriva a sequência de slides a partir dos itens ordenados.
List<SlideRef> buildSlideSequence(List<PresentationItem> items) {
  final sorted = [...items]..sort((a, b) => a.position.compareTo(b.position));
  return [
    for (final item in sorted)
      for (var page = item.pageStart; page <= item.pageEnd; page++)
        SlideRef(presentationItemId: item.id, pageNumber: page),
  ];
}
