import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;

/// Destino sugerido quando o Relay falha.
enum FallbackTarget { deviceList }

/// Decide quando oferecer ao usuário a volta aos transportes locais.
abstract final class FallbackPolicy {
  static FallbackTarget? targetFor(
    proto.ConnectionState state, {
    String? error,
  }) {
    final hasError = error != null && error.trim().isNotEmpty;
    if (state == proto.ConnectionState.failed || hasError) {
      return FallbackTarget.deviceList;
    }
    return null;
  }
}
