import 'package:aid_presenter/data/local/app_database.dart';
import 'package:aid_presenter/data/repositories/drift_presentation_history_repository.dart';
import 'package:aid_presenter/domain/usecases/presentation_session_recorder.dart';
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

  test('registra a sessão, o slide e o encerramento', () async {
    final recorder = PresentationSessionRecorder(repository);

    await recorder.start(
      presentationId: 'p1',
      presentationName: 'Relay',
      totalSlides: 4,
      initialIndex: 0,
    );
    expect(recorder.isRecording, isTrue);

    await recorder.updateSlide(2);
    await recorder.finish();

    expect(recorder.isRecording, isFalse);
    final session = (await repository.getAll()).single;
    expect(session.presentationName, 'Relay');
    expect(session.lastSlideIndex, 2);
    expect(session.totalSlides, 4);
    expect(session.endedAt, isNotNull);
  });

  test('ignora start repetido e updateSlide antes de começar', () async {
    final recorder = PresentationSessionRecorder(repository);

    await recorder.updateSlide(3);
    expect(await repository.getAll(), isEmpty);

    await recorder.start(
      presentationId: 'p1',
      presentationName: 'Bluetooth',
      totalSlides: 3,
      initialIndex: 1,
    );
    final firstId = recorder.sessionId;
    await recorder.start(
      presentationId: 'p2',
      presentationName: 'Outra',
      totalSlides: 3,
      initialIndex: 0,
    );

    expect(recorder.sessionId, firstId);
    final sessions = await repository.getAll();
    expect(sessions, hasLength(1));
    expect(sessions.single.presentationName, 'Bluetooth');
    expect(sessions.single.lastSlideIndex, 1);
  });

  test('finish é idempotente e aplica o último slide informado', () async {
    final recorder = PresentationSessionRecorder(repository);
    await recorder.start(
      presentationId: 'p1',
      presentationName: 'Wi-Fi',
      totalSlides: 2,
      initialIndex: 0,
    );

    await recorder.finish(lastSlideIndex: 1);
    await recorder.finish();

    final session = (await repository.getAll()).single;
    expect(session.completed, isTrue);
    expect(session.lastSlideIndex, 1);
  });
}
