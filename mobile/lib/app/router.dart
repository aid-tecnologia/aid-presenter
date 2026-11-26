import 'package:go_router/go_router.dart';

import '../core/widgets/placeholder_page.dart';
import 'app_shell.dart';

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
            GoRoute(
              path: '/',
              builder: (context, state) => const PlaceholderPage(
                title: 'Início',
                description: 'Fundação Flutter da Fase 0. Biblioteca, conexão e apresentação chegam nas próximas fases.',
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/library',
              builder: (context, state) => const PlaceholderPage(
                title: 'Biblioteca',
                description: 'Importação e organização de arquivos — Fase 1.',
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/devices',
              builder: (context, state) => const PlaceholderPage(
                title: 'Dispositivos',
                description: 'Conexão HOST/DISPLAY — Fases 3 e 4.',
              ),
            ),
          ],
        ),
      ],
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
