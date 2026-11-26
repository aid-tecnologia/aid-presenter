import 'package:connectivity_plus/connectivity_plus.dart';

import 'network_info.dart';

/// Classificação da conectividade local usada para orientar o pareamento.
enum LocalConnectionKind { wifi, hotspot, unavailable }

/// Detecta se o dispositivo está em Wi-Fi comum ou provavelmente em hotspot.
abstract final class ConnectivityInfo {
  static Future<bool> hasWifi() async {
    final results = await Connectivity().checkConnectivity();
    return results.contains(ConnectivityResult.wifi);
  }

  static Future<LocalConnectionKind> classify() async {
    if (!await hasWifi()) return LocalConnectionKind.unavailable;
    try {
      final ip = await NetworkInfo.localIpAddress();
      if (_hotspotPrefixes.any(ip.startsWith)) {
        return LocalConnectionKind.hotspot;
      }
      return LocalConnectionKind.wifi;
    } on Object {
      return LocalConnectionKind.unavailable;
    }
  }

  /// Faixas típicas de hotspot de celulares Android.
  static const _hotspotPrefixes = ['192.168.137.', '192.168.43.', '172.16.'];
}
