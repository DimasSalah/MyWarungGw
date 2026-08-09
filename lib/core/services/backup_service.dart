import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:isar_community/isar.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:my_warung/core/services/product_image_service.dart';
import 'package:my_warung/features/backup/domain/entities/backup_metadata.dart';
import 'package:my_warung/features/debt/data/models/debt_transaction_local.dart';
import 'package:my_warung/features/debt/data/models/debtor_local.dart';
import 'package:my_warung/features/debt/domain/entities/debt_transaction.dart';
import 'package:my_warung/features/product/data/models/product_local.dart';

class BackupService {
  BackupService(this._isar, this._imageService);

  static const _formatVersion = 1;
  static const _statusFileName = 'backup_status.json';

  final Isar _isar;
  final ProductImageService _imageService;

  Future<BackupMetadata> exportData() async {
    final products = await _isar.productLocals.where().findAll();
    final debtors = await _isar.debtorLocals.where().findAll();
    final transactions = await _isar.debtTransactionLocals.where().findAll();
    final exportedAt = DateTime.now().toUtc();
    final archive = Archive();
    final imageManifest = <Map<String, String>>[];

    for (final product in products) {
      final relativePath = product.imagePath;
      if (relativePath == null) continue;
      final image = await _imageService.resolve(relativePath);
      if (image == null) {
        throw StateError('Foto untuk produk ${product.name} tidak ditemukan.');
      }
      final filename = path.basename(relativePath);
      final archivePath = 'images/$filename';
      archive.add(ArchiveFile.bytes(archivePath, await image.readAsBytes()));
      imageManifest.add({
        'relativePath': relativePath,
        'archivePath': archivePath,
      });
    }

    final data = <String, Object?>{
      'products': products.map(_productToJson).toList(),
      'debtors': debtors.map(_debtorToJson).toList(),
      'transactions': transactions.map(_transactionToJson).toList(),
    };
    final manifest = <String, Object?>{
      'formatVersion': _formatVersion,
      'exportedAt': exportedAt.toIso8601String(),
      'images': imageManifest,
    };
    archive
      ..add(ArchiveFile.string('manifest.json', jsonEncode(manifest)))
      ..add(ArchiveFile.string('data.json', jsonEncode(data)));

    final base = await getApplicationDocumentsDirectory();
    final filename =
        'toko_sembako_backup_${exportedAt.millisecondsSinceEpoch}.zip';
    final output = File(path.join(base.path, filename));
    await output.writeAsBytes(ZipEncoder().encodeBytes(archive), flush: true);
    await _writeBackupStatus(
      BackupMetadata(exportedAt: exportedAt, filePath: output.path),
    );
    return BackupMetadata(exportedAt: exportedAt, filePath: output.path);
  }

  Future<void> importData(String filePath) async {
    final archiveFile = File(filePath);
    if (!await archiveFile.exists()) {
      throw const FormatException('File backup tidak ditemukan.');
    }
    final parsed = await _parseArchive(await archiveFile.readAsBytes());
    final staging = await _imageService.stageImportImages(parsed.images);
    ProductImageImportSwap? swap;
    try {
      swap = await _imageService.activateStagedImport(staging);
      await _isar.writeTxn(() async {
        await _isar.productLocals.clear();
        await _isar.debtTransactionLocals.clear();
        await _isar.debtorLocals.clear();
        await _isar.productLocals.putAll(parsed.products);
        await _isar.debtorLocals.putAll(parsed.debtors);
        await _isar.debtTransactionLocals.putAll(parsed.transactions);
      });
      await swap.commit();
    } catch (_) {
      if (swap != null) {
        await swap.rollback();
      } else if (await staging.exists()) {
        await staging.delete(recursive: true);
      }
      rethrow;
    }
  }

