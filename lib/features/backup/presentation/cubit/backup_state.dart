import 'package:equatable/equatable.dart';
import 'package:my_warung/features/backup/domain/entities/backup_metadata.dart';

enum BackupStatus { idle, working, success, failure }

class BackupState extends Equatable {
  const BackupState({
    this.status = BackupStatus.idle,
    this.lastBackup,
    this.message,
  });
  final BackupStatus status;
  final BackupMetadata? lastBackup;
  final String? message;

  bool get backupIsOverdue {
    final value = lastBackup;
    return value == null ||
        DateTime.now().toUtc().difference(value.exportedAt).inDays >= 7;
  }

  BackupState copyWith({
    BackupStatus? status,
    BackupMetadata? lastBackup,
    String? message,
    bool clearMessage = false,
  }) {
    return BackupState(
      status: status ?? this.status,
      lastBackup: lastBackup ?? this.lastBackup,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, lastBackup, message];
}
