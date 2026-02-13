import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/table.dart';
import '../repositories/table_repository.dart';

class CreateTable implements UseCase<RestaurantTable, CreateTableParams> {
  final TableRepository repository;

  CreateTable(this.repository);

  @override
  Future<Either<Failure, RestaurantTable>> call(CreateTableParams params) async {
    return await repository.createTable(params.table);
  }
}

class CreateTableParams {
  final RestaurantTable table;

  CreateTableParams(this.table);
}
