import 'package:aid_presenter/data/local/app_database.dart';
import 'package:aid_presenter/data/repositories/drift_presentation_history_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late DriftPresentationHistoryRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftPresentationHistoryRepository(database);
  });

  tearDown(() => database.close());

  test('inicia, atualiza o slide e finaliza uma sessão', () async {
    final id = await repository.startSession(
      presentationId: 'p1',
      presentationName: 'Conexões que movem',
      totalSlides: 5,
      initialIndex: 0,
    );

    await repository.updateSlide(id, 3);
    await repository.finishSession(id);

    final session = (await repository.getAll()).single;
    expect(session.presentationName, 'Conexões que movem');
    expect(session.lastSlideIndex, 3);
    expect(session.totalSlides, 5);
    expect(session.endedAt, isNotNull);
    expect(session.isActive, isFalse);
    expect(session.completed, isFalse);
    expect(session.progress, closeTo(0.8, 0.001));
  });

  test('iniciar uma nova sessão encerra a sessão ativa anterior', () async {
    final first = await repository.startSession(
      presentationId: 'p1',
      presentationName: 'Primeira',
      totalSlides: 3,
      initialIndex: 0,
    );
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = await repository.startSession(
      presentationId: 'p2',
      presentationName: 'Segunda',
      totalSlides: 4,
      initialIndex: 1,
    );

    final sessions = await repository.getAll();
    expect(sessions, hasLength(2));
    final firstSession = sessions.firstWhere((item) => item.id == first);
    final secondSession = sessions.firstWhere((item) => item.id == second);
    expect(firstSession.endedAt, isNotNull);
    expect(secondSession.endedAt, isNull);
    expect(sessions.first.id, second);
  });

  test('assinala sessão concluída ao chegar ao último slide', () async {
    final id = await repository.startSession(
      presentationId: 'p1',
      presentationName: 'Completa',
      totalSlides: 3,
      initialIndex: 0,
    );

    await repository.finishSession(id, lastSlideIndex: 2);

    final session = (await repository.getAll()).single;
    expect(session.completed, isTrue);
    expect(session.lastSlideIndex, 2);
  });

  test('remove um registro e limpa todo o histórico', () async {
    final first = await repository.startSession(
      presentationId: 'p1',
      presentationName: 'Primeira',
      totalSlides: 2,
      initialIndex: 0,
    );
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await repository.startSession(
      presentationId: 'p2',
      presentationName: 'Segunda',
      totalSlides: 2,
      initialIndex: 0,
    );

    await repository.delete(first);
    expect(await repository.getAll(), hasLength(1));

    await repository.clear();
    expect(await repository.getAll(), isEmpty);
  });

  test('stream do histórico reflete novas sessões', () async {
    final stream = repository.watchAll();
    final firstEmission = await stream.first;
    expect(firstEmission, isEmpty);

    await repository.startSession(
      presentationId: 'p1',
      presentationName: 'Ao vivo',
      totalSlides: 1,
      initialIndex: 0,
    );

    final sessions = await repository.watchAll().first;
    expect(sessions.single.presentationName, 'Ao vivo');
  });
}