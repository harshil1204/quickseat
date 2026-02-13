import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/reservation.dart';
import '../repositories/reservation_repository.dart';

class GetAllReservations implements UseCase<List<Reservation>, NoParams> {
  final ReservationRepository repository;

  GetAllReservations(this.repository);

  @override
  Future<Either<Failure, List<Reservation>>> call(NoParams params) async {
    return await repository.getAllReservations();
  }
}
