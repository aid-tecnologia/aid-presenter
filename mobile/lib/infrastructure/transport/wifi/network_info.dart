import 'dart:io';

/// Descoberta do endereço IPv4 local do HOST na rede Wi-Fi.
abstract final class NetworkInfo {
  static Future<String> localIpAddress() async {
    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      type: InternetAddressType.IPv4,
    );
    // Prefere a interface Wi-Fi (wlan0) para não devolver o IP da rede móvel.
    final sorted = [...interfaces]
      ..sort(
        (a, b) =>
            (a.name == 'wlan0' ? 0 : 1).compareTo(b.name == 'wlan0' ? 0 : 1),
      );
    for (final interface in sorted) {
      for (final address in interface.addresses) {
        if (!address.isLoopback) return address.address;
      }
    }
    throw StateError('Nenhum endereço IPv4 local disponível');
  }
}
