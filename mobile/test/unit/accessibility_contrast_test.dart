import 'dart:math';

import 'package:aid_presenter/core/theme/app_colors.dart';
import 'package:aid_presenter/core/utils/duration_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Luminância relativa conforme WCAG 2.1.
double _luminance(Color color) {
  double channel(double value) {
    return value <= 0.03928
        ? value / 12.92
        : pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrast(Color foreground, Color background) {
  final a = _luminance(foreground);
  final b = _luminance(background);
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('contraste WCAG AA (4.5:1 para texto)', () {
    final pairs = <String, (Color, Color)>{
      'branco sobre primário': (Colors.white, AppColors.primary),
      'branco sobre primário escuro': (Colors.white, AppColors.primaryDark),
      'branco sobre sucesso': (Colors.white, AppColors.success),
      'branco sobre erro': (Colors.white, AppColors.error),
      'tinta sobre superfície': (AppColors.ink, AppColors.surface),
      'tinta sobre fundo': (AppColors.ink, AppColors.background),
      'secundário sobre superfície': (AppColors.muted, AppColors.surface),
      'secundário sobre fundo': (AppColors.muted, AppColors.background),
      'primário sobre superfície': (AppColors.primary, AppColors.surface),
      'primário sobre fundo': (AppColors.primary, AppColors.background),
      'sucesso sobre superfície': (AppColors.success, AppColors.surface),
      'erro sobre superfície': (AppColors.error, AppColors.surface),
    };

    for (final entry in pairs.entries) {
      test(entry.key, () {
        expect(
          _contrast(entry.value.$1, entry.value.$2),
          greaterThanOrEqualTo(4.5),
        );
      });
    }

    test('contorno de campos atinge 3:1 (componentes de interface)', () {
      expect(
        _contrast(AppColors.muted, AppColors.surface),
        greaterThanOrEqualTo(3),
      );
    });
  });

  group('formatSpokenDuration', () {
    test('descreve segundos, minutos e horas', () {
      expect(formatSpokenDuration(Duration.zero), '0 segundos');
      expect(formatSpokenDuration(const Duration(seconds: 1)), '1 segundo');
      expect(
        formatSpokenDuration(const Duration(seconds: 65)),
        '1 minuto e 5 segundos',
      );
      expect(
        formatSpokenDuration(const Duration(minutes: 2)),
        '2 minutos',
      );
      expect(
        formatSpokenDuration(const Duration(hours: 1, minutes: 3)),
        '1 hora e 3 minutos',
      );
      expect(
        formatSpokenDuration(
          const Duration(hours: 1, minutes: 2, seconds: 3),
        ),
        '1 hora e 2 minutos e 3 segundos',
      );
    });
  });
}
