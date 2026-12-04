import 'dart:ui';

/// Cores semânticas extraídas de `specs/AID • Fundamentos e componentes.png`.
abstract final class AppColors {
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1D4ED8);
  /// Verde escurecido para atingir contraste AA (4.5:1) sobre superfícies
  /// claras quando usado como texto ou ícone.
  static const Color success = Color(0xFF047857);
  static const Color error = Color(0xFFDC2626);
  static const Color ink = Color(0xFF0F172A);
  static const Color muted = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
}
