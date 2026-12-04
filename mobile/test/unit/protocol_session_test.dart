import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/session_manager.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late ProtocolSession session;

  setUp(() {
    now = DateTime(2026, 1, 1, 12);
    session = ProtocolSession(deviceId: 'host-pixel', now: () => now);
  });

  test('pareamento gera segredo de 128 bits, token e código de 6 dígitos', () {
    final credentials = session.createPairing(sessionId: 'session-1');

    expect(credentials.sessionId, 'session-1');
    expect(credentials.code, hasLength(6));
    expect(int.tryParse(credentials.code), isNotNull);
    expect(credentials.token, credentials.secret);
    expect(
      credentials.expiresAt.difference(credentials.issuedAt),
      const Duration(minutes: 5),
    );
  });

  test('código é válido uma vez, expira e limita tentativas', () {
    final credentials = session.createPairing();

    expect(session.validateCode(credentials.code), isTrue);
    expect(session.validateCode(credentials.code), isFalse);
    expect(session.validateCode('000000'), isFalse);

    final limited = ProtocolSession(deviceId: 'display', now: () => now);
    final limitedCredentials = limited.createPairing();
    for (var i = 0; i < limited.maxAttempts; i++) {
      expect(limited.validateCode('000000'), isFalse);
    }
    expect(limited.validateCode(limitedCredentials.code), isFalse);

    final other = ProtocolSession(deviceId: 'display', now: () => now);
    final expiring = other.createPairing();
    now = now.add(const Duration(minutes: 6));
    expect(other.validateCode(expiring.code), isFalse);
  });

  test(
    'aceita handshake e rejeita duplicata, fora de ordem e token inválido',
    () {
      final credentials = session.createPairing();
      final handshake = session.handshake();

      expect(session.accept(handshake), MessageAcceptance.applied);
      expect(session.accept(handshake), MessageAcceptance.duplicate);

      final old = handshake.copyWith(sequence: 0);
      expect(session.accept(old), MessageAcceptance.outOfOrder);

      final wrongToken = handshake.copyWith(
        sequence: 2,
        sessionToken: 'invalido',
      );
      expect(session.accept(wrongToken), MessageAcceptance.unauthorized);

      final wrongSession = PresentationMessage(
        version: handshake.version,
        type: handshake.type,
        sessionId: 'outra',
        deviceId: handshake.deviceId,
        sessionToken: handshake.sessionToken,
        sequence: 3,
        timestamp: handshake.timestamp,
      );
      expect(session.accept(wrongSession), MessageAcceptance.invalid);
      expect(session.validateToken(credentials.token), isTrue);
    },
  );

  test('sessão expirada rejeita mensagens, mas o código expira antes', () {
    session.createPairing();
    final message = session.sync(1);

    now = now.add(const Duration(minutes: 6));
    expect(session.accept(message), MessageAcceptance.applied);

    final shortSession = ProtocolSession(
      deviceId: 'host',
      now: () => now,
      sessionTtl: const Duration(minutes: 1),
    );
    shortSession.createPairing();
    now = now.add(const Duration(minutes: 2));
    expect(
      shortSession.accept(shortSession.sync(2)),
      MessageAcceptance.expired,
    );
  });

  test('sequências de entrada são independentes por dispositivo', () {
    final credentials = session.createPairing();

    PresentationMessage from(String deviceId, int sequence) =>
        PresentationMessage(
          version: PresentationMessage.currentVersion,
          type: PresentationEvent.heartbeat,
          sessionId: credentials.sessionId,
          deviceId: deviceId,
          sessionToken: credentials.token,
          sequence: sequence,
          timestamp: now.millisecondsSinceEpoch,
        );

    expect(session.accept(from('DISPLAY-A', 1)), MessageAcceptance.applied);
    expect(session.accept(from('DISPLAY-B', 1)), MessageAcceptance.applied);
    expect(session.accept(from('DISPLAY-A', 1)), MessageAcceptance.duplicate);
    expect(session.accept(from('DISPLAY-A', 2)), MessageAcceptance.applied);
    expect(session.accept(from('DISPLAY-B', 2)), MessageAcceptance.applied);
    expect(session.accept(from('DISPLAY-B', 1)), MessageAcceptance.duplicate);
    expect(session.accept(from('DISPLAY-A', 1)), MessageAcceptance.duplicate);
  });

  test('SYNC_STATE carrega o índice do slide', () {
    session.createPairing();
    final sync = session.sync(7);

    expect(sync.type, PresentationEvent.syncState);
    expect(sync.payload['index'], 7);
    expect(session.accept(sync), MessageAcceptance.applied);
  });
}
