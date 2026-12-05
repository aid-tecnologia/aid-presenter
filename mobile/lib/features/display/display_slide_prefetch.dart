import 'package:aid_presenter/infrastructure/storage/display_cache.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_display_client.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/shared/protocols/display_transport_source.dart';

/// Aquece o cache com o arquivo do próximo slide, sem efeitos visuais.
///
/// Em Bluetooth/Relay o arquivo só é aproveitado se já tiver chegado por
/// `TRANSFER_COMPLETE`; no Wi-Fi ele pode ser baixado do HOST. Falhas são
/// ignoradas porque o carregamento normal fará uma nova tentativa.
Future<void> prefetchNextDisplaySlide({
  required PresentationDescriptor descriptor,
  required int currentIndex,
  required DisplayCache cache,
  required DisplayTransportSource? source,
}) async {
  final nextIndex = currentIndex + 1;
  if (nextIndex >= descriptor.totalSlides) return;

  try {
    final resolved = descriptor.resolve(nextIndex);
    final extension = resolved.asset.isPdf ? '.pdf' : '.img';
    final cached = await cache.get(
      resolved.asset.assetId,
      extension: extension,
    );
    if (cached != null) return;
    if (source is WifiDisplayClient) {
      await source.download(resolved.asset);
    }
  } on Object {
    // Prefetch é otimização: não deve interromper a apresentação.
  }
}
