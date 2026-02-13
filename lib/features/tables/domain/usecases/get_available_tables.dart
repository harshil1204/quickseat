import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../reservation/domain/repositories/reservation_repository.dart';
import '../entities/table.dart';

class GetAvailableTables implements UseCase<List<RestaurantTable>, GetAvailableTablesParams> {
  final ReservationRepository repository;

  GetAvailableTables(this.repository);

  @override
  Future<Either<Failure, List<RestaurantTable>>> call(GetAvailableTablesParams params) async {
    return await repository.getAvailableTables(
      params.startTime,
      params.endTime,
      params.partySize,
      excludeReservationId: params.excludeReservationId,
    );
  }
}

class GetAvailableTablesParams {
  final DateTime startTime;
  final DateTime endTime;
  final int partySize;
  final String? excludeReservationId;

  GetAvailableTablesParams({
    required this.startTime,
    required this.endTime,
    required this.partySize,
    this.excludeReservationId,
  });
}
