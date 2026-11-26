/// Apresentação salva localmente.
class Presentation {
  const Presentation({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.lastSlideIndex = 0,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int lastSlideIndex;

  Presentation copyWith({String? name, int? lastSlideIndex}) => Presentation(
    id: id,
    name: name ?? this.name,
    createdAt: createdAt,
    updatedAt: updatedAt,
    lastSlideIndex: lastSlideIndex ?? this.lastSlideIndex,
  );
}
