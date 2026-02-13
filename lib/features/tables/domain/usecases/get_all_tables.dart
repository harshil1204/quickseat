import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/table.dart';
import '../repositories/table_repository.dart';

class GetAllTables implements UseCase<List<RestaurantTable>, NoParams> {
  final TableRepository repository;

  GetAllTables(this.repository);

  @override
  Future<Either<Failure, List<RestaurantTable>>> call(NoParams params) async {
    return await repository.getAllTables();
  }
}
