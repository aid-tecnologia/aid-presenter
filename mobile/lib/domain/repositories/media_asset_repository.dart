import '../entities/media_asset.dart';

/// Contrato de persistência da biblioteca de arquivos.
abstract interface class MediaAssetRepository {
  Stream<List<MediaAsset>> watchAll();

  Future<List<MediaAsset>> getAll();

  Future<MediaAsset?> getById(String id);

  Future<void> insert(MediaAsset asset);

  Future<void> rename(String id, String name);

  Future<void> delete(String id);
}
