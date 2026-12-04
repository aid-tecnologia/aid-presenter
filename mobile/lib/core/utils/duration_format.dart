/// Formata uma duração como `mm:ss` ou `h:mm:ss`.
String formatTimerDuration(Duration duration) {
  final totalSeconds = duration.inSeconds;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final paddedSeconds = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$paddedSeconds';
  }
  return '${minutes.toString().padLeft(2, '0')}:$paddedSeconds';
}

/// Formata uma duração em texto falado, por exemplo `1 minuto e 5 segundos`.
///
/// Usado em rótulos de acessibilidade, onde `01:05` não é lido naturalmente.
String formatSpokenDuration(Duration duration) {
  final totalSeconds = duration.inSeconds;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final parts = <String>[];
  if (hours > 0) parts.add('$hours ${hours == 1 ? 'hora' : 'horas'}');
  if (minutes > 0) parts.add('$minutes ${minutes == 1 ? 'minuto' : 'minutos'}');
  if (seconds > 0 || parts.isEmpty) {
    parts.add('$seconds ${seconds == 1 ? 'segundo' : 'segundos'}');
  }
  return parts.join(' e ');
}