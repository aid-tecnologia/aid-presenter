import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Prova de conceito da Fase 0: servidor WebSocket local e troca de mensagens.
///
/// Em dispositivo real, o mesmo handler será servido por um foreground service
/// e o cliente será o DISPLAY conectado à rede do HOST.
void main() {
  test('servidor Shelf/WebSocket local recebe e responde mensagens', () async {
    late HttpServer server;
    final connections = <WebSocketChannel>[];

    final Handler handler = webSocketHandler((webSocket, subprotocol) {
      webSocket.stream.listen((message) {
        webSocket.sink.add('echo:$message');
      });
    });

    server = await shelf_io.serve(handler, InternetAddress.loopbackIPv4, 0);
    final uri = Uri.parse('ws://127.0.0.1:${server.port}');

    final client = WebSocketChannel.connect(uri);
    await client.ready;
    connections.add(client);

    client.sink.add('SESSION_CREATED');
    expect(await client.stream.first, 'echo:SESSION_CREATED');

    await client.sink.close();
    await server.close(force: true);
  });
}
