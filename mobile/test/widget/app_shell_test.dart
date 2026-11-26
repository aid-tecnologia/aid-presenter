import 'package:aid_presenter/app/app.dart';
import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/entities/presentation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('mostra a navegação inferior e troca de aba', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mediaAssetsProvider.overrideWith(
            (ref) => Stream.value(<MediaAsset>[]),
          ),
          presentationsProvider.overrideWith(
            (ref) => Stream.value(<Presentation>[]),
          ),
        ],
        child: const AidPresenterApp(),
      ),
    );

    expect(find.text('Início'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Biblioteca'), findsOneWidget);
    expect(find.text('Dispositivos'), findsOneWidget);

    await tester.tap(find.text('Biblioteca'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Importar arquivos'), findsOneWidget);
  });
}
