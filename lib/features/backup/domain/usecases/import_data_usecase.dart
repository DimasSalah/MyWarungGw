import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/core/services/backup_service.dart';

class ImportDataUsecase {
  ImportDataUsecase(this._service);
  final BackupService _service;

  Future<Either<Failure, void>> call(String path) async {
    try {
      await _service.importData(path);
      return const Right(null);
    } catch (error) {
      return Left(CacheFailure(error.toString()));
    }
  }
}
