import 'package:aid_presenter/shared/protocols/message_codec.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/protocol_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PresentationMessage message() => PresentationMessage.slideGoto(
    sessionId: 'session-123',
    deviceId: 'host-pixel',
    sessionToken: 'secret',
    sequence: 19,
    index: 3,
  );

  test('serializa e desserializa o envelope completo', () {
    final original = message();
    final json = MessageCodec.encode(original);
    final decoded = MessageCodec.decode(json);

    expect(decoded.version, 1);
    expect(decoded.type, PresentationEvent.slideGoto);
    expect(decoded.sessionId, 'session-123');
    expect(decoded.deviceId, 'host-pixel');
    expect(decoded.sessionToken, 'secret');
    expect(decoded.sequence, 19);
    expect(decoded.payload['index'], 3);
    expect(MessageCodec.isValid(json), isTrue);
  });

  test('rejeita versão não suportada e evento desconhecido', () {
    final json = message().toJson();
    json['version'] = 2;
    expect(
      () => PresentationMessage.fromJson(json),
      throwsA(
        isA<ProtocolException>().having(
          (error) => error.code,
          'code',
          ProtocolErrorCode.versionMismatch,
        ),
      ),
    );

    final other = message().toJson();
    other['type'] = 'UNKNOWN_EVENT';
    expect(
      () => PresentationMessage.fromJson(other),
      throwsA(
        isA<ProtocolException>().having(
          (error) => error.code,
          'code',
          ProtocolErrorCode.unknownEvent,
        ),
      ),
    );
  });

  test('rejeita campos obrigatórios ausentes e JSON inválido', () {
    final json = message().toJson();
    json.remove('sessionId');
    expect(
      () => PresentationMessage.fromJson(json),
      throwsA(isA<ProtocolException>()),
    );

    expect(() => MessageCodec.decode('{'), throwsA(isA<ProtocolException>()));
    expect(MessageCodec.isValid('not json'), isFalse);
  });

  test('todos os eventos da especificação são mapeados', () {
    expect(
      PresentationEvent.values.map((event) => event.wireName),
      containsAll([
        'SESSION_CREATED',
        'DEVICE_CONNECTED',
        'PRESENTATION_PAUSED',
        'PRESENTATION_RESUMED',
        'SLIDE_GOTO',
        'SYNC_STATE',
        'TRANSFER_PROGRESS',
        'HEARTBEAT',
        'AUTH_FAILED',
      ]),
    );
  });
}
