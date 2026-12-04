import 'dart:async';
import 'dart:io';

import 'package:aid_presenter/infrastructure/storage/display_cache.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/shared/protocols/display_transport_source.dart';
import 'package:aid_presenter/shared/protocols/message_codec.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/protocol_limits.dart';
import 'package:aid_presenter/shared/protocols/session_manager.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'pairing_info.dart';

/// Cliente DISPLAY: handshake, comandos, download e reconexão automática.
class WifiDisplayClient implements DisplayTransportSource {
  WifiDisplayClient({
    http.Client? httpClient,
    DisplayCache? cache,
    String? deviceId,
  }) : _protocol = ProtocolSession(
         deviceId: deviceId ?? 'DISPLAY-${Uuid().v4().substring(0, 8)}',
       ),
       _httpClient = httpClient ?? http.Client(),
       _cache = cache ?? DisplayCache();

  final ProtocolSession _protocol;
  final http.Client _httpClient;
  final DisplayCache _cache;
  WebSocketChannel? _channel;
  PairingInfo? _pairingInfo;
  int _attempt = 0;
  bool _shouldReconnect = true;
  DateTime? _lastMessageAt;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;

  final StreamController<PresentationMessage> _messages =
      StreamController<PresentationMessage>.broadcast();
  final StreamController<ConnectionState> _state =
      StreamController<ConnectionState>.broadcast();

  @override
  Stream<PresentationMessage> get messages => _messages.stream;

  @override
  Stream<ConnectionState> get connectionState => _state.stream;
  bool get isConnected => _channel != null;

  Future<void> connect(PairingInfo info) async {
    _pairingInfo = info;
    _shouldReconnect = true;
    _attempt = 0;
    await _connectOnce();
  }

  Future<void> _connectOnce() async {
    final info = _pairingInfo;
    if (info == null) return;

    _protocol.adopt(
      PairingCredentials(
        sessionId: info.sessionId,
        secret: info.token,
        token: info.token,
        code: info.code,
        issuedAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      ),
    );

    _state.add(ConnectionState.connecting);
    try {
      _channel = WebSocketChannel.connect(Uri.parse(info.url));
      await _channel!.ready.timeout(ProtocolLimits.handshakeTimeout);
      _lastMessageAt = DateTime.now();
      _channel!.stream.listen(
        (raw) {
          _lastMessageAt = DateTime.now();
          try {
            _messages.add(MessageCodec.decode(raw.toString()));
          } on Exception {
            // Mensagens inválidas são ignoradas; o HOST reenvia via SYNC_STATE.
          }
        },
        onDone: () => _onConnectionLost(),
        onError: (_) => _onConnectionLost(),
      );
      _channel!.sink.add(MessageCodec.encode(_protocol.handshake()));
      _attempt = 0;
      _state.add(ConnectionState.connected);
      _startHeartbeat();
    } on Object {
      _onConnectionLost();
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(ProtocolLimits.heartbeatInterval, (_) {
      final channel = _channel;
      if (channel == null) return;
      final last = _lastMessageAt;
      if (last != null &&
          DateTime.now().difference(last) > ProtocolLimits.heartbeatTimeout) {
        _onConnectionLost();
        return;
      }
      channel.sink.add(
        MessageCodec.encode(
          PresentationMessage(
            version: PresentationMessage.currentVersion,
            type: PresentationEvent.heartbeat,
            sessionId: _protocol.credentials.sessionId,
            deviceId: _protocol.deviceId,
            sessionToken: _protocol.credentials.token,
            sequence: _protocol.nextSequence(),
            timestamp: DateTime.now().millisecondsSinceEpoch,
          ),
        ),
      );
    });
  }

  void _onConnectionLost() {
    _heartbeatTimer?.cancel();
    _channel = null;
    _state.add(ConnectionState.disconnected);
    if (!_shouldReconnect) return;
    if (_attempt >= ProtocolLimits.maxReconnectAttempts) {
      _state.add(ConnectionState.failed);
      return;
    }
    _attempt++;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(ProtocolLimits.reconnectDelay, () {
      unawaited(_connectOnce());
    });
  }

  @override
  Future<void> disconnect() async {
    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    _heartbeatTimer?.cancel();
    await _channel?.sink.close();
    _channel = null;
    _state.add(ConnectionState.disconnected);
  }

  /// Baixa um arquivo do HOST, valida SHA-256 e grava no cache LRU.
  Future<File> download(SlideAssetDescriptor asset) async {
    final extension = asset.isPdf ? '.pdf' : '.img';
    final cached = await _cache.get(asset.assetId, extension: extension);
    if (cached != null) {
      final cachedHash = sha256.convert(await cached.readAsBytes()).toString();
      if (cachedHash == asset.checksum) return cached;
    }

    // Tenta retransferir uma vez se o checksum divergir.
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await _httpClient
            .get(Uri.parse(asset.url))
            .timeout(ProtocolLimits.downloadTimeout);
        if (response.statusCode != 200) {
          throw StateError('HTTP ${response.statusCode}');
        }
        final checksum = sha256.convert(response.bodyBytes).toString();
        if (checksum != asset.checksum) {
          throw StateError('Checksum divergente');
        }
        return await _cache.put(
          asset.assetId,
          response.bodyBytes,
          extension: extension,
        );
      } on Object {
        if (attempt == 1) {
          throw StateError('Falha ao baixar ${asset.name} após 2 tentativas');
        }
      }
    }
    throw StateError('Falha ao baixar ${asset.name}');
  }

  Future<void> dispose() async {
    await disconnect();
    await _messages.close();
    await _state.close();
  }
}
