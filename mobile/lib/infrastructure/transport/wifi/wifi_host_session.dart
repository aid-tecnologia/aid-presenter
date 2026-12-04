import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aid_presenter/infrastructure/platform/local_server_service.dart';
import 'package:aid_presenter/shared/models/ink_stroke.dart';
import 'package:aid_presenter/shared/models/presentation_descriptor.dart';
import 'package:aid_presenter/shared/protocols/message_codec.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/protocol_error.dart';
import 'package:aid_presenter/shared/protocols/protocol_limits.dart';
import 'package:aid_presenter/shared/protocols/session_manager.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart';
import 'package:crypto/crypto.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'network_info.dart';

/// Servidor local do HOST: WebSocket de comandos + HTTP de arquivos.
class WifiHostSession {
  WifiHostSession() : _protocol = ProtocolSession(deviceId: 'HOST');

  final ProtocolSession _protocol;
  HttpServer? _wsServer;
  HttpServer? _httpServer;
  final Map<String, WebSocketChannel> _sockets = {};
  String? _ip;
  int? _port;
  final Map<String, String> _assetPaths = {};
  Timer? _heartbeatTimer;
  PresentationDescriptor? _descriptor;
  int _currentIndex = 0;
  int _connectedDisplays = 0;

  final StreamController<PresentationMessage> _messages =
      StreamController<PresentationMessage>.broadcast();
  final StreamController<ConnectionState> _state =
      StreamController<ConnectionState>.broadcast();
  final StreamController<int> _displayCounts =
      StreamController<int>.broadcast();

  Stream<PresentationMessage> get messages => _messages.stream;
  Stream<ConnectionState> get connectionState => _state.stream;

  /// Quantidade de DISPLAYs conectados, para a interface do HOST.
  Stream<int> get displayCounts => _displayCounts.stream;
  int get connectedDisplayCount => _connectedDisplays;

  PairingCredentials get credentials => _protocol.credentials;
  bool get isConnected => _sockets.isNotEmpty;
  bool get isRunning => _wsServer != null;

  String get webSocketUrl => 'ws://$_ip:$_port/ws';

  String get httpBaseUrl => 'http://$_ip:${_httpServer?.port}';

  /// URL HTTP de um arquivo do HOST para download no DISPLAY.
  String fileUrl(String assetId) => '$httpBaseUrl/files/$assetId';

  /// Conteúdo do QR Code: endereço do HOST e segredo da sessão.
  String get qrPayload => jsonEncode({
    'url': webSocketUrl,
    'sessionId': _protocol.credentials.sessionId,
    'token': _protocol.credentials.token,
    'code': _protocol.credentials.code,
  });

  Future<void> start() async {
    if (_wsServer != null) return;
    _ip = await NetworkInfo.localIpAddress();
    _protocol.createPairing();

    _wsServer = await shelf_io.serve(
      webSocketHandler(_onConnected),
      InternetAddress.anyIPv4,
      0,
    );
    _httpServer = await shelf_io.serve(
      (Request request) {
        final path = request.url.path;
        if (path.startsWith('files/')) {
          return _serveFile(request, path.substring('files/'.length));
        }
        return Response.notFound('Not found');
      },
      InternetAddress.anyIPv4,
      0,
    );
    _port = _wsServer!.port;
    _state.add(ConnectionState.idle);

    try {
      await LocalServerServiceApi.start();
    } on Object {
      // Em testes sem plataforma, o MethodChannel não existe.
    }
    _heartbeatTimer = Timer.periodic(ProtocolLimits.heartbeatInterval, (_) {
      unawaited(send(_message(PresentationEvent.heartbeat, const {})));
    });
  }

  /// Reenvia metadados e o último slide apenas ao DISPLAY recém-conectado.
  Future<void> _sendWelcome(WebSocketChannel channel) async {
    final descriptor = _descriptor;
    if (descriptor == null) return;
    await _sendTo(
      channel,
      _message(PresentationEvent.sessionStarted, {'id': descriptor.id}),
    );
    await _sendTo(
      channel,
      _message(PresentationEvent.presentationChanged, descriptor.toJson()),
    );
    await _sendTo(
      channel,
      _message(PresentationEvent.syncState, {'index': _currentIndex}),
    );
  }

  void _onConnected(WebSocketChannel channel, String? subprotocol) {
    if (_sockets.length >= ProtocolLimits.maxConnectedDisplays) {
      unawaited(
        channel.sink.close(
          WebSocketStatus.policyViolation,
          'Limite de displays conectados',
        ),
      );
      return;
    }
    channel.stream.listen(
      (raw) => _onMessage(raw.toString(), channel),
      onDone: () => _onChannelClosed(channel),
      onError: (_) => _onChannelClosed(channel, failed: true),
    );
  }

  void _register(WebSocketChannel channel, String deviceId) {
    final previous = _sockets[deviceId];
    if (previous != null && !identical(previous, channel)) {
      // O mesmo DISPLAY reconectou: encerra o socket antigo.
      unawaited(
        previous.sink.close(
          WebSocketStatus.goingAway,
          'Nova conexão do mesmo dispositivo',
        ),
      );
    }
    _sockets[deviceId] = channel;
    _connectedDisplays = _sockets.length;
    _displayCounts.add(_connectedDisplays);
    _state.add(ConnectionState.connected);
  }

