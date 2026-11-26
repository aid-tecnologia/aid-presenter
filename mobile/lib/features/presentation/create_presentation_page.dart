import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/entities/media_asset.dart';
import 'package:aid_presenter/domain/entities/presentation_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// Criação/edição de apresentação com seleção de intervalo de páginas e ordem.
class CreatePresentationPage extends ConsumerStatefulWidget {
  const CreatePresentationPage({
    this.initialAssetIds = const [],
    this.presentationId,
    super.key,
  });

  final List<String> initialAssetIds;
  final String? presentationId;

  @override
  ConsumerState<CreatePresentationPage> createState() =>
      _CreatePresentationPageState();
}

class _CreatePresentationPageState
    extends ConsumerState<CreatePresentationPage> {
  final _nameController = TextEditingController(text: 'Nova apresentação');
  final List<PresentationItemDraft> _items = [];
  final Map<String, MediaAsset> _assetsById = {};
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _initialize(List<MediaAsset> assets) async {
    if (_initialized) return;
    _initialized = true;
    _assetsById.addEntries(assets.map((asset) => MapEntry(asset.id, asset)));

    if (widget.presentationId != null) {
      final repository = ref.read(presentationRepositoryProvider);
      final presentation = await repository.getById(widget.presentationId!);
      if (presentation != null && mounted) {
        _nameController.text = presentation.name;
      }
      final items = await repository.getItems(widget.presentationId!);
      if (mounted) {
        setState(() {
          _items
            ..clear()
            ..addAll(
              items.map(
                (item) => PresentationItemDraft(
                  mediaAssetId: item.mediaAssetId,
                  position: item.position,
                  pageStart: item.pageStart,
                  pageEnd: item.pageEnd,
                ),
              ),
            );
        });
      }
      return;
    }

    var position = 0;
    for (final id in widget.initialAssetIds) {
      final asset = assets.where((item) => item.id == id).toList();
      if (asset.isEmpty) continue;
      setState(() {
        _items.add(
          PresentationItemDraft(
            mediaAssetId: id,
            position: position++,
            pageEnd: asset.first.pageCount,
          ),
        );
      });
    }
  }

  Future<void> _showAddDialog(List<MediaAsset> assets) async {
    final selected = <String>{};
    final confirmed = await showDialog<Set<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Adicionar arquivos'),
          content: SizedBox(
            width: double.maxFinite,
            height: 320,
            child: assets.isEmpty
                ? const Center(
                    child: Text('Importe arquivos na biblioteca primeiro.'),
                  )
                : ListView(
                    children: [
                      for (final asset in assets)
                        CheckboxListTile(
                          title: Text(asset.name),
                          subtitle: Text(
                            asset.isPdf
                                ? 'PDF · ${asset.pageCount} páginas'
                                : 'Imagem',
                          ),
                          value: selected.contains(asset.id),
                          onChanged: (checked) => setDialogState(() {
                            if (checked == true) {
                              selected.add(asset.id);
                            } else {
                              selected.remove(asset.id);
                            }
                          }),
                        ),
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, selected),
              child: const Text('Adicionar'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == null || confirmed.isEmpty) return;
    setState(() {
      for (final id in confirmed) {
        final asset = assets.firstWhere((item) => item.id == id);
        _items.add(
          PresentationItemDraft(
            mediaAssetId: id,
            position: _items.length,
            pageEnd: asset.pageCount,
          ),
        );
      }
    });
  }

  Future<void> _editRange(PresentationItemDraft item, MediaAsset asset) async {
    if (!asset.isPdf) return;
    final startController = TextEditingController(text: '${item.pageStart}');
    final endController = TextEditingController(text: '${item.pageEnd}');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Intervalo de páginas — ${asset.name}'),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: startController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'De'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                controller: endController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Até'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (saved != true) return;

    final start = int.tryParse(startController.text) ?? 1;
    final end = int.tryParse(endController.text) ?? asset.pageCount;
    final clampedStart = start.clamp(1, asset.pageCount);
    final clampedEnd = end.clamp(clampedStart, asset.pageCount);
    setState(() {
      final index = _items.indexOf(item);
      _items[index] = PresentationItemDraft(
        mediaAssetId: item.mediaAssetId,
        position: item.position,
        pageStart: clampedStart,
        pageEnd: clampedEnd,
      );
    });
  }

  Future<String?> _save({required bool startPresentation}) async {
    if (_nameController.text.trim().isEmpty || _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe o nome e adicione ao menos um arquivo.'),
        ),
      );
      return null;
    }
    setState(() => _saving = true);
    final repository = ref.read(presentationRepositoryProvider);
    final ordered = [
      for (var i = 0; i < _items.length; i++)
        PresentationItemDraft(
          mediaAssetId: _items[i].mediaAssetId,
          position: i,
          pageStart: _items[i].pageStart,
          pageEnd: _items[i].pageEnd,
        ),
    ];
    final id = widget.presentationId;
    if (id == null) {
      return repository.create(_nameController.text.trim(), ordered);
    }
    await repository.update(id, _nameController.text.trim(), ordered);
    return id;
  }

  @override
  Widget build(BuildContext context) {
    final assetsAsync = ref.watch(mediaAssetsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Criar apresentação')),
      body: assetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro: $error')),
        data: (assets) {
          _initialize(assets);
          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nome da apresentação',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Conteúdo',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text('${_items.length} itens'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    itemCount: _items.length,
                    onReorderItem: (oldIndex, newIndex) => setState(() {
                      final item = _items.removeAt(oldIndex);
                      _items.insert(newIndex, item);
                      for (var i = 0; i < _items.length; i++) {
                        _items[i] = PresentationItemDraft(
                          mediaAssetId: _items[i].mediaAssetId,
                          position: i,
                          pageStart: _items[i].pageStart,
                          pageEnd: _items[i].pageEnd,
                        );
                      }
                    }),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      final asset = _assetsById[item.mediaAssetId];
                      final key = ValueKey('${item.mediaAssetId}-$index');
                      return Card(
                        key: key,
                        child: ListTile(
                          leading: CircleAvatar(child: Text('${index + 1}')),
                          title: Text(asset?.name ?? item.mediaAssetId),
                          subtitle: Text(
                            asset != null && asset.isPdf
                                ? 'PDF · páginas ${item.pageStart}–${item.pageEnd}'
                                : 'Imagem · 1 slide',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (asset != null && asset.isPdf)
                                IconButton(
                                  tooltip: 'Intervalo de páginas',
                                  icon: const Icon(Icons.tune),
                                  onPressed: () => _editRange(item, asset),
                                ),
                              IconButton(
                                tooltip: 'Remover',
                                icon: const Icon(Icons.close),
                                onPressed: () =>
                                    setState(() => _items.removeAt(index)),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: OutlinedButton(
                    onPressed: () => _showAddDialog(assets),
                    child: const Text('+ Adicionar arquivos'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      OutlinedButton(
                        onPressed: _saving
                            ? null
                            : () async {
                                final navigator = Navigator.of(context);
                                await _save(startPresentation: false);
                                navigator.pop();
                              },
                        child: const Text('Salvar apresentação'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FilledButton(
                        onPressed: _saving
                            ? null
                            : () async {
                                final router = GoRouter.of(context);
                                final id = await _save(startPresentation: true);
                                if (id != null) {
                                  router.push('/presentation/session/$id');
                                }
                              },
                        child: const Text('Iniciar apresentação'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
