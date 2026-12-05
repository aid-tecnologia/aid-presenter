import 'package:aid_presenter/domain/entities/transport_kind.dart';

/// Preferências persistidas da tela de Configurações (spec 08).
class AppPreferences {
  const AppPreferences({
    this.defaultConnection = DisplayTransportKind.wifi,
    this.autoReconnect = true,
    this.renderQuality = RenderQuality.high,
    this.keepScreenOn = true,
    this.cacheMaxMb = 128,
  });

  static const defaults = AppPreferences();

  final DisplayTransportKind defaultConnection;
  final bool autoReconnect;
  final RenderQuality renderQuality;
  final bool keepScreenOn;
  final int cacheMaxMb;

  int get cacheMaxBytes => cacheMaxMb * 1024 * 1024;

  AppPreferences copyWith({
    DisplayTransportKind? defaultConnection,
    bool? autoReconnect,
    RenderQuality? renderQuality,
    bool? keepScreenOn,
    int? cacheMaxMb,
  }) {
    return AppPreferences(
      defaultConnection: defaultConnection ?? this.defaultConnection,
      autoReconnect: autoReconnect ?? this.autoReconnect,
      renderQuality: renderQuality ?? this.renderQuality,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      cacheMaxMb: cacheMaxMb ?? this.cacheMaxMb,
    );
  }

  Map<String, dynamic> toJson() => {
    'defaultConnection': defaultConnection.name,
    'autoReconnect': autoReconnect,
    'renderQuality': renderQuality.name,
    'keepScreenOn': keepScreenOn,
    'cacheMaxMb': cacheMaxMb,
  };

  factory AppPreferences.fromJson(Map<String, dynamic> json) {
    final connectionName = json['defaultConnection'] as String?;
    final qualityName = json['renderQuality'] as String?;
    final cacheMb = (json['cacheMaxMb'] as num?)?.toInt();
    return AppPreferences(
      defaultConnection: DisplayTransportKind.values.firstWhere(
        (value) => value.name == connectionName,
        orElse: () => DisplayTransportKind.wifi,
      ),
      autoReconnect: json['autoReconnect'] as bool? ?? true,
      renderQuality: RenderQuality.values.firstWhere(
        (value) => value.name == qualityName,
        orElse: () => RenderQuality.high,
      ),
      keepScreenOn: json['keepScreenOn'] as bool? ?? true,
      cacheMaxMb: (cacheMb != null && cacheMb > 0) ? cacheMb : 128,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.defaultConnection == defaultConnection &&
      other.autoReconnect == autoReconnect &&
      other.renderQuality == renderQuality &&
      other.keepScreenOn == keepScreenOn &&
      other.cacheMaxMb == cacheMaxMb;

  @override
  int get hashCode => Object.hash(
    defaultConnection,
    autoReconnect,
    renderQuality,
    keepScreenOn,
    cacheMaxMb,
  );
}

enum RenderQuality {
  high(label: 'Alta', detail: 'Recomendado', width: 1400),
  balanced(label: 'Média', detail: 'Mais rápida', width: 1000),
  economy(label: 'Econômica', detail: 'Menos memória', width: 720);

  const RenderQuality({
    required this.label,
    required this.detail,
    required this.width,
  });

  final String label;
  final String detail;
  final int width;

  String get description => '$label - $detail';
}
