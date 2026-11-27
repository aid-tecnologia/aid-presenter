/// Construção de URLs do Relay a partir da URL base configurada.
abstract final class RelayEndpoints {
  /// Converte `http` → `ws` e `https` → `wss`, preservando o host.
  static Uri webSocketUri(
    String baseUrl, {
    required String role,
    required String token,
  }) {
    final base = Uri.parse(baseUrl.trim().replaceAll(RegExp(r'/+$'), ''));
    return base.replace(
      scheme: base.scheme == 'https' ? 'wss' : 'ws',
      path: '/ws',
      queryParameters: {'role': role, 'token': token},
    );
  }
}
