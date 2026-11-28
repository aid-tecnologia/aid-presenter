import 'protocol_error.dart';

/// Eventos suportados pela versão 1 do protocolo.
enum PresentationEvent {
  sessionCreated('SESSION_CREATED'),
  deviceConnected('DEVICE_CONNECTED'),
  deviceDisconnected('DEVICE_DISCONNECTED'),
  sessionStarted('SESSION_STARTED'),
  sessionEnded('SESSION_ENDED'),
  sessionExpired('SESSION_EXPIRED'),
  presentationChanged('PRESENTATION_CHANGED'),
  presentationPaused('PRESENTATION_PAUSED'),
  presentationResumed('PRESENTATION_RESUMED'),
  slideNext('SLIDE_NEXT'),
  slidePrevious('SLIDE_PREVIOUS'),
  slideGoto('SLIDE_GOTO'),
  syncState('SYNC_STATE'),
  transferProgress('TRANSFER_PROGRESS'),
  transferComplete('TRANSFER_COMPLETE'),
  transferError('TRANSFER_ERROR'),
  heartbeat('HEARTBEAT'),
  inkStroke('INK_STROKE'),
  error('ERROR'),
  authFailed('AUTH_FAILED');

  const PresentationEvent(this.wireName);

  final String wireName;

  static PresentationEvent? fromWire(String value) {
    for (final event in values) {
      if (event.wireName == value) return event;
    }
    return null;
  }
}

/// Envelope de mensagem trocada entre HOST e DISPLAY.
class PresentationMessage {
  const PresentationMessage({
    required this.version,
    required this.type,
    required this.sessionId,
    required this.deviceId,
    required this.sessionToken,
    required this.sequence,
    required this.timestamp,
    this.payload = const {},
  });

  static const int currentVersion = 1;

  final int version;
  final PresentationEvent type;
  final String sessionId;
  final String deviceId;
  final String sessionToken;
  final int sequence;
  final int timestamp;
  final Map<String, dynamic> payload;

  PresentationMessage copyWith({
    String? sessionToken,
    int? sequence,
    int? timestamp,
    Map<String, dynamic>? payload,
  }) => PresentationMessage(
    version: version,
    type: type,
    sessionId: sessionId,
    deviceId: deviceId,
    sessionToken: sessionToken ?? this.sessionToken,
    sequence: sequence ?? this.sequence,
    timestamp: timestamp ?? this.timestamp,
    payload: payload ?? this.payload,
  );

  Map<String, dynamic> toJson() => {
    'version': version,
    'type': type.wireName,
    'sessionId': sessionId,
    'deviceId': deviceId,
    'sessionToken': sessionToken,
    'sequence': sequence,
    'timestamp': timestamp,
    'payload': payload,
  };

  /// Constrói uma mensagem a partir de um mapa, validando os campos obrigatórios.
  factory PresentationMessage.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    if (version is! int || version != currentVersion) {
      throw const ProtocolException(
        ProtocolErrorCode.versionMismatch,
        'Versão não suportada',
      );
    }

    final rawType = json['type'];
    if (rawType is! String || PresentationEvent.fromWire(rawType) == null) {
      throw ProtocolException(
        ProtocolErrorCode.unknownEvent,
        'Evento desconhecido: $rawType',
      );
    }

    String requireString(String key) {
      final value = json[key];
      if (value is! String || value.isEmpty) {
        throw ProtocolException(
          ProtocolErrorCode.invalidMessage,
          'Campo obrigatório inválido: $key',
        );
      }
      return value;
    }

    final sequence = json['sequence'];
    final timestamp = json['timestamp'];
    if (sequence is! int || sequence < 0 || timestamp is! int) {
      throw const ProtocolException(
        ProtocolErrorCode.invalidMessage,
        'sequence ou timestamp inválido',
      );
    }

    final payload = json['payload'];

    return PresentationMessage(
      version: version,
      type: PresentationEvent.fromWire(rawType)!,
      sessionId: requireString('sessionId'),
      deviceId: requireString('deviceId'),
      sessionToken: json['sessionToken'] is String
          ? json['sessionToken'] as String
          : '',
      sequence: sequence,
      timestamp: timestamp,
      payload: payload is Map ? Map<String, dynamic>.from(payload) : {},
    );
  }

  static PresentationMessage slideGoto({
    required String sessionId,
    required String deviceId,
    required String sessionToken,
    required int sequence,
    required int index,
  }) => PresentationMessage(
    version: currentVersion,
    type: PresentationEvent.slideGoto,
    sessionId: sessionId,
    deviceId: deviceId,
    sessionToken: sessionToken,
    sequence: sequence,
    timestamp: DateTime.now().millisecondsSinceEpoch,
    payload: {'index': index},
  );

  static PresentationMessage syncState({
    required String sessionId,
    required String deviceId,
    required String sessionToken,
    required int sequence,
    required int index,
  }) => PresentationMessage(
    version: currentVersion,
    type: PresentationEvent.syncState,
    sessionId: sessionId,
    deviceId: deviceId,
    sessionToken: sessionToken,
    sequence: sequence,
    timestamp: DateTime.now().millisecondsSinceEpoch,
    payload: {'index': index},
  );

  static PresentationMessage error({
    required String sessionId,
    required ProtocolErrorCode code,
  }) => PresentationMessage(
    version: currentVersion,
    type: PresentationEvent.error,
    sessionId: sessionId,
    deviceId: 'protocol',
    sessionToken: '',
    sequence: 0,
    timestamp: DateTime.now().millisecondsSinceEpoch,
    payload: {'code': code.wireName},
  );
}
