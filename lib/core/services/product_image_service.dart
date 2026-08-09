import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:my_warung/features/product/domain/services/product_image_storage.dart';

class ProductImageService implements ProductImageStorage {
  ProductImageService({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  static const directoryName = 'product_images';

  final Uuid _uuid;

  Future<Directory>? _directory;

  Future<Directory> get _imagesDirectory {
    return _directory ??= _createImagesDirectory();
  }

  @override
  Future<String> persistDraft(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException(
        'File foto sementara tidak ditemukan.',
        sourcePath,
      );
    }
    final directory = await _imagesDirectory;
    final extension = _safeExtension(sourcePath);
    final filename = '${_uuid.v4()}$extension';
    await source.copy(path.join(directory.path, filename));
    return path.join(directoryName, filename);
  }

  Future<File?> resolve(String? relativePath) async {
    if (relativePath == null || !_isSafeRelativePath(relativePath)) return null;
    final root = await _imagesDirectory;
    final file = File(path.join(root.parent.path, relativePath));
    return await file.exists() ? file : null;
  }

  @override
  Future<void> delete(String relativePath) async {
    if (!_isSafeRelativePath(relativePath)) return;
    final root = await _imagesDirectory;
    final file = File(path.join(root.parent.path, relativePath));
    if (await file.exists()) await file.delete();
  }

  Future<Directory> stageImportImages(Map<String, Uint8List> images) async {
    final root = await _imagesDirectory;
    final staging = Directory(
      path.join(root.parent.path, '${directoryName}_staging_${_uuid.v4()}'),
    );
    await staging.create(recursive: true);
    for (final entry in images.entries) {
      final filename = path.basename(entry.key);
      if (filename.isEmpty || filename != entry.key) {
        throw FormatException('Nama file gambar backup tidak valid.');
      }
      await File(path.join(staging.path, filename)).writeAsBytes(entry.value);
    }
    return staging;
  }

  Future<ProductImageImportSwap> activateStagedImport(Directory staging) async {
    final current = await _imagesDirectory;
    final previous = Directory(
      path.join(current.parent.path, '${directoryName}_previous_${_uuid.v4()}'),
    );
    Directory? movedPrevious;
    try {
      if (await current.exists()) {
        movedPrevious = await current.rename(previous.path);
      }
      final active = await staging.rename(current.path);
      _directory = Future<Directory>.value(active);
      return ProductImageImportSwap(active, movedPrevious);
    } catch (_) {
      if (movedPrevious != null && !await current.exists()) {
        await movedPrevious.rename(current.path);
      }
      rethrow;
    }
  }

  Future<Directory> _createImagesDirectory() async {
    final base = await getApplicationDocumentsDirectory();
    return Directory(
      path.join(base.path, directoryName),
    ).create(recursive: true);
  }

  String _safeExtension(String sourcePath) {
    final extension = path.extension(sourcePath).toLowerCase();
    return <String>{'.jpg', '.jpeg', '.png', '.webp'}.contains(extension)
        ? extension
        : '.jpg';
  }

  bool _isSafeRelativePath(String value) {
    return path.isRelative(value) && path.dirname(value) == directoryName;
  }
}

class ProductImageImportSwap {
  ProductImageImportSwap(this._active, this._previous);

  final Directory _active;
  final Directory? _previous;

  Future<void> commit() async {
    if (_previous != null && await _previous.exists()) {
      await _previous.delete(recursive: true);
    }
  }

  Future<void> rollback() async {
    if (await _active.exists()) await _active.delete(recursive: true);
    if (_previous != null && await _previous.exists()) {
      await _previous.rename(_active.path);
    }
  }
}
