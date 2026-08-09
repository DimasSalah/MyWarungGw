import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

class IsarService {
  Isar? _instance;
  Future<Isar>? _opening;

  bool get isOpen => _instance != null;

  Future<Isar> open(List<CollectionSchema<dynamic>> schemas) {
    final instance = _instance;
    if (instance != null) return Future<Isar>.value(instance);

    if (schemas.isEmpty) {
      throw ArgumentError.value(
        schemas,
        'schemas',
        'Isar requires at least one collection schema.',
      );
    }

    return _opening ??= _open(schemas);
  }

  Future<Isar> _open(List<CollectionSchema<dynamic>> schemas) async {
    final directory = await getApplicationDocumentsDirectory();
    final isar = await Isar.open(schemas, directory: directory.path);
    _instance = isar;
    return isar;
  }
}
