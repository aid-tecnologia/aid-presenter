import 'dart:ui';

/// Ponto normalizado (0..1) dentro da área do slide.
class InkPoint {
  const InkPoint(this.x, this.y);

  final double x;
  final double y;

  List<double> toJson() => [x, y];

  static InkPoint fromJson(List<dynamic> json) =>
      InkPoint((json[0] as num).toDouble(), (json[1] as num).toDouble());
}

/// Traço de tinta temporário, compartilhado entre HOST e DISPLAY.
class InkStroke {
  const InkStroke({
    required this.id,
    required this.points,
    required this.color,
    required this.width,
    required this.createdAt,
    required this.ttl,
    this.expiresAt,
    this.done = true,
  });

  final String id;
  final List<InkPoint> points;
  final Color color;
  final double width;
  final DateTime createdAt;
  final Duration ttl;
  final DateTime? expiresAt;
  final bool done;

  /// Instante absoluto de expiração, compartilhado com o outro dispositivo.
  DateTime get effectiveExpiry => expiresAt ?? createdAt.add(ttl);

  bool isExpired(DateTime now) => !now.isBefore(effectiveExpiry);

  double opacity(DateTime now) {
    final remaining = effectiveExpiry.difference(now).inMilliseconds;
    final total = ttl.inMilliseconds;
    if (remaining <= 0) return 0;
    final elapsed = total - remaining;
    if (elapsed >= total) return 0;
    // Mantém opaco até 60% da vida e desvanece no restante.
    final fadeStart = (total * 0.6).round();
    if (elapsed <= fadeStart) return 1;
    return 1 - (elapsed - fadeStart) / (total - fadeStart);
  }

  Map<String, dynamic> toPayload() => {
    'strokeId': id,
    'color': color.toARGB32(),
    'width': width,
    'ttlMs': ttl.inMilliseconds,
    'timestamp': createdAt.millisecondsSinceEpoch,
    'expiresAt': effectiveExpiry.millisecondsSinceEpoch,
    'done': done,
    'points': points.map((point) => point.toJson()).toList(),
  };

  factory InkStroke.fromPayload(Map<String, dynamic> json) {
    final rawPoints = (json['points'] as List<dynamic>? ?? const []);
    return InkStroke(
      id: json['strokeId'] as String? ?? '',
      points: [
        for (final raw in rawPoints)
          if (raw is List<dynamic>) InkPoint.fromJson(raw),
      ],
      color: Color(json['color'] as int? ?? 0xFFFF0000),
      width: (json['width'] as num?)?.toDouble() ?? 4,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      ),
      ttl: Duration(milliseconds: json['ttlMs'] as int? ?? 5000),
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(json['expiresAt'] as int),
      done: json['done'] as bool? ?? true,
    );
  }
}
