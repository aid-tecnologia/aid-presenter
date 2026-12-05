import 'package:aid_presenter/data/local/app_database.dart' as db;
import 'package:aid_presenter/data/repositories/drift_media_asset_repository.dart';
import 'package:aid_presenter/data/repositories/drift_presentation_history_repository.dart';
import 'package:aid_presenter/data/repositories/drift_presentation_repository.dart';
import 'package:aid_presenter/domain/entities/app_preferences.dart';
import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/entities/presentation.dart';
import 'package:aid_presenter/domain/entities/presentation_session.dart';
import 'package:aid_presenter/domain/repositories/app_preferences_repository.dart';
import 'package:aid_presenter/domain/repositories/media_asset_repository.dart';
import 'package:aid_presenter/domain/repositories/presentation_history_repository.dart';
import 'package:aid_presenter/domain/repositories/presenter_notes_repository.dart';
import 'package:aid_presenter/domain/repositories/presentation_repository.dart';
import 'package:aid_presenter/domain/repositories/slide_timing_repository.dart';
import 'package:aid_presenter/domain/repositories/timer_preferences_repository.dart';
import 'package:aid_presenter/domain/usecases/presentation_engine.dart';
import 'package:aid_presenter/shared/protocols/display_transport_source.dart';
import 'package:aid_presenter/features/library/import_media_service.dart';
import 'package:aid_presenter/infrastructure/storage/app_preferences_repository.dart';
import 'package:aid_presenter/infrastructure/transport/bluetooth/bluetooth_transport.dart';
import 'package:aid_presenter/infrastructure/transport/relay/relay_transport.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_display_client.dart';
import 'package:aid_presenter/infrastructure/transport/wifi/wifi_host_session.dart';
import 'package:aid_presenter/infrastructure/storage/presentation_timing_repository.dart';
import 'package:aid_presenter/infrastructure/storage/presenter_notes_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final databaseProvider = Provider<db.AppDatabase>((ref) {
  final database = db.AppDatabase.defaults();
  ref.onDispose(database.close);
  return database;
});

final mediaRepositoryProvider = Provider<MediaAssetRepository>(
  (ref) => DriftMediaAssetRepository(ref.watch(databaseProvider)),
);

final presentationRepositoryProvider = Provider<PresentationRepository>(
  (ref) => DriftPresentationRepository(ref.watch(databaseProvider)),
);

final presentationHistoryRepositoryProvider =
    Provider<PresentationHistoryRepository>(
      (ref) => DriftPresentationHistoryRepository(ref.watch(databaseProvider)),
    );

final presentationHistoryProvider = StreamProvider<List<PresentationSession>>(
  (ref) => ref.watch(presentationHistoryRepositoryProvider).watchAll(),
);

final mediaAssetsProvider = StreamProvider<List<MediaAsset>>(
  (ref) => ref.watch(mediaRepositoryProvider).watchAll(),
);

final presentationsProvider = StreamProvider<List<Presentation>>(
  (ref) => ref.watch(presentationRepositoryProvider).watchAll(),
);

final importServiceProvider = Provider<ImportMediaService>(
  (ref) => ImportMediaService(ref.watch(mediaRepositoryProvider)),
);

final hostSessionProvider = Provider<WifiHostSession>((ref) {
  final session = WifiHostSession();
  ref.onDispose(() {
    session.dispose();
  });
  return session;
});

final displayClientProvider = Provider<WifiDisplayClient>((ref) {
  final client = WifiDisplayClient();
  ref.onDispose(() {
    client.dispose();
  });
  return client;
});

final bluetoothTransportProvider = Provider<BluetoothTransport>((ref) {
  final transport = BluetoothTransport();
  ref.onDispose(() {
    transport.dispose();
  });
  return transport;
});

/// Transporte ativo do DISPLAY, selecionado pela tela de configuração.
class ActiveDisplayTransport extends Notifier<DisplayTransportSource?> {
  @override
  DisplayTransportSource? build() => null;

  void select(DisplayTransportSource? source) => state = source;
}

final activeDisplayTransportProvider =
    NotifierProvider<ActiveDisplayTransport, DisplayTransportSource?>(
      ActiveDisplayTransport.new,
    );

final presenterNotesRepositoryProvider =
    FutureProvider<PresenterNotesRepository>((ref) async {
      final prefs = await SharedPreferences.getInstance();
      return SharedPreferencesPresenterNotesRepository(prefs);
    });

final slideTimingRepositoryProvider = FutureProvider<SlideTimingRepository>((
  ref,
) async {
  final prefs = await SharedPreferences.getInstance();
  return SharedPreferencesSlideTimingRepository(prefs);
});

final timerPreferencesRepositoryProvider =
    FutureProvider<TimerPreferencesRepository>((ref) async {
      final prefs = await SharedPreferences.getInstance();
      return SharedPreferencesTimerPreferencesRepository(prefs);
    });

final appPreferencesRepositoryProvider =
    FutureProvider<AppPreferencesRepository>((ref) async {
      final prefs = await SharedPreferences.getInstance();
      return SharedPreferencesAppPreferencesRepository(prefs);
    });

final appPreferencesProvider = FutureProvider<AppPreferences>((ref) async {
  final repository = await ref.watch(appPreferencesRepositoryProvider.future);
  return repository.load();
});

final relayTransportProvider = Provider<RelayTransport>((ref) {
  final transport = RelayTransport();
  ref.onDispose(() {
    transport.dispose();
  });
  return transport;
});

/// Carrega uma apresentação e constrói o motor com a sequência de slides.
final presentationEngineProvider =
    FutureProvider.family<PresentationEngine, String>((ref, id) async {
      final presentationRepository = ref.watch(presentationRepositoryProvider);
      final mediaRepository = ref.watch(mediaRepositoryProvider);

      final presentation = await presentationRepository.getById(id);
      if (presentation == null) {
        throw StateError('Apresentação $id não encontrada');
      }
      final items = await presentationRepository.getItems(id);
      final assets = await mediaRepository.getAll();

      return PresentationEngine(
        presentation: presentation,
        items: items,
        assets: {for (final asset in assets) asset.id: asset},
        onIndexChanged: (index) =>
            presentationRepository.setLastSlide(id, index),
      );
    });
