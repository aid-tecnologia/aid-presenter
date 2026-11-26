/// Códigos de erro estáveis do protocolo, mapeados aos estados das specs.
enum ProtocolErrorCode {
  invalidMessage('INVALID_MESSAGE'),
  versionMismatch('VERSION_MISMATCH'),
  unknownEvent('UNKNOWN_EVENT'),
  pairingFailed('PAIRING_FAILED'),
  authRejected('AUTH_REJECTED'),
  authFailed('AUTH_FAILED'),
  sessionExpired('SESSION_EXPIRED'),
  connectionLost('CONNECTION_LOST'),
  transferFailed('TRANSFER_FAILED'),
  corruptFile('CORRUPT_FILE'),
  playbackError('PLAYBACK_ERROR');

  const ProtocolErrorCode(this.wireName);

  final String wireName;

  static ProtocolErrorCode? fromWire(String value) {
    for (final code in values) {
      if (code.wireName == value) return code;
    }
    return null;
  }
}

/// Exceção lançada pelo codec e pelo gerenciador de sessão.
class ProtocolException implements Exception {
  const ProtocolException(this.code, [this.detail = '']);

  final ProtocolErrorCode code;
  final String detail;

  @override
  String toString() => 'ProtocolException(${code.wireName}): $detail';
}
