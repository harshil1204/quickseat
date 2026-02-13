import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/table.dart';
import '../../domain/repositories/table_repository.dart';
import '../datasources/table_remote_datasource.dart';
import '../models/table_model.dart';

class TableRepositoryImpl implements TableRepository {
  final TableRemoteDataSource remoteDataSource;

  TableRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<RestaurantTable>>> getAllTables() async {
    try {
      final tables = await remoteDataSource.getAllTables();
      return Right(tables);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, RestaurantTable>> createTable(RestaurantTable table) async {
    try {
      final model = RestaurantTableModel.fromEntity(table);
      final created = await remoteDataSource.createTable(model);
      return Right(created);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, RestaurantTable>> updateTable(RestaurantTable table) async {
    try {
      final model = RestaurantTableModel.fromEntity(table);
      final updated = await remoteDataSource.updateTable(model);
      return Right(updated);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTable(String tableId) async {
    try {
      await remoteDataSource.deleteTable(tableId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<RestaurantTable>> watchTables() {
    return remoteDataSource.watchTables();
  }
}
