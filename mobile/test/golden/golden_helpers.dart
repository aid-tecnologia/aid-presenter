import 'package:aid_presenter/core/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Carrega o Roboto embarcado sob a família `Inter` usada pelo tema.
///
/// Sem isso, os testes usam a fonte Ahem (caixas pretas) e os goldens não
/// representam a interface real.
Future<void> loadAppFont() async {
  final loader = FontLoader('Inter')
    ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
  await loader.load();

  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<void> useSurface(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Widget themedApp(Widget home) {
  return MaterialApp(theme: AppTheme.light, home: home);
}
