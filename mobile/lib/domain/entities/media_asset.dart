/// Tipo de conteúdo suportado na biblioteca.
enum MediaType { pdf, image }

/// Arquivo importado e armazenado localmente.
class MediaAsset {
  const MediaAsset({
    required this.id,
    required this.name,
    required this.type,
    required this.localPath,
    required this.fileSize,
    required this.checksum,
    required this.pageCount,
    this.thumbnailPath,
    required this.createdAt,
  });

  final String id;
  final String name;
  final MediaType type;
  final String localPath;
  final int fileSize;
  final String checksum;
  final int pageCount;
  final String? thumbnailPath;
  final DateTime createdAt;

  bool get isPdf => type == MediaType.pdf;

  MediaAsset copyWith({String? name}) => MediaAsset(
    id: id,
    name: name ?? this.name,
    type: type,
    localPath: localPath,
    fileSize: fileSize,
    checksum: checksum,
    pageCount: pageCount,
    thumbnailPath: thumbnailPath,
    createdAt: createdAt,
  );
}

/// Extensão de arquivo aceita na importação.
extension MediaTypeX on MediaType {
  String get label => switch (this) {
    MediaType.pdf => 'PDF',
    MediaType.image => 'Imagem',
  };

  static MediaType? fromExtension(String extension) =>
      switch (extension.toLowerCase()) {
        'pdf' => MediaType.pdf,
        'jpg' || 'jpeg' || 'png' || 'webp' => MediaType.image,
        _ => null,
      };
}
