import 'package:aid_presenter/app/providers.dart';
import 'package:aid_presenter/domain/entities/app_preferences.dart';
import 'package:aid_presenter/domain/entities/transport_kind.dart';
import 'package:aid_presenter/infrastructure/storage/display_cache.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  AppPreferences? _preferences;
  bool _saving = false;

  Future<void> _save(AppPreferences preferences) async {
    setState(() => _preferences = preferences);
    final repository = await ref.read(appPreferencesRepositoryProvider.future);
    await repository.save(preferences);
    ref.invalidate(appPreferencesProvider);
  }

  Future<void> _clearCache() async {
    setState(() => _saving = true);
    try {
      final prefs = _preferences ?? AppPreferences.defaults;
      final cache = DisplayCache(maxBytes: prefs.cacheMaxBytes);
      await cache.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cache de arquivos limpo.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickConnection() async {
    final current =
        _preferences?.defaultConnection ?? DisplayTransportKind.wifi;
    final selected = await showModalBottomSheet<DisplayTransportKind>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final kind in DisplayTransportKind.values)
              ListTile(
                title: Text(_connectionLabel(kind)),
                trailing: kind == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, kind),
              ),
          ],
        ),
      ),
    );
    if (selected == null || _preferences == null) return;
    await _save(_preferences!.copyWith(defaultConnection: selected));
  }

  Future<void> _pickQuality() async {
    final current = _preferences?.renderQuality ?? RenderQuality.high;
    final selected = await showModalBottomSheet<RenderQuality>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final quality in RenderQuality.values)
              ListTile(
                title: Text(quality.label),
                subtitle: Text(quality.detail),
                trailing: quality == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, quality),
              ),
          ],
        ),
      ),
    );
    if (selected == null || _preferences == null) return;
    await _save(_preferences!.copyWith(renderQuality: selected));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(appPreferencesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro: $error')),
        data: (loaded) {
          _preferences ??= loaded;
          final prefs = _preferences!;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const _SectionTitle('CONEXÃO'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Preferência de conexão'),
                      subtitle: Text(_connectionLabel(prefs.defaultConnection)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickConnection,
                    ),
                    SwitchListTile(
                      title: const Text('Reconexão automática'),
                      subtitle: const Text('Retomar a sessão sem interrupções'),
                      value: prefs.autoReconnect,
                      onChanged: (value) =>
                          _save(prefs.copyWith(autoReconnect: value)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SectionTitle('APRESENTAÇÃO'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Qualidade de renderização'),
                      subtitle: Text(prefs.renderQuality.description),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickQuality,
                    ),
                    const ListTile(
                      title: Text('Configurações de tela'),
                      subtitle: Text('Automática - fundo preto'),
                    ),
                    SwitchListTile(
                      title: const Text('Manter tela ligada'),
                      subtitle: const Text('Durante a apresentação'),
                      value: prefs.keepScreenOn,
                      onChanged: (value) =>
                          _save(prefs.copyWith(keepScreenOn: value)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SectionTitle('ARMAZENAMENTO'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Cache de arquivos'),
                      subtitle: Text('${prefs.cacheMaxMb} MB'),
                    ),
                    ListTile(
                      title: const Text('Limpar cache'),
                      subtitle: const Text(
                        'Remove arquivos baixados no tablet',
                      ),
                      trailing: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.delete_outline),
                      onTap: _saving ? null : _clearCache,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _SectionTitle('SOBRE'),
              const Card(
                child: Column(
                  children: [
                    ListTile(
                      title: Text('AID Presenter'),
                      subtitle: Text('Versão 1.0.0 - AID Tecnologia'),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Feito para conectar ideias.'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _connectionLabel(DisplayTransportKind kind) => switch (kind) {
    DisplayTransportKind.wifi => 'Wi-Fi local',
    DisplayTransportKind.hotspot => 'Hotspot',
    DisplayTransportKind.bluetooth => 'Bluetooth',
    DisplayTransportKind.relay => 'Relay',
  };
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
