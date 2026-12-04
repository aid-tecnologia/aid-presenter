import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/core/utils/date_format.dart';
import 'package:aid_presenter/core/utils/duration_format.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Início com apresentações recentes e resumo da biblioteca.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presentationsAsync = ref.watch(presentationsProvider);
    final assetsAsync = ref.watch(mediaAssetsProvider);
    final historyAsync = ref.watch(presentationHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AID Presenter'),
        actions: [
          IconButton(
            tooltip: 'Histórico',
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/history'),
          ),
          IconButton(
            tooltip: 'Configurações',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.lg),
              const Text(
                'Seu palco,\nna palma da mão.',
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.desktop_windows_outlined),
                  title: const Text('Nenhum dispositivo conectado'),
                  subtitle: const Text('Conecte um tablet para apresentar'),
                  trailing: TextButton(
                    onPressed: () => context.go('/devices'),
                    child: const Text('Conectar'),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: () => context.push('/presentation/new'),
                icon: const Icon(Icons.add),
                label: const Text('Nova apresentação'),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => context.go('/devices'),
                child: const Text('Conectar dispositivo'),
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  const Text(
                    'Apresentações recentes',
                    style: AppTypography.title,
                  ),
                  TextButton(
                    onPressed: () => context.go('/library'),
                    child: const Text('Ver biblioteca'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              presentationsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Text('Erro: $error'),
                data: (presentations) {
                  if (presentations.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          'Nenhuma apresentação ainda. Crie uma para começar.',
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final presentation in presentations.take(3))
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.slideshow_outlined),
                            title: Text(presentation.name),
                            subtitle: const Text('Editada recentemente'),
                            trailing: IconButton(
                              tooltip: 'Apresentar',
                              icon: const Icon(Icons.play_arrow),
                              onPressed: () => context.push(
                                '/presentation/session/${presentation.id}',
                              ),
                            ),
                            onTap: () => context.push(
                              '/presentation/edit/${presentation.id}',
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  const Text('Histórico recente', style: AppTypography.title),
                  TextButton(
                    onPressed: () => context.push('/history'),
                    child: const Text('Ver tudo'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              historyAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (sessions) {
                  if (sessions.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          'Nenhuma apresentação realizada ainda. '
                          'Seu histórico aparecerá aqui.',
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final session in sessions.take(3))
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(session.presentationName),
                            subtitle: Text(
                              '${formatDateTime(session.startedAt)} · '
                              '${formatTimerDuration(session.duration)} · '
                              '${session.lastSlideIndex + 1}/'
                              '${session.totalSlides} slides',
                            ),
                            trailing: IconButton(
                              tooltip: 'Retomar',
                              icon: const Icon(Icons.play_arrow),
                              onPressed: () => context.push(
                                '/presentation/session/'
                                '${session.presentationId}',
                              ),
                            ),
                            onTap: () => context.push(
                              '/presentation/session/'
                              '${session.presentationId}',
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              assetsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (assets) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(
                      '${assets.length} arquivos prontos para apresentar',
                    ),
                    subtitle: const Text('PDF, JPG, PNG e WebP'),
                    onTap: () => context.go('/library'),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: () => context.push('/poc'),
                child: const Text('POCs da Fase 0'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
