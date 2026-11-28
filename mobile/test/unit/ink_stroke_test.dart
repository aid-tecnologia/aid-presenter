import 'dart:ui';

import 'package:aid_presenter/features/presentation/ink_controller.dart';
import 'package:aid_presenter/shared/models/ink_stroke.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('traço serializa e desserializa mantendo pontos e TTL', () {
    final stroke = InkStroke(
      id: 'ink-1',
      points: const [InkPoint(0.1, 0.2), InkPoint(0.3, 0.4)],
      color: const Color(0xFFFF0000),
      width: 6,
      createdAt: DateTime.fromMillisecondsSinceEpoch(1000),
      ttl: const Duration(seconds: 5),
    );

    final payload = stroke.toPayload();
    final decoded = InkStroke.fromPayload(payload);

    expect(decoded.id, 'ink-1');
    expect(decoded.points, hasLength(2));
    expect(decoded.points.first.x, closeTo(0.1, 0.0001));
    expect(decoded.width, 6);
    expect(decoded.ttl, const Duration(seconds: 5));
    expect(decoded.done, isTrue);
    expect(decoded.effectiveExpiry, stroke.effectiveExpiry);
  });

  test('opacidade cai a zero após o TTL', () {
    final created = DateTime.fromMillisecondsSinceEpoch(1000);
    final stroke = InkStroke(
      id: 'ink-1',
      points: const [InkPoint(0.5, 0.5)],
      color: const Color(0xFFFF0000),
      width: 4,
      createdAt: created,
      ttl: const Duration(seconds: 5),
    );

    expect(stroke.opacity(created), 1);
    expect(
      stroke.opacity(created.add(const Duration(seconds: 4))),
      lessThan(1),
    );
    expect(stroke.isExpired(created.add(const Duration(seconds: 5))), isTrue);
    expect(stroke.opacity(created.add(const Duration(seconds: 6))), 0);
  });

  test('controller notifica snapshot e limpa traços', () async {
    final controller = InkController(ttl: const Duration(seconds: 1));
    addTearDown(controller.dispose);
    InkStroke? sent;
    controller.onSnapshot = (stroke) => sent = stroke;

    controller.begin(0.1, 0.2);
    controller.update(0.3, 0.4);
    controller.end();

    expect(sent, isNotNull);
    expect(sent!.points, hasLength(2));
    expect(sent!.done, isTrue);
    expect(controller.hasStrokes, isTrue);

    controller.clear();
    expect(controller.hasStrokes, isFalse);
  });
}
