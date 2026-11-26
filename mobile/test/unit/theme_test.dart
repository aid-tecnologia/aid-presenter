import 'package:flutter_test/flutter_test.dart';

import 'package:aid_presenter/core/theme/app_colors.dart';
import 'package:aid_presenter/core/theme/app_theme.dart';
import 'package:aid_presenter/core/theme/app_typography.dart';

void main() {
  test('tema usa os tokens semânticos do sistema de design', () {
    final theme = AppTheme.light;

    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.error, AppColors.error);
    expect(theme.colorScheme.onSurface, AppColors.ink);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.textTheme.bodyLarge?.fontFamily, AppTypography.fontFamily);
  });
}
