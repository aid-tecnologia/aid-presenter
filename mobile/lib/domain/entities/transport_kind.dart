/// Transporte selecionado na tela de conexão do DISPLAY.
///
/// Vive no domínio para que preferências persistidas possam referenciá-lo sem
/// depender de telas (features).
enum DisplayTransportKind { wifi, hotspot, bluetooth, relay }
