import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Servidor WebSocket local usado na POC da Fase 0.
///
/// O handler apenas devolve mensagens com prefixo `echo:`; a autenticação e
/// os eventos do protocolo virão na Fase 3.
class LocalServer {
  HttpServer? _server;
  String? _lanAddress;

  bool get isRunning => _server != null;
  int? get port => _server?.port;

  String get webSocketUrl {
    final address = _lanAddress ?? '127.0.0.1';
    final port = this.port;
    if (port == null) {
      throw StateError('Servidor não iniciado');
    }
    return 'ws://$address:$port';
  }

  Future<void> start() async {
    if (_server != null) return;

    final Handler handler = webSocketHandler((channel, subprotocol) {
      channel.stream.listen((message) {
        channel.sink.add('echo:$message');
      });
    });

    _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, 0);
    _lanAddress = await _findLanAddress();
  }

  Future<String> testLoopback() =>
      connectAndEcho('ws://127.0.0.1:${_server!.port}', message: 'PING_LOCAL');

  Future<String> connectAndEcho(
    String url, {
    String message = 'PING_REMOTE',
  }) async {
    final channel = WebSocketChannel.connect(Uri.parse(url));
    try {
      await channel.ready.timeout(const Duration(seconds: 5));
      channel.sink.add(message);
      final response = await channel.stream.first.timeout(
        const Duration(seconds: 5),
      );
      return response.toString();
    } finally {
      await channel.sink.close();
    }
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    _lanAddress = null;
  }

  Future<String?> _findLanAddress() async {
    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      type: InternetAddressType.IPv4,
    );
    for (final interface in interfaces) {
      for (final address in interface.addresses) {
        if (!address.isLoopback) return address.address;
      }
    }
    return null;
  }
}
