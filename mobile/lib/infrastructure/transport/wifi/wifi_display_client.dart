import 'dart:async';
import 'dart:io';

import 'package:aid_presenter/shared/models/presentation_descriptor.dart';

import 'pairing_info.dart';

import 'package:aid_presenter/shared/protocols/message_codec.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/session_manager.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Cliente DISPLAY: handshake, recebimento de comandos e download de arquivos.
class WifiDisplayClient {
  WifiDisplayClient({http.Client? httpClient, this.cacheDirectory})
    : _protocol = ProtocolSession(deviceId: 'DISPLAY'),
      _httpClient = httpClient ?? http.Client();

  final ProtocolSession _protocol;
  final http.Client _httpClient;
  final Directory? cacheDirectory;
  WebSocketChannel? _channel;
  final StreamController<PresentationMessage> _messages =
      StreamController<PresentationMessage>.broadcast();
  final StreamController<ConnectionState> _state =
      StreamController<ConnectionState>.broadcast();

  Stream<PresentationMessage> get messages => _messages.stream;
  Stream<ConnectionState> get connectionState => _state.stream;
  bool get isConnected => _channel != null;

  Future<void> connect(PairingInfo info) async {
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
    _channel = WebSocketChannel.connect(Uri.parse(info.url));
    await _channel!.ready.timeout(const Duration(seconds: 5));
    _channel!.stream.listen(
      (raw) {
        try {
          _messages.add(MessageCodec.decode(raw.toString()));
        } on Exception {
          // Mensagens inválidas são ignoradas; o HOST reenvia via SYNC_STATE.
        }
      },
      onDone: () {
        _channel = null;
        _state.add(ConnectionState.disconnected);
      },
      onError: (_) => _state.add(ConnectionState.failed),
    );
    _channel!.sink.add(MessageCodec.encode(_protocol.handshake()));
    _state.add(ConnectionState.connected);
  }

  Future<void> disconnect() async {
    await _channel?.sink.close();
    _channel = null;
    _state.add(ConnectionState.disconnected);
  }

  /// Baixa um arquivo do HOST, valida SHA-256 e grava no cache local.
  Future<File> download(SlideAssetDescriptor asset) async {
    final response = await _httpClient
        .get(Uri.parse(asset.url))
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw StateError('Falha ao baixar ${asset.name}: ${response.statusCode}');
    }
    final checksum = sha256.convert(response.bodyBytes).toString();
    if (checksum != asset.checksum) {
      throw StateError('Checksum inválido para ${asset.name}');
    }

    final cache =
        cacheDirectory ??
        Directory(
          p.join(
            (await getApplicationDocumentsDirectory()).path,
            'display_cache',
          ),
        );
    if (!await cache.exists()) await cache.create(recursive: true);
    final extension = asset.isPdf ? '.pdf' : '.img';
    final file = File(p.join(cache.path, '${asset.assetId}$extension'));
    await file.writeAsBytes(response.bodyBytes);
    return file;
  }

  Future<void> dispose() async {
    await disconnect();
    await _messages.close();
    await _state.close();
  }
}
