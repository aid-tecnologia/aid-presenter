import 'package:aid_presenter/infrastructure/storage/presenter_notes_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  Future<SharedPreferencesPresenterNotesRepository> repository() async =>
      SharedPreferencesPresenterNotesRepository(
        await SharedPreferences.getInstance(),
      );

  test('guarda e recupera anotação por apresentação e slide', () async {
    final repo = await repository();

    await repo.set('p1', 3, 'Explicar o gráfico');

    expect(await repo.get('p1', 3), 'Explicar o gráfico');
    expect(await repo.get('p1', 2), isNull);
    expect(await repo.get('p2', 3), isNull);
  });

  test('texto vazio remove a anotação', () async {
    final repo = await repository();
    await repo.set('p1', 0, 'Temporária');

    await repo.set('p1', 0, '   ');

    expect(await repo.get('p1', 0), isNull);
  });

  test('lista todas as anotações da apresentação', () async {
    final repo = await repository();
    await repo.set('p1', 0, 'Primeira');
    await repo.set('p1', 2, 'Terceira');
    await repo.set('p2', 0, 'Outra apresentação');

    final notes = await repo.allFor('p1');

    expect(notes, {0: 'Primeira', 2: 'Terceira'});
  });

  test('limpa apenas a apresentação informada', () async {
    final repo = await repository();
    await repo.set('p1', 0, 'Primeira');
    await repo.set('p2', 0, 'Segunda');

    await repo.clear('p1');

    expect(await repo.allFor('p1'), isEmpty);
    expect(await repo.get('p2', 0), 'Segunda');
  });
}
