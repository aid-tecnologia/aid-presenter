import 'package:go_router/go_router.dart';

import '../core/widgets/placeholder_page.dart';
import '../features/display/display_connect_page.dart';
import '../features/display/display_scan_page.dart';
import '../features/display/display_session_page.dart';
import '../features/history/history_page.dart';
import '../features/home/home_page.dart';
import '../features/host/bluetooth_host_page.dart';
import '../features/host/relay_host_page.dart';
import '../features/host/devices_page.dart';
import '../features/host/host_control_page.dart';
import '../features/host/host_session_page.dart';
import '../features/host/pdf_poc_page.dart';
import '../features/library/library_page.dart';
import '../features/library/media_viewer_page.dart';
import '../features/presentation/create_presentation_page.dart';
import '../features/presentation/presentation_screen.dart';
import '../features/host/poc_screen.dart';
import 'app_shell.dart';

DisplayTransportKind _initialDisplayTransport(String? value) => switch (value) {
  'hotspot' => DisplayTransportKind.hotspot,
  'bluetooth' => DisplayTransportKind.bluetooth,
  'relay' => DisplayTransportKind.relay,
  _ => DisplayTransportKind.wifi,
};

/// Roteamento principal. As rotas de apresentação/pareamento serão telas
/// cheias nas fases seguintes; aqui existem como marcadores navegáveis.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/library',
              builder: (context, state) => const LibraryPage(),
              routes: [
                GoRoute(
                  path: 'viewer/:id',
                  builder: (context, state) =>
                      MediaViewerPage(assetId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/devices',
              builder: (context, state) => const DevicesPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryPage(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const PlaceholderPage(
        title: 'Configurações',
        description: 'Preferências de conexão e apresentação — Fase 4.',
      ),
    ),
    GoRoute(
      path: '/pairing',
      builder: (context, state) => const PlaceholderPage(
        title: 'Parear dispositivo',
        description: 'QR Code e código de pareamento — Fases 3 e 4.',
      ),
    ),
    GoRoute(
      path: '/poc',
      builder: (context, state) => const PocScreen(),
      routes: [
        GoRoute(path: 'pdf', builder: (context, state) => const PdfPocPage()),
      ],
    ),
    GoRoute(
      path: '/presentation/new',
      builder: (context, state) => CreatePresentationPage(
        initialAssetIds: (state.extra as List<String>?) ?? const [],
      ),
    ),
    GoRoute(
      path: '/presentation/edit/:id',
      builder: (context, state) =>
          CreatePresentationPage(presentationId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/bluetooth/host',
      builder: (context, state) => const BluetoothHostPage(),
    ),
    GoRoute(
      path: '/bluetooth/display',
      builder:
          (context, state) => const DisplayConnectPage(
            initial: DisplayTransportKind.bluetooth,
          ),
    ),
    GoRoute(
      path: '/relay/host',
      builder: (context, state) => const RelayHostPage(),
    ),
    GoRoute(
      path: '/relay/display',
      builder:
          (context, state) => const DisplayConnectPage(
            initial: DisplayTransportKind.relay,
          ),
    ),
    GoRoute(
      path: '/host/session',
      builder: (context, state) => const HostSessionPage(),
    ),
    GoRoute(
      path: '/host/control/:id',
      builder: (context, state) =>
          HostControlPage(presentationId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/display/entry',
      builder: (context, state) => const DisplayConnectPage(),
    ),
    GoRoute(
      path: '/display/connect',
      builder:
          (context, state) => DisplayConnectPage(
            initial: _initialDisplayTransport(
              state.uri.queryParameters['transport'],
            ),
          ),
    ),
    GoRoute(
      path: '/display/scan',
      builder: (context, state) => const DisplayScanPage(),
    ),
    GoRoute(
      path: '/display/session',
      builder: (context, state) => const DisplaySessionPage(),
    ),
    GoRoute(
      path: '/presentation/session/:id',
      builder: (context, state) =>
          PresentationScreen(presentationId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/presentation',
      builder: (context, state) => const PlaceholderPage(
        title: 'Apresentação',
        description: 'Controle de slides — Fases 2 e 4.',
      ),
    ),
  ],
  errorBuilder: (context, state) => PlaceholderPage(
    title: 'Página não encontrada',
    description: state.uri.toString(),
  ),
);
