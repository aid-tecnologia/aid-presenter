import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/core/utils/date_format.dart';
import 'package:aid_presenter/core/utils/duration_format.dart';
import 'package:aid_presenter/domain/entities/presentation_session.dart';
import 'package:aid_presenter/core/theme/app_spacing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum HistoryRange { all, today, week, month }

/// Histórico de sessões de apresentação, com busca, filtro e retomada.
class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  final _queryController = TextEditingController();
  HistoryRange _range = HistoryRange.all;

  @override
  void initState() {
    super.initState();
    _queryController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  List<PresentationSession> _filtered(List<PresentationSession> sessions) {
    final query = _queryController.text.trim().toLowerCase();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return sessions.where((session) {
      if (query.isNotEmpty &&
          !session.presentationName.toLowerCase().contains(query)) {
        return false;
      }
      return switch (_range) {
        HistoryRange.all => true,
        HistoryRange.today => !session.startedAt.isBefore(today),
        HistoryRange.week => session.startedAt.isAfter(
          now.subtract(const Duration(days: 7)),
        ),
        HistoryRange.month => session.startedAt.isAfter(
          now.subtract(const Duration(days: 30)),
        ),
      };
    }).toList();
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Limpar histórico?'),
        content: const Text('Todos os registros de apresentação serão removidos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(presentationHistoryRepositoryProvider).clear();
  }

  Future<void> _delete(PresentationSession session) async {
    await ref
        .read(presentationHistoryRepositoryProvider)
        .delete(session.id);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Registro removido.')));
  }

  void _resume(PresentationSession session) {
    context.push('/presentation/session/${session.presentationId}');
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(presentationHistoryProvider);
    final knownIds = ref
        .watch(presentationsProvider)
        .value
        ?.map((presentation) => presentation.id)
        .toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico'),
        actions: [
          sessionsAsync.maybeWhen(
            data: (sessions) => TextButton(
              onPressed: sessions.isEmpty ? null : _clear,
              child: const Text('Limpar'),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: TextField(
                controller: _queryController,
                decoration: InputDecoration(
                  hintText: 'Buscar no histórico',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _queryController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(Icons.close),
                          onPressed: _queryController.clear,
                        ),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final range in HistoryRange.values)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          label: Text(_rangeLabel(range)),
                          selected: _range == range,
                          onSelected: (_) => setState(() => _range = range),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: sessionsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Erro: $error')),
                data: (sessions) {
                  final filtered = _filtered(sessions);
                  if (filtered.isEmpty) {
                    return _EmptyHistory(hasFilter: sessions.isNotEmpty);
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final session = filtered[index];
                      return _SessionCard(
                        session: session,
                        canResume:
                            knownIds == null ||
                            knownIds.contains(session.presentationId),
                        onResume: () => _resume(session),
                        onDelete: () => _delete(session),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _rangeLabel(HistoryRange range) => switch (range) {
    HistoryRange.all => 'Todas',
    HistoryRange.today => 'Hoje',
    HistoryRange.week => '7 dias',
    HistoryRange.month => '30 dias',
  };
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.session,
    required this.canResume,
    required this.onResume,
    required this.onDelete,
  });

  final PresentationSession session;
  final bool canResume;
  final VoidCallback onResume;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = session.isActive
        ? 'Em andamento'
        : session.completed
        ? 'Concluída'
        : 'Interrompida';
    final statusColor = session.isActive
        ? Theme.of(context).colorScheme.primary
        : session.completed
        ? Theme.of(context).colorScheme.secondary
        : Theme.of(context).colorScheme.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.history)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.presentationName,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        formatDateTime(session.startedAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remover do histórico',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${formatTimerDuration(session.duration)} · '
              '${session.lastSlideIndex + 1}/${session.totalSlides} slides · '
              '$status',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: statusColor),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.play_arrow),
                label: const Text('Retomar'),
                onPressed: canResume ? onResume : null,
              ),
            ),
            if (!canResume)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  'A apresentação original foi excluída.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.hasFilter});

  final bool hasFilter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasFilter ? Icons.search_off : Icons.history_toggle_off,
              size: 56,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              hasFilter
                  ? 'Nenhum resultado para os filtros atuais.'
                  : 'Nenhuma apresentação no histórico ainda.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}