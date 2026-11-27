import 'package:aid_presenter/infrastructure/transport/bluetooth/bluetooth_transport.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.aidtecnologia.aid_presenter/bluetooth');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'disconnect':
            return null;
          case 'isEnabled':
            return true;
          default:
            return null;
        }
      });

  test(
    'BluetoothTransport declara suporte a transferência em blocos',
    () async {
      final transport = BluetoothTransport();
      addTearDown(transport.dispose);

      expect(transport.capabilities.supportsFileTransfer, isTrue);
      expect(transport.capabilities.maxMessageBytes, 4 * 1024);
      expect(await transport.isEnabled(), isTrue);
    },
  );

  test('BluetoothTransport retém o último estado de conexão', () async {
    final transport = BluetoothTransport();
    addTearDown(transport.dispose);

    const stateChannel = EventChannel(
      'com.aidtecnologia.aid_presenter/bluetooth_state',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          stateChannel,
          MockStreamHandler.inline(
            onListen: (arguments, sink) {
              sink.success('connected');
            },
          ),
        );

    await transport.bondedDevices();
    await Future<void>.delayed(Duration.zero);

    expect(transport.lastConnectionState.toString(), 'ConnectionState.connected');
  });
}
