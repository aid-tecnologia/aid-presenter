import 'package:flutter/services.dart';

/// Ponte para o foreground service Android da prova de conceito.
abstract final class LocalServerServiceApi {
  static const MethodChannel _channel = MethodChannel(
    'com.aidtecnologia.aid_presenter/lifecycle',
  );

  static Future<void> start() =>
      _channel.invokeMethod<void>('startLocalServer');

  static Future<void> stop() => _channel.invokeMethod<void>('stopLocalServer');
}
