import 'package:dartz/dartz.dart';
import 'package:my_warung/core/errors/failures.dart';
import 'package:my_warung/features/debt/domain/entities/debtor.dart';
import 'package:my_warung/features/debt/domain/repositories/debt_repository.dart';

class AddDebtorUsecase {
  AddDebtorUsecase(this._repository);
  final DebtRepository _repository;

  Future<Either<Failure, Debtor>> call(String name) {
    if (name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Nama pelanggan tidak boleh kosong.')),
      );
    }
    return _repository.addDebtor(
      Debtor(name: name.trim(), createdAt: DateTime.now().toUtc()),
    );
  }
}
