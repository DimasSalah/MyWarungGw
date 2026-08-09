import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/core/services/backup_service.dart';
import 'package:my_warung/features/backup/domain/entities/backup_metadata.dart';

class GetLastBackupUsecase {
  GetLastBackupUsecase(this._service);
  final BackupService _service;

  Future<Either<Failure, BackupMetadata?>> call() async {
    try {
      return Right(await _service.lastBackup());
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }
}
