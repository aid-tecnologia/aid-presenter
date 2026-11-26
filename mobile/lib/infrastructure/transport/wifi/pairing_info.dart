import 'dart:convert';

/// Dados lidos do QR Code exibido pelo HOST.
class PairingInfo {
  const PairingInfo({
    required this.url,
    required this.sessionId,
    required this.token,
    required this.code,
  });

  final String url;
  final String sessionId;
  final String token;
  final String code;

  Map<String, dynamic> toJson() => {
    'url': url,
    'sessionId': sessionId,
    'token': token,
    'code': code,
  };

  factory PairingInfo.fromJson(Map<String, dynamic> json) => PairingInfo(
    url: json['url'] as String,
    sessionId: json['sessionId'] as String,
    token: json['token'] as String,
    code: json['code'] as String,
  );

  factory PairingInfo.fromQr(String raw) =>
      PairingInfo.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
}
