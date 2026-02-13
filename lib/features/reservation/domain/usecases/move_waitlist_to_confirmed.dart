import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/reservation.dart';
import '../repositories/reservation_repository.dart';

class MoveWaitlistToConfirmed implements UseCase<Reservation, MoveWaitlistToConfirmedParams> {
  final ReservationRepository repository;

  MoveWaitlistToConfirmed(this.repository);

  @override
  Future<Either<Failure, Reservation>> call(MoveWaitlistToConfirmedParams params) async {
    return await repository.moveWaitlistToConfirmed(
      params.reservationId,
      params.tableId,
      params.tableNumber,
    );
  }
}

class MoveWaitlistToConfirmedParams {
  final String reservationId;
  final String tableId;
  final int tableNumber;

  MoveWaitlistToConfirmedParams({
    required this.reservationId,
    required this.tableId,
    required this.tableNumber,
  });
}
