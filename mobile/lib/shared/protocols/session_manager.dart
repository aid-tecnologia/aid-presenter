import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'presentation_message.dart';
import 'protocol_error.dart';

/// Resultado da validação de uma mensagem recebida.
enum MessageAcceptance {
  applied,
  duplicate,
  outOfOrder,
  unauthorized,
  expired,
  invalid,
}

/// Credenciais geradas no pareamento e válidas por um curto período.
class PairingCredentials {
  const PairingCredentials({
    required this.sessionId,
    required this.secret,
    required this.token,
    required this.code,
    required this.issuedAt,
    required this.expiresAt,
    DateTime? tokenExpiresAt,
  }) : tokenExpiresAt = tokenExpiresAt ?? expiresAt;

  final String sessionId;
  final String secret;
  final String token;
  final String code;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final DateTime tokenExpiresAt;

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  bool isTokenExpired(DateTime now) => !now.isBefore(tokenExpiresAt);
}

/// Gerencia pareamento, autenticação, sequência e expiração da sessão.
class ProtocolSession {
  ProtocolSession({
    required this.deviceId,
    this.codeTtl = const Duration(minutes: 5),
    this.sessionTtl = const Duration(hours: 8),
    this.maxAttempts = 5,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final String deviceId;
  final Duration codeTtl;
  final Duration sessionTtl;
  final int maxAttempts;
  final DateTime Function() _now;

  int _lastSent = 0;
  final Map<String, int> _lastApplied = {};
  final Map<String, Set<int>> _seenSequences = {};
  final Set<String> _usedCodes = {};
  final Map<String, int> _attempts = {};
  PairingCredentials? _credentials;
  DateTime? _lastHeartbeatAt;

  /// Último instante de heartbeat por dispositivo (quando informado).
  DateTime? lastHeartbeatAtFor(String deviceId) => _heartbeats[deviceId];

  final Map<String, DateTime> _heartbeats = {};

  PairingCredentials get credentials {
    final current = _credentials;
    if (current == null) {
      throw const ProtocolException(
        ProtocolErrorCode.pairingFailed,
        'Sessão ainda não foi criada',
      );
    }
    return current;
  }

  DateTime? get lastHeartbeatAt => _lastHeartbeatAt;

  /// Gera segredo de 128 bits, token e código humano de 6 dígitos.
  PairingCredentials createPairing({String? sessionId}) {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    final secret = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    final id = sessionId ?? 'session-${DateTime.now().millisecondsSinceEpoch}';

    final digest = sha256.convert(utf8.encode('$id:$secret')).bytes;
    final value =
        digest[0] << 24 | digest[1] << 16 | digest[2] << 8 | digest[3];
    final code = (value & 0x7fffffff)
        .remainder(1000000)
        .toString()
        .padLeft(6, '0');
    final issued = _now();

    _credentials = PairingCredentials(
      sessionId: id,
      secret: secret,
      token: secret,
      code: code,
      issuedAt: issued,
      expiresAt: issued.add(codeTtl),
      tokenExpiresAt: issued.add(sessionTtl),
    );
    _lastApplied.clear();
    _lastSent = 0;
    _seenSequences.clear();
    _heartbeats.clear();
    _usedCodes.clear();
    _attempts.clear();
    return _credentials!;
  }

  /// Adota credenciais recebidas do HOST (usado pelo DISPLAY).
  void adopt(PairingCredentials credentials) {
    // Mantém os contadores de sequência entre reconexões para não gerar replay.
    _credentials = credentials;
  }

  /// Valida o código digitado, respeitando TTL, tentativas e uso único.
  bool validateCode(String code) {
    final creds = credentials;
    final attempts = _attempts.putIfAbsent(creds.sessionId, () => 0);
    if (attempts >= maxAttempts) return false;
    _attempts[creds.sessionId] = attempts + 1;

    if (creds.isExpired(_now())) return false;
    if (_usedCodes.contains('${creds.sessionId}:$code')) return false;
    if (code != creds.code) return false;

    _usedCodes.add('${creds.sessionId}:$code');
    return true;
  }

  bool validateToken(String token) =>
      token.isNotEmpty && token == credentials.token;

  /// Valida e aplica uma mensagem recebida.
  MessageAcceptance accept(PresentationMessage message) {
    final creds = credentials;

    if (creds.isTokenExpired(_now())) return MessageAcceptance.expired;
    if (message.sessionId != creds.sessionId) return MessageAcceptance.invalid;
    if (!validateToken(message.sessionToken)) {
      return MessageAcceptance.unauthorized;
    }
    if (_seenSequences[message.deviceId]?.contains(message.sequence) ?? false) {
      return MessageAcceptance.duplicate;
    }
    final lastApplied = _lastApplied[message.deviceId] ?? 0;
    if (message.sequence <= lastApplied) {
      return MessageAcceptance.outOfOrder;
    }

    _seenSequences
        .putIfAbsent(message.deviceId, () => <int>{})
        .add(message.sequence);
    _lastApplied[message.deviceId] = message.sequence;
    if (message.type == PresentationEvent.heartbeat) {
      _lastHeartbeatAt = _now();
      _heartbeats[message.deviceId] = _lastHeartbeatAt!;
    }
    return MessageAcceptance.applied;
  }

  /// Cria o evento de handshake com identificação do dispositivo.
  PresentationMessage handshake() => PresentationMessage(
    version: PresentationMessage.currentVersion,
    type: PresentationEvent.deviceConnected,
    sessionId: credentials.sessionId,
    deviceId: deviceId,
    sessionToken: credentials.token,
    sequence: nextSequence(),
    timestamp: _now().millisecondsSinceEpoch,
    payload: {'role': 'DISPLAY'},
  );

  /// Cria uma mensagem de sincronização com o índice atual do slide.
  PresentationMessage sync(int index) => PresentationMessage.syncState(
    sessionId: credentials.sessionId,
    deviceId: deviceId,
    sessionToken: credentials.token,
    sequence: nextSequence(),
    index: index,
  );

  int nextSequence() => ++_lastSent;
}
