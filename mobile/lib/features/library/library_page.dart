import 'dart:io';

import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

enum _LibraryFilter { all, pdf, images }

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _searchController = TextEditingController();
  _LibraryFilter _filter = _LibraryFilter.all;
  final Set<String> _selectedIds = {};
  bool _importing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    setState(() => _importing = true);
    try {
      final service = ref.read(importServiceProvider);
      await service.pickAndImport();
      if (mounted) {
        if (service.lastPptxConversions > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'PPTX convertido para PDF. Alguns elementos podem mudar de aparência.',
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Arquivos importados')));
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Falha na importação: $error')));
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _rename(MediaAsset asset) async {
    final controller = TextEditingController(text: asset.name);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renomear arquivo'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nome do arquivo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salvar nome'),
          ),
        ],
      ),
    );
    if (confirmed == true && controller.text.trim().isNotEmpty) {
      await ref
          .read(mediaRepositoryProvider)
          .rename(asset.id, controller.text.trim());
    }
    controller.dispose();
  }

  Future<void> _confirmDelete(List<MediaAsset> assets) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          assets.length == 1 ? 'Excluir arquivo?' : 'Excluir arquivos?',
        ),
        content: const Text(
          'Os arquivos selecionados serão removidos deste dispositivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              assets.length == 1 ? 'Excluir arquivo' : 'Excluir arquivos',
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final repository = ref.read(mediaRepositoryProvider);
    for (final asset in assets) {
      await repository.delete(asset.id);
      await File(asset.localPath).delete();
      if (asset.thumbnailPath != null) {
        final thumbnail = File(asset.thumbnailPath!);
        if (await thumbnail.exists()) await thumbnail.delete();
      }
    }
    setState(_selectedIds.clear);
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final assetsAsync = ref.watch(mediaAssetsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIds.isEmpty
              ? 'Biblioteca'
              : '${_selectedIds.length} selecionados',
        ),
        leading: _selectedIds.isEmpty
            ? const BackButton()
            : IconButton(
                tooltip: 'Sair da seleção',
                icon: const Icon(Icons.close),
                onPressed: () => setState(_selectedIds.clear),
              ),
        actions: [
          if (_selectedIds.isEmpty)
            IconButton(
              tooltip: 'Seleção múltipla',
              icon: const Icon(Icons.checklist),
              onPressed: () {
                final assets = assetsAsync.value ?? const <MediaAsset>[];
                if (assets.isEmpty) return;
                setState(() => _selectedIds.add(assets.first.id));
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Buscar na biblioteca',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  for (final filter in _LibraryFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ChoiceChip(
                        label: Text(switch (filter) {
                          _LibraryFilter.all => 'Todos',
                          _LibraryFilter.pdf => 'PDF',
                          _LibraryFilter.images => 'Imagens',
                        }),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _importing ? null : _import,
                  child: Text(
                    _importing ? 'Importando arquivos…' : 'Importar arquivos',
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                'PPTX é convertido em PDF com fidelidade parcial: cores de tema '
                'e imagens com transparência podem mudar.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: assetsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Erro: $error')),
                data: (assets) {
                  final visible = assets.where((asset) {
                    final query = _searchController.text.toLowerCase();
                    final matchesQuery = asset.name.toLowerCase().contains(
                      query,
                    );
                    final matchesFilter = switch (_filter) {
                      _LibraryFilter.all => true,
                      _LibraryFilter.pdf => asset.isPdf,
                      _LibraryFilter.images => !asset.isPdf,
                    };
                    return matchesQuery && matchesFilter;
                  }).toList();

                  if (visible.isEmpty) {
                    return const Center(
                      child: Text(
                        'Sua biblioteca começa aqui. Importe um PDF ou uma imagem.',
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text('${visible.length} arquivos'),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          itemCount: visible.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final asset = visible[index];
                            return _AssetTile(
                              asset: asset,
                              selected: _selectedIds.contains(asset.id),
                              onTap: () {
                                if (_selectedIds.isNotEmpty) {
                                  _toggleSelection(asset.id);
                                } else {
                                  context.push('/library/viewer/${asset.id}');
                                }
                              },
                              onLongPress: () => _toggleSelection(asset.id),
                              onRename: () => _rename(asset),
                              onAdd: () => context.push(
                                '/presentation/new',
                                extra: <String>[asset.id],
                              ),
                              onDelete: () => _confirmDelete([asset]),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _selectedIds.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => context.push(
                          '/presentation/new',
                          extra: _selectedIds.toList(),
                        ),
                        child: const Text('Adicionar à apresentação'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton.filledTonal(
                      tooltip: 'Excluir selecionados',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final assets =
                            (assetsAsync.value ?? const <MediaAsset>[])
                                .where((a) => _selectedIds.contains(a.id))
                                .toList();
                        await _confirmDelete(assets);
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _AssetTile extends StatelessWidget {
  const _AssetTile({
    required this.asset,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    required this.onRename,
    required this.onAdd,
    required this.onDelete,
  });

  final MediaAsset asset;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRename;
  final VoidCallback onAdd;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final thumbnail = asset.thumbnailPath;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        selected: selected,
        selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
        leading: SizedBox(
          width: 56,
          height: 56,
          child: thumbnail != null && File(thumbnail).existsSync()
              ? Image.file(File(thumbnail), fit: BoxFit.cover)
              : Container(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  alignment: Alignment.center,
                  child: Icon(
                    asset.isPdf ? Icons.picture_as_pdf : Icons.image_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
        ),
        title: Text(asset.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          asset.isPdf
              ? 'PDF · ${asset.pageCount} páginas · ${_formatSize(asset.fileSize)}'
              : 'Imagem · ${_formatSize(asset.fileSize)}',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => switch (value) {
            'rename' => onRename(),
            'add' => onAdd(),
            'delete' => onDelete(),
            _ => null,
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'rename', child: Text('Renomear')),
            PopupMenuItem(
              value: 'add',
              child: Text('Adicionar à apresentação'),
            ),
            PopupMenuItem(value: 'delete', child: Text('Excluir arquivo')),
          ],
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }

  static String _formatSize(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
