import 'dart:async';

import 'package:aid_presenter/shared/protocols/display_transport_source.dart';
import 'package:aid_presenter/shared/protocols/message_codec.dart';
import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:flutter/services.dart' show EventChannel, MethodChannel;

/// Dispositivo Bluetooth pareado no sistema Android.
class BluetoothDeviceInfo {
  const BluetoothDeviceInfo({required this.name, required this.address});

  final String name;
  final String address;

  factory BluetoothDeviceInfo.fromJson(Map<String, dynamic> json) =>
      BluetoothDeviceInfo(
        name: json['name'] as String,
        address: json['address'] as String,
      );
}

/// Transporte Bluetooth Classic (RFCOMM/SPP) para comandos e metadados.
class BluetoothTransport
    implements proto.PresentationTransport, DisplayTransportSource {
  BluetoothTransport();

  static const _method = MethodChannel(
    'com.aidtecnologia.aid_presenter/bluetooth',
  );
  static const _messageEvents = EventChannel(
    'com.aidtecnologia.aid_presenter/bluetooth_messages',
  );
  static const _stateEvents = EventChannel(
    'com.aidtecnologia.aid_presenter/bluetooth_state',
  );

  final StreamController<PresentationMessage> _messages =
      StreamController<PresentationMessage>.broadcast();
  final StreamController<proto.ConnectionState> _states =
      StreamController<proto.ConnectionState>.broadcast();
  bool _listening = false;
  proto.ConnectionState _lastState = proto.ConnectionState.idle;

  /// Último estado conhecido, usado como estado inicial ao reabrir uma tela.
  proto.ConnectionState get lastConnectionState => _lastState;

  @override
  Stream<PresentationMessage> get messages => _messages.stream;

  @override
  Stream<proto.ConnectionState> get connectionState => _states.stream;

  @override
  proto.TransportCapabilities get capabilities =>
      const proto.TransportCapabilities(
        supportsFileTransfer: true,
        maxMessageBytes: 4 * 1024,
      );

  void _listen() {
    if (_listening) return;
    _listening = true;
    _messageEvents.receiveBroadcastStream().listen((raw) {
      try {
        _messages.add(MessageCodec.decode(raw.toString()));
      } on Object {
        // Ignora mensagens corrompidas; SYNC_STATE corrige o estado depois.
      }
    });
    _stateEvents.receiveBroadcastStream().listen((raw) {
      _lastState = switch (raw.toString()) {
        'connected' => proto.ConnectionState.connected,
        'disconnected' => proto.ConnectionState.disconnected,
        'failed' => proto.ConnectionState.failed,
        _ => proto.ConnectionState.idle,
      };
      _states.add(_lastState);
    });
  }

  Future<bool> isEnabled() async {
    try {
      return await _method.invokeMethod<bool>('isEnabled') ?? false;
    } on Object {
      return false;
    }
  }

  Future<List<BluetoothDeviceInfo>> bondedDevices() async {
    _listen();
    try {
      final result =
          await _method.invokeListMethod<Map<dynamic, dynamic>>(
            'bondedDevices',
          ) ??
          const [];
      return result
          .map(
            (item) =>
                BluetoothDeviceInfo.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } on Object {
      return const [];
    }
  }

  /// Inicia o servidor RFCOMM no HOST.
  Future<void> startServer() async {
    _listen();
    await _method.invokeMethod<void>('startServer');
  }

  /// Conecta o DISPLAY a um endereço MAC pareado.
  Future<void> connectToAddress(String address) async {
    _listen();
    await _method.invokeMethod<void>('connect', {'address': address});
  }

  @override
  Future<void> connect(proto.ConnectionRequest request) async {
    if (request.role == proto.DeviceRole.host) {
      await startServer();
    } else {
      final endpoint = request.endpoint;
      if (endpoint == null || endpoint.isEmpty) {
        throw ArgumentError('Endereço MAC do HOST obrigatório');
      }
      await connectToAddress(endpoint);
    }
  }

  @override
  Future<void> disconnect() => _method.invokeMethod<void>('disconnect');

  @override
  Future<void> send(PresentationMessage message) => _method.invokeMethod<void>(
    'send',
    {'message': MessageCodec.encode(message)},
  );

  @override
  Future<void> dispose() async {
    await disconnect();
    await _messages.close();
    await _states.close();
  }
}
