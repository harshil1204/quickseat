import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/reservation_repository.dart';

class CheckAvailability implements UseCase<bool, CheckAvailabilityParams> {
  final ReservationRepository repository;

  CheckAvailability(this.repository);

  @override
  Future<Either<Failure, bool>> call(CheckAvailabilityParams params) async {
    return await repository.checkAvailability(params.dateTime, params.partySize);
  }
}

class CheckAvailabilityParams {
  final DateTime dateTime;
  final int partySize;

  CheckAvailabilityParams(this.dateTime, this.partySize);
}
