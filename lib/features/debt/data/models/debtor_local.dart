import 'package:isar_community/isar.dart';

part 'debtor_local.g.dart';

@collection
class DebtorLocal {
  Id id = Isar.autoIncrement;

  @Index(caseSensitive: false)
  late String name;

  late DateTime createdAt;
  double cachedTotalDebt = 0;
}
