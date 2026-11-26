import 'dart:io';

/// Descoberta do endereço IPv4 local do HOST na rede Wi-Fi.
abstract final class NetworkInfo {
  static Future<String> localIpAddress() async {
    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      type: InternetAddressType.IPv4,
    );
    for (final interface in interfaces) {
      for (final address in interface.addresses) {
        if (!address.isLoopback) return address.address;
      }
    }
    throw StateError('Nenhum endereço IPv4 local disponível');
  }
}
