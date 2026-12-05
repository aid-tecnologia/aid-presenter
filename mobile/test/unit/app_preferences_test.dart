import 'package:aid_presenter/domain/entities/app_preferences.dart';
import 'package:aid_presenter/domain/entities/transport_kind.dart';
import 'package:aid_presenter/infrastructure/storage/app_preferences_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<SharedPreferences> prefs() => SharedPreferences.getInstance();

  test('sem valores salvos devolve os padrões da spec 08', () async {
    final repository = SharedPreferencesAppPreferencesRepository(await prefs());

    final loaded = await repository.load();

    expect(loaded, AppPreferences.defaults);
    expect(loaded.defaultConnection, DisplayTransportKind.wifi);
    expect(loaded.autoReconnect, isTrue);
    expect(loaded.renderQuality, RenderQuality.high);
    expect(loaded.keepScreenOn, isTrue);
    expect(loaded.cacheMaxMb, 128);
  });

  test('salva e recupera preferências alteradas', () async {
    final repository = SharedPreferencesAppPreferencesRepository(await prefs());
    const updated = AppPreferences(
      defaultConnection: DisplayTransportKind.hotspot,
      autoReconnect: false,
      renderQuality: RenderQuality.economy,
      keepScreenOn: false,
      cacheMaxMb: 256,
    );

    await repository.save(updated);

    expect(await repository.load(), updated);
  });

  test('JSON corrompido volta aos padrões', () async {
    SharedPreferences.setMockInitialValues({
      'app_preferences': 'isto não é json',
    });
    final repository = SharedPreferencesAppPreferencesRepository(await prefs());

    expect(await repository.load(), AppPreferences.defaults);
  });

  test('qualidade de renderização expõe largura e descrição', () {
    expect(RenderQuality.high.width, 1400);
    expect(RenderQuality.balanced.width, 1000);
    expect(RenderQuality.economy.width, 720);
    expect(RenderQuality.high.description, 'Alta - Recomendado');
  });
}
