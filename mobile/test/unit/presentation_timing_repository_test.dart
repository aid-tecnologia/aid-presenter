import 'package:aid_presenter/domain/entities/timer_preferences.dart';
import 'package:aid_presenter/infrastructure/storage/presentation_timing_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<SharedPreferences> prefs() => SharedPreferences.getInstance();

  test('salva e recupera o tempo por slide', () async {
    final repository = SharedPreferencesSlideTimingRepository(await prefs());

    await repository.save('p1', {
      0: const Duration(seconds: 12),
      2: const Duration(minutes: 1, seconds: 5),
    });

    expect(await repository.allFor('p1'), {
      0: const Duration(seconds: 12),
      2: const Duration(minutes: 1, seconds: 5),
    });
    expect(await repository.allFor('p2'), isEmpty);
  });

  test('limpa apenas a apresentação informada', () async {
    final repository = SharedPreferencesSlideTimingRepository(await prefs());
    await repository.save('p1', {0: const Duration(seconds: 1)});
    await repository.save('p2', {0: const Duration(seconds: 2)});

    await repository.clear('p1');

    expect(await repository.allFor('p1'), isEmpty);
    expect(await repository.allFor('p2'), {
      0: const Duration(seconds: 2),
    });
  });

  test('carrega preferências padrão sem alertas', () async {
    final repository = SharedPreferencesTimerPreferencesRepository(
      await prefs(),
    );

    final loaded = await repository.load();

    expect(loaded, TimerPreferences.none);
    expect(loaded.hasAlerts, isFalse);
  });

  test('salva e recupera preferências de alerta', () async {
    final repository = SharedPreferencesTimerPreferencesRepository(
      await prefs(),
    );

    await repository.save(
      const TimerPreferences(
        alertInterval: Duration(minutes: 10),
        target: Duration(minutes: 45),
      ),
    );
    final loaded = await repository.load();

    expect(loaded.alertInterval, const Duration(minutes: 10));
    expect(loaded.target, const Duration(minutes: 45));
    expect(loaded.hasAlerts, isTrue);
  });
}