  Future<BackupMetadata?> lastBackup() async {
    final base = await getApplicationDocumentsDirectory();
    final file = File(path.join(base.path, _statusFileName));
    if (!await file.exists()) return null;
    try {
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return BackupMetadata(
        exportedAt: DateTime.parse(data['exportedAt'] as String).toUtc(),
        filePath: data['filePath'] as String,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeBackupStatus(BackupMetadata metadata) async {
    final base = await getApplicationDocumentsDirectory();
    await File(path.join(base.path, _statusFileName)).writeAsString(
      jsonEncode({
        'exportedAt': metadata.exportedAt.toIso8601String(),
        'filePath': metadata.filePath,
      }),
    );
  }

  Future<_BackupPayload> _parseArchive(Uint8List bytes) async {
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final manifestFile = archive.find('manifest.json');
    final dataFile = archive.find('data.json');
    if (manifestFile == null || dataFile == null) {
      throw const FormatException(
        'Archive bukan backup Toko Sembako yang valid.',
      );
    }
    final manifest = _jsonMap(manifestFile.readBytes());
    if (manifest['formatVersion'] != _formatVersion) {
      throw const FormatException('Versi format backup tidak didukung.');
    }
    final data = _jsonMap(dataFile.readBytes());
    final images = <String, Uint8List>{};
    final imageEntries =
        (manifest['images'] as List<dynamic>? ?? const <dynamic>[]);
    for (final rawEntry in imageEntries) {
      final entry = Map<String, dynamic>.from(rawEntry as Map);
      final relativePath = entry['relativePath'] as String?;
      final archivePath = entry['archivePath'] as String?;
      if (!_isSafeImagePath(relativePath) ||
          archivePath == null ||
          archivePath != 'images/${path.basename(relativePath!)}') {
        throw const FormatException('Referensi foto backup tidak valid.');
      }
      final imageFile = archive.find(archivePath);
      final imageBytes = imageFile?.readBytes();
      if (imageBytes == null) {
        throw FormatException('Foto $archivePath tidak ditemukan pada backup.');
      }
      images[path.basename(relativePath)] = imageBytes;
    }
    final products = (data['products'] as List<dynamic>? ?? const <dynamic>[])
        .map((item) => _productFromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    for (final product in products) {
      if (product.imagePath != null &&
          (!_isSafeImagePath(product.imagePath) ||
              !images.containsKey(path.basename(product.imagePath!)))) {
        throw const FormatException(
          'Data produk merujuk ke foto yang tidak tersedia.',
        );
      }
    }
    final debtors = (data['debtors'] as List<dynamic>? ?? const <dynamic>[])
        .map((item) => _debtorFromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
    final transactions =
        (data['transactions'] as List<dynamic>? ?? const <dynamic>[])
            .map(
              (item) =>
                  _transactionFromJson(Map<String, dynamic>.from(item as Map)),
            )
            .toList();
    final debtorIds = debtors.map((item) => item.id).toSet();
    if (transactions.any((item) => !debtorIds.contains(item.debtorId))) {
      throw const FormatException(
        'Transaksi merujuk ke pelanggan yang tidak ada.',
      );
    }
    for (final debtor in debtors) {
      debtor.cachedTotalDebt = transactions
          .where((item) => item.debtorId == debtor.id)
          .fold<double>(
            0,
            (total, item) => item.type == DebtTransactionType.debt
                ? total + item.amount
                : total - item.amount,
          );
    }
    return _BackupPayload(
      products: products,
      debtors: debtors,
      transactions: transactions,
      images: images,
    );
  }

  Map<String, dynamic> _jsonMap(List<int>? bytes) {
    if (bytes == null) {
      throw const FormatException('Isi backup tidak dapat dibaca.');
    }
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map) {
      throw const FormatException('Struktur backup tidak valid.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  bool _isSafeImagePath(String? value) {
    return value != null &&
        path.isRelative(value) &&
        path.dirname(value) == ProductImageService.directoryName;
  }

  Map<String, Object?> _productToJson(ProductLocal item) => {
    'id': item.id,
    'barcode': item.barcode,
    'imagePath': item.imagePath,
    'name': item.name,
    'category': item.category,
    'unitPrices': item.unitPrices
        .map(
          (unit) => {
            'label': unit.label,
            'price': unit.price,
            'sortOrder': unit.sortOrder,
          },
        )
        .toList(),
    'createdAt': item.createdAt.toUtc().toIso8601String(),
    'updatedAt': item.updatedAt.toUtc().toIso8601String(),
  };

  ProductLocal _productFromJson(Map<String, dynamic> json) => ProductLocal()
    ..id = _int(json['id'])
    ..barcode = json['barcode'] as String?
    ..imagePath = json['imagePath'] as String?
    ..name = _string(json['name'], 'name')
    ..category = _string(json['category'], 'category')
    ..unitPrices = (json['unitPrices'] as List<dynamic>? ?? const <dynamic>[])
        .map((raw) {
          final unit = Map<String, dynamic>.from(raw as Map);
          return ProductUnitPriceLocal()
            ..label = _string(unit['label'], 'unitPrices.label')
            ..price = _double(unit['price'])
            ..sortOrder = _int(unit['sortOrder']);
        })
        .toList()
    ..createdAt = _date(json['createdAt'])
    ..updatedAt = _date(json['updatedAt']);

  Map<String, Object?> _debtorToJson(DebtorLocal item) => {
    'id': item.id,
    'name': item.name,
    'createdAt': item.createdAt.toUtc().toIso8601String(),
    'cachedTotalDebt': item.cachedTotalDebt,
  };

  DebtorLocal _debtorFromJson(Map<String, dynamic> json) => DebtorLocal()
    ..id = _int(json['id'])
    ..name = _string(json['name'], 'name')
    ..createdAt = _date(json['createdAt'])
    ..cachedTotalDebt = _double(json['cachedTotalDebt']);

  Map<String, Object?> _transactionToJson(DebtTransactionLocal item) => {
    'id': item.id,
    'debtorId': item.debtorId,
    'type': item.type.name,
    'amount': item.amount,
    'note': item.note,
    'date': item.date.toUtc().toIso8601String(),
  };

  DebtTransactionLocal _transactionFromJson(Map<String, dynamic> json) =>
      DebtTransactionLocal()
        ..id = _int(json['id'])
        ..debtorId = _int(json['debtorId'])
        ..type = DebtTransactionType.values.byName(
          _string(json['type'], 'type'),
        )
        ..amount = _double(json['amount'])
        ..note = json['note'] as String?
        ..date = _date(json['date']);

  int _int(Object? value) {
    if (value is num) return value.toInt();
    throw const FormatException('Angka pada backup tidak valid.');
  }

  double _double(Object? value) {
    if (value is num) return value.toDouble();
    throw const FormatException('Nominal pada backup tidak valid.');
  }

  String _string(Object? value, String field) {
    if (value is String && value.trim().isNotEmpty) return value;
    throw FormatException('Field $field pada backup tidak valid.');
  }

  DateTime _date(Object? value) {
    if (value is String) return DateTime.parse(value).toUtc();
    throw const FormatException('Tanggal pada backup tidak valid.');
  }
}

class _BackupPayload {
  const _BackupPayload({
    required this.products,
    required this.debtors,
    required this.transactions,
    required this.images,
  });
  final List<ProductLocal> products;
  final List<DebtorLocal> debtors;
  final List<DebtTransactionLocal> transactions;
  final Map<String, Uint8List> images;
}
