import 'dart:async';
import 'dart:convert';

import 'package:aid_presenter/infrastructure/transport/relay/relay_endpoints.dart';
import 'package:aid_presenter/shared/protocols/display_transport_source.dart';
import 'package:aid_presenter/shared/protocols/message_codec.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/protocol_limits.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';

/// Falha de comunicação com o Relay.
class RelayException implements Exception {
  const RelayException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Dados de uma sala criada ou autorizada no Relay.
class RelayRoom {
  const RelayRoom({
    required this.code,
    required this.sessionId,
    required this.sessionToken,
    required this.hostToken,
    this.displayToken,
  });

  final String code;
  final String sessionId;
  final String sessionToken;
  final String hostToken;
  final String? displayToken;

  factory RelayRoom.created(Map<String, dynamic> json) => RelayRoom(
    code: json['code'] as String,
    sessionId: json['sessionId'] as String,
    sessionToken: json['sessionToken'] as String,
    hostToken: json['hostToken'] as String,
  );

  factory RelayRoom.authorized(String code, Map<String, dynamic> json) =>
      RelayRoom(
        code: code,
        sessionId: json['sessionId'] as String,
        sessionToken: json['sessionToken'] as String,
        hostToken: '',
        displayToken: json['displayToken'] as String,
      );
}

/// Transporte pela internet usando o Relay centralizado.
class RelayTransport
    implements proto.PresentationTransport, DisplayTransportSource {
  RelayTransport({http.Client? httpClient, String? baseUrl})
    : _http = httpClient ?? http.Client(),
      _baseUrl = baseUrl ?? defaultBaseUrl;

  /// Endereço do Relay usado enquanto o servidor é executado localmente.
  static const defaultBaseUrl = 'http://192.168.18.75:8080';

  final http.Client _http;
  String _baseUrl;
  WebSocketChannel? _channel;
  RelayRoom? _room;
  proto.ConnectionRequest? _request;
  proto.DeviceRole? _role;
  int _sequence = 0;
  int _attempt = 0;
  bool _shouldReconnect = true;
  bool autoReconnect = true;
  Timer? _reconnectTimer;
  String? _lastError;
  proto.ConnectionState _lastState = proto.ConnectionState.idle;

  final StreamController<PresentationMessage> _messages =
      StreamController<PresentationMessage>.broadcast();
  final StreamController<proto.ConnectionState> _states =
      StreamController<proto.ConnectionState>.broadcast();

  @override
  Stream<PresentationMessage> get messages => _messages.stream;

  @override
  Stream<proto.ConnectionState> get connectionState => _states.stream;

  /// Último estado conhecido, usado como estado inicial ao reabrir uma tela.
  proto.ConnectionState get lastConnectionState => _lastState;

  /// Último erro de conexão, para orientar o fallback para transportes locais.
  String? get lastError => _lastError;

  String get baseUrl => _baseUrl;

  void setBaseUrl(String value) {
    final normalized = value.trim().replaceAll(RegExp(r'/+$'), '');
    if (normalized.isNotEmpty) _baseUrl = normalized;
  }

  @override
  proto.TransportCapabilities get capabilities =>
      const proto.TransportCapabilities(
        supportsFileTransfer: true,
        maxMessageBytes: 4 * 1024,
      );

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<http.Response> _post(String path) async {
    try {
      return await _http.post(_uri(path)).timeout(const Duration(seconds: 10));
    } on Object {
      throw const RelayException('Servidor do Relay não respondeu');
    }
  }

  Map<String, dynamic> _decode(String body) {
    try {
      return Map<String, dynamic>.from(jsonDecode(body) as Map);
    } on Object {
      throw const RelayException('Resposta inválida do Relay');
    }
  }

  /// Cria uma sala no Relay e devolve o código e o token do HOST.
  Future<RelayRoom> createRoom() async {
    final response = await _post('/rooms');
    if (response.statusCode != 200) {
      throw RelayException('Falha ao criar sala (HTTP ${response.statusCode})');
    }
    return RelayRoom.created(_decode(response.body));
  }

  /// Autoriza o DISPLAY em uma sala e devolve o token de curta duração.
  Future<RelayRoom> authorize(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      throw const RelayException('Informe o código da sala');
    }
    final response = await _post('/rooms/$normalized/authorize');
    if (response.statusCode == 404) {
      throw const RelayException('Sala não encontrada');
    }
    if (response.statusCode == 410) {
      throw const RelayException('Código expirado');
    }
    if (response.statusCode == 409) {
      throw const RelayException('Esta sala já foi autorizada');
    }
    if (response.statusCode != 200) {
      throw RelayException(
        'Falha ao entrar na sala (HTTP ${response.statusCode})',
      );
    }
    return RelayRoom.authorized(normalized, _decode(response.body));
  }

