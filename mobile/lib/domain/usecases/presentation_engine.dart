import 'package:flutter/foundation.dart';

import '../entities/media_asset.dart';
import '../entities/presentation.dart';
import '../entities/presentation_item.dart';
import '../entities/slide_ref.dart';

/// Estado resolvido de um slide: arquivo e página dentro dele.
typedef ResolvedSlide = ({MediaAsset asset, int pageNumber});

/// Motor de apresentação independente de transporte e de interface.
///
/// Trabalha apenas com a sequência unificada de [SlideRef], sem saber se o
/// slide veio de um PDF ou de uma imagem.
class PresentationEngine extends ChangeNotifier {
  PresentationEngine({
    required this.presentation,
    required this.items,
    required this.assets,
    this.onIndexChanged,
  }) : slides = buildSlideSequence(items) {
    _index = presentation.lastSlideIndex.clamp(0, slides.length - 1);
  }

  final Presentation presentation;
  final List<PresentationItem> items;
  final Map<String, MediaAsset> assets;
  final Future<void> Function(int index)? onIndexChanged;

  final List<SlideRef> slides;
  int _index = 0;
  bool _paused = false;

  int get index => _index;
  int get total => slides.length;
  bool get paused => _paused;
  bool get hasNext => _index < slides.length - 1;
  bool get hasPrevious => _index > 0;

  SlideRef get currentSlide => slides[_index];

  ResolvedSlide resolve(SlideRef slide) {
    final item = items.firstWhere(
      (element) => element.id == slide.presentationItemId,
    );
    final asset = assets[item.mediaAssetId];
    if (asset == null) {
      throw StateError('Arquivo ${item.mediaAssetId} não está na biblioteca');
    }
    return (asset: asset, pageNumber: slide.pageNumber);
  }

  ResolvedSlide get current => resolve(currentSlide);

  void next() => _goTo(_index + 1);

  void previous() => _goTo(_index - 1);

  void goto(int target) => _goTo(target);

  /// Avança para o primeiro slide do próximo arquivo.
  void nextFile() {
    final currentId = currentSlide.presentationItemId;
    for (var i = _index + 1; i < slides.length; i++) {
      if (slides[i].presentationItemId != currentId) {
        _goTo(i);
        return;
      }
    }
  }

  /// Retrocede para o último slide do arquivo anterior.
  void previousFile() {
    final currentId = currentSlide.presentationItemId;
    for (var i = _index - 1; i >= 0; i--) {
      if (slides[i].presentationItemId != currentId) {
        _goTo(i);
        return;
      }
    }
  }

  void togglePause() {
    _paused = !_paused;
    notifyListeners();
  }

  /// Aplica o índice recebido do DISPLAY/HOST via `SYNC_STATE` (Fase 3).
  void applySync(int index) => _goTo(index);

  void _goTo(int target) {
    if (target < 0 || target >= slides.length || target == _index) return;
    _index = target;
    onIndexChanged?.call(_index);
    notifyListeners();
  }
}
