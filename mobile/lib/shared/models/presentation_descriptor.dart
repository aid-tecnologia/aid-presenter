/// Descrição de um arquivo enviada do HOST para o DISPLAY.
class SlideAssetDescriptor {
  const SlideAssetDescriptor({
    required this.assetId,
    required this.name,
    required this.type,
    required this.url,
    required this.checksum,
    required this.pageCount,
    required this.pageStart,
    required this.pageEnd,
  });

  final String assetId;
  final String name;
  final String type;
  final String url;
  final String checksum;
  final int pageCount;
  final int pageStart;
  final int pageEnd;

  bool get isPdf => type == 'pdf';

  Map<String, dynamic> toJson() => {
    'assetId': assetId,
    'name': name,
    'type': type,
    'url': url,
    'checksum': checksum,
    'pageCount': pageCount,
    'pageStart': pageStart,
    'pageEnd': pageEnd,
  };

  factory SlideAssetDescriptor.fromJson(Map<String, dynamic> json) =>
      SlideAssetDescriptor(
        assetId: json['assetId'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        url: json['url'] as String,
        checksum: json['checksum'] as String,
        pageCount: json['pageCount'] as int,
        pageStart: json['pageStart'] as int,
        pageEnd: json['pageEnd'] as int,
      );
}

/// Metadados da apresentação enviados no evento PRESENTATION_CHANGED.
class PresentationDescriptor {
  const PresentationDescriptor({
    required this.id,
    required this.name,
    required this.items,
    this.initialIndex = 0,
  });

  final String id;
  final String name;
  final List<SlideAssetDescriptor> items;
  final int initialIndex;

  int get totalSlides =>
      items.fold(0, (sum, item) => sum + (item.pageEnd - item.pageStart + 1));

  /// Resolve um índice absoluto para (arquivo, página).
  ({SlideAssetDescriptor asset, int pageNumber}) resolve(int index) {
    var cursor = 0;
    for (final item in items) {
      final count = item.pageEnd - item.pageStart + 1;
      if (index < cursor + count) {
        return (asset: item, pageNumber: item.pageStart + (index - cursor));
      }
      cursor += count;
    }
    throw RangeError.range(index, 0, totalSlides - 1);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'items': [for (final item in items) item.toJson()],
    'initialIndex': initialIndex,
  };

  factory PresentationDescriptor.fromJson(Map<String, dynamic> json) =>
      PresentationDescriptor(
        id: json['id'] as String,
        name: json['name'] as String,
        items: [
          for (final item in json['items'] as List<dynamic>)
            SlideAssetDescriptor.fromJson(item as Map<String, dynamic>),
        ],
        initialIndex: json['initialIndex'] as int? ?? 0,
      );
}
