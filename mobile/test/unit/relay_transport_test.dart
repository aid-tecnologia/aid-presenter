import 'dart:convert';

import 'package:aid_presenter/infrastructure/transport/relay/fallback_policy.dart';
import 'package:aid_presenter/infrastructure/transport/relay/relay_endpoints.dart';
import 'package:aid_presenter/infrastructure/transport/relay/relay_transport.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:http/http.dart' as http;
import 'package:flutter_test/flutter_test.dart';

class _FakeClient extends http.BaseClient {
  _FakeClient(this._status, this._body);

  final int _status;
  final String _body;
  final List<Uri> urls = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    urls.add(request.url);
    return http.StreamedResponse(
      Stream.value(utf8.encode(_body)),
      _status,
    );
  }
}

void main() {
  test('RelayTransport declara suporte a transferência em blocos', () async {
    final transport = RelayTransport(httpClient: _FakeClient(200, '{}'));
    addTearDown(transport.dispose);

    expect(transport.capabilities.supportsFileTransfer, isTrue);
    expect(transport.baseUrl, RelayTransport.defaultBaseUrl);
  });

  test('normaliza a URL base removendo barras finais', () async {
    final transport = RelayTransport(httpClient: _FakeClient(200, '{}'));
    addTearDown(transport.dispose);

    transport.setBaseUrl('  http://192.168.1.10:8080///  ');

    expect(transport.baseUrl, 'http://192.168.1.10:8080');
  });

  test('cria sala e devolve código e token do HOST', () async {
    final client = _FakeClient(
      200,
      jsonEncode({
        'code': 'ABC123',
        'sessionId': 's-1',
        'sessionToken': 't-1',
        'hostToken': 'h-1',
        'expiresAt': '2026-11-27T12:00:00Z',
      }),
    );
    final transport = RelayTransport(httpClient: client);
    addTearDown(transport.dispose);

    final room = await transport.createRoom();

    expect(room.code, 'ABC123');
    expect(room.sessionId, 's-1');
    expect(room.sessionToken, 't-1');
    expect(room.hostToken, 'h-1');
    expect(client.urls.single.path, '/rooms');
  });

  test('autoriza sala e devolve token do DISPLAY', () async {
    final client = _FakeClient(
      200,
      jsonEncode({
        'sessionId': 's-1',
        'sessionToken': 't-1',
        'displayToken': 'd-1',
        'expiresAt': '2026-11-27T12:00:00Z',
      }),
    );
    final transport = RelayTransport(httpClient: client);
    addTearDown(transport.dispose);

    final room = await transport.authorize('abc123');

    expect(room.code, 'ABC123');
    expect(room.displayToken, 'd-1');
    expect(client.urls.single.path, '/rooms/ABC123/authorize');
  });

  test('endpoint WebSocket converte http para ws', () {
    final uri = RelayEndpoints.webSocketUri(
      'http://192.168.18.75:8080/',
      role: 'host',
      token: 'abc',
    );

    expect(uri.scheme, 'ws');
    expect(uri.host, '192.168.18.75');
    expect(uri.port, 8080);
    expect(uri.path, '/ws');
    expect(uri.queryParameters, {'role': 'host', 'token': 'abc'});
  });

  test('endpoint WebSocket converte https para wss', () {
    final uri = RelayEndpoints.webSocketUri(
      'https://relay.example.com',
      role: 'display',
      token: 'xyz',
    );

    expect(uri.scheme, 'wss');
    expect(uri.host, 'relay.example.com');
    expect(uri.path, '/ws');
  });

  test('política de fallback aponta para dispositivos quando Relay falha', () {
    expect(
      FallbackPolicy.targetFor(proto.ConnectionState.failed),
      FallbackTarget.deviceList,
    );
    expect(
      FallbackPolicy.targetFor(proto.ConnectionState.idle, error: 'HTTP 500'),
      FallbackTarget.deviceList,
    );
    expect(
      FallbackPolicy.targetFor(proto.ConnectionState.connected),
      isNull,
    );
  });

  test('traduz erro de sala inexistente', () async {
    final transport = RelayTransport(httpClient: _FakeClient(404, '{}'));
    addTearDown(transport.dispose);

    expect(
      () => transport.authorize('ZZZZZZ'),
      throwsA(
        isA<RelayException>().having(
          (error) => error.message,
          'message',
          'Sala não encontrada',
        ),
      ),
    );
  });
}
