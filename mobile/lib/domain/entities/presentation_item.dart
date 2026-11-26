/// Item de uma apresentação: um arquivo e o intervalo de páginas usado dele.
class PresentationItem {
  const PresentationItem({
    required this.id,
    required this.presentationId,
    required this.mediaAssetId,
    required this.position,
    required this.pageStart,
    required this.pageEnd,
  });

  final String id;
  final String presentationId;
  final String mediaAssetId;
  final int position;
  final int pageStart;
  final int pageEnd;

  int get pageCount => pageEnd - pageStart + 1;
}

/// Dados necessários para criar ou atualizar um item, sem id persistido.
class PresentationItemDraft {
  const PresentationItemDraft({
    required this.mediaAssetId,
    required this.position,
    this.pageStart = 1,
    this.pageEnd = 1,
  });

  final String mediaAssetId;
  final int position;
  final int pageStart;
  final int pageEnd;
}
