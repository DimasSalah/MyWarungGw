import 'package:equatable/equatable.dart';

class BackupMetadata extends Equatable {
  const BackupMetadata({required this.exportedAt, required this.filePath});
  final DateTime exportedAt;
  final String filePath;

  @override
  List<Object> get props => [exportedAt, filePath];
}
