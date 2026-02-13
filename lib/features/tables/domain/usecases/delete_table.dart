import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/table_repository.dart';

class DeleteTable implements UseCase<void, DeleteTableParams> {
  final TableRepository repository;

  DeleteTable(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteTableParams params) async {
    return await repository.deleteTable(params.tableId);
  }
}

class DeleteTableParams {
  final String tableId;

  DeleteTableParams(this.tableId);
}