  void _onChannelClosed(WebSocketChannel channel, {bool failed = false}) {
    _sockets.removeWhere((_, socket) => identical(socket, channel));
    _connectedDisplays = _sockets.length;
    _displayCounts.add(_connectedDisplays);
    if (_connectedDisplays == 0) {
      _state.add(
        failed ? ConnectionState.failed : ConnectionState.disconnected,
      );
    }
  }

  Future<void> _onMessage(String raw, WebSocketChannel channel) async {
    try {
      final message = MessageCodec.decode(raw);
      final acceptance = _protocol.accept(message);
      if (acceptance != MessageAcceptance.applied) {
        await _sendTo(
          channel,
          _errorMessage(
            acceptance == MessageAcceptance.unauthorized
                ? ProtocolErrorCode.authFailed
                : ProtocolErrorCode.invalidMessage,
          ),
        );
        return;
      }
      _messages.add(message);
      if (message.type == PresentationEvent.deviceConnected) {
        _register(channel, message.deviceId);
        await _sendWelcome(channel);
      }
    } on ProtocolException catch (error) {
      await _sendTo(channel, _errorMessage(error.code));
    }
  }

  Future<Response> _serveFile(Request request, String assetId) async {
    final path = _assetPaths[assetId];
    if (path == null) return Response.notFound('Arquivo não encontrado');
    final file = File(path);
    if (!await file.exists()) {
      return Response.notFound('Arquivo não encontrado');
    }
    final bytes = await file.readAsBytes();
    return Response.ok(
      bytes,
      headers: {
        HttpHeaders.contentTypeHeader: path.endsWith('.pdf')
            ? 'application/pdf'
            : 'application/octet-stream',
        'x-checksum': sha256.convert(bytes).toString(),
      },
    );
  }

  PresentationMessage _message(
    PresentationEvent type,
    Map<String, dynamic> payload,
  ) => PresentationMessage(
    version: PresentationMessage.currentVersion,
    type: type,
    sessionId: credentials.sessionId,
    deviceId: 'HOST',
    sessionToken: credentials.token,
    sequence: _protocol.nextSequence(),
    timestamp: DateTime.now().millisecondsSinceEpoch,
    payload: payload,
  );

  PresentationMessage _errorMessage(ProtocolErrorCode code) =>
      PresentationMessage.error(sessionId: credentials.sessionId, code: code);

  Future<void> _sendTo(
    WebSocketChannel channel,
    PresentationMessage message,
  ) async {
    try {
      channel.sink.add(MessageCodec.encode(message));
    } on Object {
      // O socket pode estar fechando; a limpeza ocorre no onDone.
    }
  }

  /// Envia a mensagem para todos os DISPLAYs conectados.
  Future<void> send(PresentationMessage message) async {
    final sockets = List<WebSocketChannel>.of(_sockets.values);
    if (sockets.isEmpty) return;
    final encoded = MessageCodec.encode(message);
    for (final socket in sockets) {
      try {
        socket.sink.add(encoded);
      } on Object {
        // Um DISPLAY com problema não impede os demais de receber.
      }
    }
  }

  /// Envia metadados e registra os caminhos locais para o endpoint HTTP.
  Future<void> startPresentation(
    PresentationDescriptor descriptor,
    Map<String, String> assetPaths,
  ) async {
    _assetPaths
      ..clear()
      ..addAll(assetPaths);
    _descriptor = descriptor;
    _currentIndex = descriptor.initialIndex;
    await send(
      _message(PresentationEvent.sessionStarted, {'id': descriptor.id}),
    );
    await send(
      _message(PresentationEvent.presentationChanged, descriptor.toJson()),
    );
  }

  Future<void> next() async {
    if (_descriptor != null && _currentIndex < _descriptor!.totalSlides - 1) {
      _currentIndex++;
    }
    await send(_message(PresentationEvent.slideNext, const {}));
  }

  Future<void> previous() async {
    if (_currentIndex > 0) _currentIndex--;
    await send(_message(PresentationEvent.slidePrevious, const {}));
  }

  Future<void> goto(int index) async {
    _currentIndex = index;
    await send(_message(PresentationEvent.slideGoto, {'index': index}));
  }

  Future<void> pause() =>
      send(_message(PresentationEvent.presentationPaused, const {}));

  Future<void> resume() =>
      send(_message(PresentationEvent.presentationResumed, const {}));

  Future<void> end() =>
      send(_message(PresentationEvent.sessionEnded, const {}));

  Future<void> sync(int index) =>
      send(_message(PresentationEvent.syncState, {'index': index}));

  /// Envia um traço temporário ao DISPLAY (rabisco do apresentador).
  Future<void> sendInk(InkStroke stroke) =>
      send(_message(PresentationEvent.inkStroke, stroke.toPayload()));

  Future<void> dispose() async {
    _heartbeatTimer?.cancel();
    try {
      await LocalServerServiceApi.stop();
    } on Object {
      // Sem plataforma (testes), nada a parar.
    }
    final sockets = List<WebSocketChannel>.of(_sockets.values);
    _sockets.clear();
    for (final socket in sockets) {
      await socket.sink.close();
    }
    await _wsServer?.close(force: true);
    await _httpServer?.close(force: true);
    await _messages.close();
    await _state.close();
    await _displayCounts.close();
    _wsServer = null;
    _httpServer = null;
  }
}
