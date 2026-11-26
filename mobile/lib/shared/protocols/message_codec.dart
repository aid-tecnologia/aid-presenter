import 'dart:convert';

import 'presentation_message.dart';
import 'protocol_error.dart';

/// Serialização e desserialização do envelope do protocolo.
abstract final class MessageCodec {
  static String encode(PresentationMessage message) =>
      jsonEncode(message.toJson());

  static PresentationMessage decode(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      throw const ProtocolException(
        ProtocolErrorCode.invalidMessage,
        'JSON inválido',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const ProtocolException(
        ProtocolErrorCode.invalidMessage,
        'Envelope não é um objeto JSON',
      );
    }
    return PresentationMessage.fromJson(decoded);
  }

  static bool isValid(String source) {
    try {
      decode(source);
      return true;
    } on ProtocolException {
      return false;
    }
  }
}
