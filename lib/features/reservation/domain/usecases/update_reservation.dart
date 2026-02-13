import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/reservation.dart';
import '../repositories/reservation_repository.dart';

class UpdateReservation implements UseCase<Reservation, UpdateReservationParams> {
  final ReservationRepository repository;

  UpdateReservation(this.repository);

  @override
  Future<Either<Failure, Reservation>> call(UpdateReservationParams params) async {
    return await repository.updateReservation(params.reservation);
  }
}

class UpdateReservationParams {
  final Reservation reservation;

  UpdateReservationParams(this.reservation);
}
