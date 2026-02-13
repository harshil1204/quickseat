import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/table.dart';

abstract class TableRepository {
  Future<Either<Failure, List<RestaurantTable>>> getAllTables();
  Future<Either<Failure, RestaurantTable>> createTable(RestaurantTable table);
  Future<Either<Failure, RestaurantTable>> updateTable(RestaurantTable table);
  Future<Either<Failure, void>> deleteTable(String tableId);
  Stream<List<RestaurantTable>> watchTables();
}
