import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/table.dart';
import '../repositories/table_repository.dart';

class UpdateTable implements UseCase<RestaurantTable, UpdateTableParams> {
  final TableRepository repository;

  UpdateTable(this.repository);

  @override
  Future<Either<Failure, RestaurantTable>> call(UpdateTableParams params) async {
    return await repository.updateTable(params.table);
  }
}

class UpdateTableParams {
  final RestaurantTable table;

  UpdateTableParams(this.table);
}
