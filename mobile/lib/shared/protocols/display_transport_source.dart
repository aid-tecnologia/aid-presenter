import 'presentation_message.dart';
import 'transport_contract.dart' as proto;

/// Fonte de mensagens de um DISPLAY, independente do transporte usado.
///
/// Wi-Fi, Bluetooth e Relay implementam esta interface; a tela de apresentação
/// do DISPLAY depende apenas dela, não do meio de conexão.
abstract interface class DisplayTransportSource {
  Stream<PresentationMessage> get messages;

  Stream<proto.ConnectionState> get connectionState;

  Future<void> disconnect();
}
