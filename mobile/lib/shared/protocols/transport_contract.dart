import 'presentation_message.dart';

/// Papel do dispositivo em uma sessão.
enum DeviceRole { host, display }

/// Estado do transporte, independente do meio usado.
enum ConnectionState { idle, connecting, connected, disconnected, failed }

/// Dados necessários para conectar um transporte.
class ConnectionRequest {
  const ConnectionRequest({
    required this.role,
    required this.sessionId,
    required this.sessionToken,
    this.endpoint,
  });

  final DeviceRole role;
  final String sessionId;
  final String sessionToken;
  final String? endpoint;
}

/// Capacidades declaradas por cada transporte.
class TransportCapabilities {
  const TransportCapabilities({
    required this.supportsFileTransfer,
    required this.maxMessageBytes,
  });

  final bool supportsFileTransfer;
  final int maxMessageBytes;
}

/// Contrato comum a Wi-Fi, Hotspot, Bluetooth e Relay.
abstract interface class PresentationTransport {
  Future<void> connect(ConnectionRequest request);

  Future<void> disconnect();

  Future<void> send(PresentationMessage message);

  Stream<PresentationMessage> get messages;

  Stream<ConnectionState> get connectionState;

  TransportCapabilities get capabilities;

  Future<void> dispose();
}

/// Eventos de transferência de arquivos, em canal separado dos comandos.
enum TransferStatus { started, progress, complete, error, cancelled }

class TransferEvent {
  const TransferEvent({
    required this.transferId,
    required this.status,
    this.progress = 0,
    this.message,
  });

  final String transferId;
  final TransferStatus status;
  final double progress;
  final String? message;
}

abstract interface class FileTransfer {
  Stream<TransferEvent> get events;

  Future<void> send(String assetPath);

  Future<String> receive(String transferId, String destinationPath);

  Future<void> cancel(String transferId);
}
