import 'package:aid_presenter/infrastructure/transport/hotspot/hotspot_transport.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_host_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'HotspotTransport expõe capacidades e delega ao servidor HOST',
    () async {
      final session = WifiHostSession();
      final transport = HotspotTransport(session);
      addTearDown(session.dispose);

      expect(transport.capabilities.supportsFileTransfer, isTrue);
      expect(transport.capabilities.maxMessageBytes, 64 * 1024);
      expect(transport.messages, isNotNull);
      expect(transport.connectionState, isNotNull);
    },
  );
}
