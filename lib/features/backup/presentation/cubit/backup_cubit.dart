import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_warung/features/backup/domain/usecases/export_data_usecase.dart';
import 'package:my_warung/features/backup/domain/usecases/get_last_backup_usecase.dart';
import 'package:my_warung/features/backup/domain/usecases/import_data_usecase.dart';
import 'package:my_warung/features/backup/presentation/cubit/backup_state.dart';

class BackupCubit extends Cubit<BackupState> {
  BackupCubit({
    required this._exportUsecase,
    required this._importUsecase,
    required this._getLastBackupUsecase,
  }) : super(const BackupState());

  final ExportDataUsecase _exportUsecase;
  final ImportDataUsecase _importUsecase;
  final GetLastBackupUsecase _getLastBackupUsecase;

  Future<void> load() async {
    final result = await _getLastBackupUsecase();
    result.fold(
      (failure) => emit(
        state.copyWith(status: BackupStatus.failure, message: failure.message),
      ),
      (metadata) => emit(
        state.copyWith(
          lastBackup: metadata,
          status: BackupStatus.idle,
          clearMessage: true,
        ),
      ),
    );
  }

  Future<void> exportData() async {
    emit(state.copyWith(status: BackupStatus.working, clearMessage: true));
    final result = await _exportUsecase();
    result.fold(
      (failure) => emit(
        state.copyWith(status: BackupStatus.failure, message: failure.message),
      ),
      (metadata) => emit(
        state.copyWith(
          status: BackupStatus.success,
          lastBackup: metadata,
          message: metadata.filePath,
        ),
      ),
    );
  }

  Future<void> importData(String path) async {
    emit(state.copyWith(status: BackupStatus.working, clearMessage: true));
    final result = await _importUsecase(path);
    result.fold(
      (failure) => emit(
        state.copyWith(status: BackupStatus.failure, message: failure.message),
      ),
      (_) => emit(
        state.copyWith(
          status: BackupStatus.success,
          message: 'Data berhasil dipulihkan.',
        ),
      ),
    );
  }
}
