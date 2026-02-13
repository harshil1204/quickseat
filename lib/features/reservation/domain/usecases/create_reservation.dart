import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/reservation.dart';
import '../repositories/reservation_repository.dart';

class CreateReservation implements UseCase<Reservation, CreateReservationParams> {
  final ReservationRepository repository;

  CreateReservation(this.repository);

  @override
  Future<Either<Failure, Reservation>> call(CreateReservationParams params) async {
    return await repository.createReservation(params.reservation);
  }
}

class CreateReservationParams {
  final Reservation reservation;

  CreateReservationParams(this.reservation);
}
