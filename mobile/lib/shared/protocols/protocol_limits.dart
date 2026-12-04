/// Limites de tempo e tamanho usados pelo protocolo e pela comunicação local.
abstract final class ProtocolLimits {
  static const Duration heartbeatInterval = Duration(seconds: 5);
  static const Duration heartbeatTimeout = Duration(seconds: 15);
  static const Duration reconnectDelay = Duration(seconds: 2);
  static const int maxReconnectAttempts = 20;
  static const Duration handshakeTimeout = Duration(seconds: 5);
  static const Duration downloadTimeout = Duration(seconds: 30);
  static const int maxCacheBytes = 128 * 1024 * 1024;

  /// Limite de DISPLAYs simultâneos na mesma sessão (Wi-Fi/Hotspot).
  static const int maxConnectedDisplays = 8;
}
