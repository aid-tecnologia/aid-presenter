import 'package:aid_presenter/shared/protocols/presentation_message.dart';
import 'package:aid_presenter/shared/protocols/transport_contract.dart'
    as proto;
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_host_session.dart';

/// Transporte HOST sobre a rede criada pelo hotspot do celular.
///
/// Reutiliza o servidor Wi-Fi: a única diferença é a origem do endereço IP,
/// descoberta automaticamente pelo [WifiHostSession].
class HotspotTransport implements proto.PresentationTransport {
  HotspotTransport(this._session);

  final WifiHostSession _session;

  @override
  Future<void> connect(proto.ConnectionRequest request) => _session.start();

  @override
  Future<void> disconnect() => _session.dispose();

  @override
  Future<void> send(PresentationMessage message) => _session.send(message);

  @override
  Stream<PresentationMessage> get messages => _session.messages;

  @override
  Stream<proto.ConnectionState> get connectionState => _session.connectionState;

  @override
  proto.TransportCapabilities get capabilities =>
      const proto.TransportCapabilities(
        supportsFileTransfer: true,
        maxMessageBytes: 64 * 1024,
      );

  @override
  Future<void> dispose() => _session.dispose();
}
