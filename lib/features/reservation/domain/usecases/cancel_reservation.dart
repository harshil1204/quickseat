import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/reservation_repository.dart';

class CancelReservation implements UseCase<void, CancelReservationParams> {
  final ReservationRepository repository;

  CancelReservation(this.repository);

  @override
  Future<Either<Failure, void>> call(CancelReservationParams params) async {
    return await repository.cancelReservation(params.reservationId);
  }
}

class CancelReservationParams {
  final String reservationId;

  CancelReservationParams(this.reservationId);
}
