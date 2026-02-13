import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../tables/domain/entities/table.dart';
import '../entities/reservation.dart';

abstract class ReservationRepository {
  Future<Either<Failure, List<Reservation>>> getAllReservations();
  Future<Either<Failure, List<Reservation>>> getReservationsByDate(DateTime date);
  Future<Either<Failure, Reservation>> createReservation(Reservation reservation);
  Future<Either<Failure, void>> cancelReservation(String reservationId);
  Future<Either<Failure, Reservation>> updateReservation(Reservation reservation);
  Future<Either<Failure, bool>> checkAvailability(DateTime dateTime, int partySize);
  Future<Either<Failure, int>> getAvailableTable(DateTime dateTime, int partySize);
  Future<Either<Failure, List<RestaurantTable>>> getAvailableTables(DateTime startTime, DateTime endTime, int partySize, {String? excludeReservationId});
  Future<Either<Failure, List<Reservation>>> getWaitlistReservations();
  Future<Either<Failure, Reservation>> moveWaitlistToConfirmed(String reservationId, String tableId, int tableNumber);
  Stream<List<Reservation>> watchReservations();
}
