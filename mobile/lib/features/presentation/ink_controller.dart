import 'dart:async';
import 'dart:ui';

import 'package:aid_presenter/shared/models/ink_stroke.dart';
import 'package:flutter/foundation.dart';

/// Estado dos traços temporários, com expiração automática.
class InkController extends ChangeNotifier {
  InkController({this.ttl = const Duration(seconds: 5)});

  final Duration ttl;
  final Map<String, InkStroke> _strokes = {};
  Timer? _timer;
  String? _activeId;
  int _counter = 0;

  /// Chamado a cada atualização do traço ativo, para envio ao outro dispositivo.
  void Function(InkStroke stroke)? onSnapshot;

  Iterable<InkStroke> get strokes => _strokes.values;

  bool get hasStrokes => _strokes.isNotEmpty;

  void _ensureTicker() {
    _timer ??= Timer.periodic(const Duration(milliseconds: 100), (_) {
      final now = DateTime.now();
      final before = _strokes.length;
      _strokes.removeWhere((_, stroke) => stroke.isExpired(now));
      if (_strokes.length != before || _strokes.isNotEmpty) notifyListeners();
      if (_strokes.isEmpty && _activeId == null) stopTicker();
    });
  }

  void stopTicker() {
    _timer?.cancel();
    _timer = null;
  }

  void begin(double x, double y, {Color color = const Color(0xFFFFEB3B)}) {
    _activeId = 'ink-${DateTime.now().microsecondsSinceEpoch}-${_counter++}';
    _strokes[_activeId!] = InkStroke(
      id: _activeId!,
      points: [InkPoint(x, y)],
      color: color,
      width: 6,
      createdAt: DateTime.now(),
      ttl: ttl,
      done: false,
    );
    _ensureTicker();
    _emitActive();
  }

  void update(double x, double y) {
    final id = _activeId;
    if (id == null) return;
    final stroke = _strokes[id];
    if (stroke == null) return;
    _strokes[id] = InkStroke(
      id: stroke.id,
      points: [...stroke.points, InkPoint(x, y)],
      color: stroke.color,
      width: stroke.width,
      createdAt: stroke.createdAt,
      ttl: stroke.ttl,
      done: false,
    );
    _emitActive();
  }

  void end() {
    final id = _activeId;
    if (id == null) return;
    final stroke = _strokes[id];
    if (stroke != null) {
      _strokes[id] = InkStroke(
        id: stroke.id,
        points: stroke.points,
        color: stroke.color,
        width: stroke.width,
        createdAt: stroke.createdAt,
        ttl: stroke.ttl,
        done: true,
      );
    }
    final finished = _strokes[id];
    _activeId = null;
    _emit(finished);
  }

  void _emitActive() {
    final id = _activeId;
    if (id != null) _emit(_strokes[id]);
  }

  void _emit(InkStroke? stroke) {
    if (stroke != null) onSnapshot?.call(stroke);
    notifyListeners();
  }

  /// Aplica um traço recebido do outro dispositivo.
  void apply(InkStroke stroke) {
    _strokes[stroke.id] = stroke;
    _ensureTicker();
    notifyListeners();
  }

  void clear() {
    _strokes.clear();
    _activeId = null;
    stopTicker();
    notifyListeners();
  }

  @override
  void dispose() {
    stopTicker();
    super.dispose();
  }
}
