import 'package:aid_presenter/domain/entities/timer_preferences.dart';
import 'package:aid_presenter/features/presentation/presentation_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 1, 1, 10);

  test('acumula tempo total e do slide atual', () {
    final timer = PresentationTimer();

    timer.tick(start);
    timer.tick(start.add(const Duration(seconds: 30)));

    expect(timer.total, const Duration(seconds: 30));
    expect(timer.slideTime, const Duration(seconds: 30));
  });

  test('pausar congela o tempo e retomar continua', () {
    final timer = PresentationTimer();
    timer.tick(start);
    timer.tick(start.add(const Duration(seconds: 10)));

    timer.setPaused(true, start.add(const Duration(seconds: 10)));
    timer.tick(start.add(const Duration(seconds: 40)));
    expect(timer.total, const Duration(seconds: 10));
    expect(timer.running, isFalse);

    timer.setPaused(false, start.add(const Duration(seconds: 40)));
    timer.tick(start.add(const Duration(seconds: 45)));
    expect(timer.total, const Duration(seconds: 15));
    expect(timer.slideTime, const Duration(seconds: 15));
  });

  test('trocar de slide separa o tempo por slide', () {
    final timer = PresentationTimer(initialIndex: 0);
    timer.tick(start);
    timer.tick(start.add(const Duration(seconds: 20)));

    timer.enterSlide(1, start.add(const Duration(seconds: 20)));
    timer.tick(start.add(const Duration(seconds: 50)));

    expect(timer.slideTime, const Duration(seconds: 30));
    expect(timer.snapshot(), {
      0: const Duration(seconds: 20),
      1: const Duration(seconds: 30),
    });
    expect(timer.total, const Duration(seconds: 50));
  });

  test('alerta recorrente dispara uma vez por intervalo', () {
    final alerts = <TimerAlert>[];
    final timer = PresentationTimer(
      initialPreferences: const TimerPreferences(alertInterval: Duration(minutes: 5)),
    )..onAlert = alerts.add;

    timer.tick(start);
    timer.tick(start.add(const Duration(minutes: 4)));
    expect(alerts, isEmpty);

    timer.tick(start.add(const Duration(minutes: 5, seconds: 1)));
    expect(alerts, hasLength(1));
    expect(alerts.single.kind, TimerAlertKind.interval);

    timer.tick(start.add(const Duration(minutes: 5, seconds: 2)));
    expect(alerts, hasLength(1));

    timer.tick(start.add(const Duration(minutes: 10, seconds: 1)));
    expect(alerts, hasLength(2));
  });

  test('alerta de limite total dispara apenas uma vez', () {
    final alerts = <TimerAlert>[];
    final timer = PresentationTimer(
      initialPreferences: const TimerPreferences(target: Duration(minutes: 30)),
    )..onAlert = alerts.add;

    timer.tick(start);
    timer.tick(start.add(const Duration(minutes: 30, seconds: 1)));
    timer.tick(start.add(const Duration(minutes: 35)));

    expect(alerts, hasLength(1));
    expect(alerts.single.kind, TimerAlertKind.target);
  });

  test('novas preferências não disparam alertas atrasados', () {
    final alerts = <TimerAlert>[];
    final timer = PresentationTimer()..onAlert = alerts.add;
    timer.tick(start);
    timer.tick(start.add(const Duration(minutes: 12)));

    timer.setPreferences(
      const TimerPreferences(alertInterval: Duration(minutes: 5)),
    );
    timer.tick(start.add(const Duration(minutes: 12, seconds: 2)));
    expect(alerts, isEmpty);

    timer.tick(start.add(const Duration(minutes: 15, seconds: 1)));
    expect(alerts, hasLength(1));
  });

  test('formata duração em mm:ss e h:mm:ss', () {
    expect(formatTimerDuration(const Duration(seconds: 5)), '00:05');
    expect(formatTimerDuration(const Duration(minutes: 12, seconds: 3)), '12:03');
    expect(
      formatTimerDuration(
        const Duration(hours: 2, minutes: 3, seconds: 4),
      ),
      '2:03:04',
    );
  });
}