  @override
  Future<void> connect(proto.ConnectionRequest request) async {
    if (_room == null) {
      throw const RelayException('Crie ou entre em uma sala antes de conectar');
    }
    if (request.endpoint == null || request.endpoint!.isEmpty) {
      throw const RelayException('Token de conexão obrigatório');
    }
    _request = request;
    _shouldReconnect = true;
    _attempt = 0;
    _lastError = null;
    await _connectOnce();
  }

  Future<void> _connectOnce({bool silent = false}) async {
    final request = _request;
    if (request == null) return;
    _role = request.role;
    _emit(proto.ConnectionState.connecting);
    final uri = RelayEndpoints.webSocketUri(
      _baseUrl,
      role: request.role == proto.DeviceRole.host ? 'host' : 'display',
      token: request.endpoint!,
    );

    try {
      _channel = WebSocketChannel.connect(uri);
      await _channel!.ready.timeout(
        silent ? const Duration(seconds: 2) : ProtocolLimits.handshakeTimeout,
      );
      _channel!.stream.listen(
        (raw) {
          try {
            _messages.add(MessageCodec.decode(raw.toString()));
          } on Object {
            // Envelopes inválidos são ignorados; SYNC_STATE corrige depois.
          }
        },
        onDone: () => _onConnectionLost(),
        onError: (_) => _onConnectionLost(),
      );
      _attempt = 0;
      _lastError = null;
      _emit(proto.ConnectionState.connected);
    } on Object {
      _onConnectionLost();
      if (!silent) {
        throw const RelayException('Não foi possível conectar ao Relay');
      }
    }
  }

  /// Prepara a sala do HOST antes de chamar [connect].
  void adoptHostRoom(RelayRoom room) => _room = room;

  /// Prepara a sala do DISPLAY antes de chamar [connect].
  void adoptDisplayRoom(RelayRoom room) => _room = room;

  void _emit(proto.ConnectionState state) {
    _lastState = state;
    _states.add(state);
  }

  void _onConnectionLost() {
    _channel = null;
    _emit(proto.ConnectionState.disconnected);
    if (!_shouldReconnect) return;
    if (!autoReconnect) {
      _lastError = 'Reconexão automática desativada';
      _emit(proto.ConnectionState.failed);
      return;
    }
    if (_attempt >= ProtocolLimits.maxReconnectAttempts) {
      _lastError = 'Não foi possível reconectar ao Relay';
      _emit(proto.ConnectionState.failed);
      return;
    }
    _attempt++;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(ProtocolLimits.reconnectDelay, () {
      unawaited(_connectOnce(silent: true));
    });
  }

  @override
  Future<void> disconnect() async {
    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    final channel = _channel;
    _channel = null;
    if (channel != null) {
      await channel.sink.close();
    }
    _emit(proto.ConnectionState.disconnected);
  }

  @override
  Future<void> send(PresentationMessage message) async {
    final channel = _channel;
    if (channel == null) {
      throw const RelayException('Sem conexão com o Relay');
    }
    channel.sink.add(MessageCodec.encode(message));
  }

  Future<void> sendEvent(
    PresentationEvent type, {
    Map<String, dynamic>? payload,
    int? index,
  }) {
    final room = _room;
    if (room == null) return Future.value();
    final data = <String, dynamic>{};
    if (payload != null) data.addAll(payload);
    if (index != null) data['index'] = index;
    return send(
      PresentationMessage(
        version: PresentationMessage.currentVersion,
        type: type,
        sessionId: room.sessionId,
        deviceId: _role == proto.DeviceRole.host ? 'HOST' : 'DISPLAY',
        sessionToken: room.sessionToken,
        sequence: ++_sequence,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        payload: data,
      ),
    );
  }

  @override
  Future<void> dispose() async {
    await disconnect();
    await _messages.close();
    await _states.close();
  }
}
