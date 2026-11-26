import 'package:aid_presenter/shared/protocols/message_codec.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/session_manager.dart';
import 'package:flutter_test/flutter_test.dart';

/// Simulação ponta a ponta sem qualquer transporte (Wi-Fi, Bluetooth ou Relay).
void main() {
  test('HOST e DISPLAY trocam mensagens com duplicatas e fora de ordem', () {
    final host = ProtocolSession(deviceId: 'host-pixel');
    final display = ProtocolSession(deviceId: 'tablet-s9');

    final credentials = host.createPairing(sessionId: 'session-1');
    expect(host.validateCode(credentials.code), isTrue);
    display.adopt(credentials);

    final handshake = display.handshake();
    expect(host.accept(handshake), MessageAcceptance.applied);
    expect(
      host.accept(MessageCodec.decode(MessageCodec.encode(handshake))),
      MessageAcceptance.duplicate,
    );

    final sync = host.sync(2);
    expect(display.accept(sync), MessageAcceptance.applied);
    expect(sync.payload['index'], 2);
    expect(display.accept(sync), MessageAcceptance.duplicate);

    final outOfOrder = sync.copyWith(sequence: 0);
    expect(display.accept(outOfOrder), MessageAcceptance.outOfOrder);

    final goto = PresentationMessage.slideGoto(
      sessionId: credentials.sessionId,
      deviceId: host.deviceId,
      sessionToken: credentials.token,
      sequence: 9,
      index: 3,
    );
    expect(display.accept(goto), MessageAcceptance.applied);

    final unauthorized = goto.copyWith(
      sequence: 10,
      sessionToken: 'token-invalido',
    );
    expect(display.accept(unauthorized), MessageAcceptance.unauthorized);
  });
}
