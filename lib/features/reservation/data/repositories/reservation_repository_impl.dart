import 'package:dartz/dartz.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../tables/domain/entities/table.dart';
import '../../../tables/data/datasources/table_remote_datasource.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../datasources/reservation_remote_datasource.dart';
import '../models/reservation_model.dart';

class ReservationRepositoryImpl implements ReservationRepository {
  final ReservationRemoteDataSource remoteDataSource;
  final TableRemoteDataSource tableDataSource;

  ReservationRepositoryImpl(this.remoteDataSource, this.tableDataSource);

  @override
  Future<Either<Failure, List<Reservation>>> getAllReservations() async {
    try {
      final reservations = await remoteDataSource.getAllReservations();
      return Right(reservations);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Reservation>>> getReservationsByDate(DateTime date) async {
    try {
      final reservations = await remoteDataSource.getReservationsByDate(date);
      return Right(reservations);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Reservation>> createReservation(Reservation reservation) async {
    try {
      final model = ReservationModel.fromEntity(reservation);
      final created = await remoteDataSource.createReservation(model);
      return Right(created);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> cancelReservation(String reservationId) async {
    try {
      await remoteDataSource.cancelReservation(reservationId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Reservation>> updateReservation(Reservation reservation) async {
    try {
      final model = ReservationModel.fromEntity(reservation);
      final updated = await remoteDataSource.updateReservation(model);
      return Right(updated);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> checkAvailability(DateTime dateTime, int partySize) async {
    try {
      // Get total active tables from database
      final allTables = await tableDataSource.getAllTables();
      final activeTables = allTables.where((t) => t.isActive).toList();
      final totalTables = activeTables.length;

      if (totalTables == 0) {
        return Left(ValidationFailure('No tables available in the system'));
      }

      final reservations = await remoteDataSource.getReservationsByDate(dateTime);
      
      // Filter confirmed reservations only (not waitlist)
      final confirmedReservations = reservations
          .where((r) => r.status == ReservationStatus.confirmed)
          .toList();

      // Check for overlapping reservations
      final reservationEndTime = dateTime.add(
        const Duration(hours: AppConstants.reservationDurationHours),
      );

      // Count occupied tables at this time
      int occupiedTables = 0;
      for (var reservation in confirmedReservations) {
        final existingEndTime = reservation.dateTime.add(
          const Duration(hours: AppConstants.reservationDurationHours),
        );

        if (dateTime.isBefore(existingEndTime) && 
            reservationEndTime.isAfter(reservation.dateTime)) {
          occupiedTables++;
        }
      }

      return Right(occupiedTables < totalTables);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getAvailableTable(DateTime dateTime, int partySize) async {
    try {
      // Get all active tables from database
      final allTables = await tableDataSource.getAllTables();
      final activeTables = allTables.where((t) => t.isActive).toList();
      
      if (activeTables.isEmpty) {
        return Left(ValidationFailure('No tables available in the system'));
      }

      // Filter tables by capacity
      final suitableTables = activeTables.where((t) => t.capacity >= partySize).toList();
      
      if (suitableTables.isEmpty) {
        return Left(ValidationFailure('No tables available with capacity for $partySize guests'));
      }

      final reservations = await remoteDataSource.getReservationsByDate(dateTime);
      
      final confirmedReservations = reservations
          .where((r) => r.status == ReservationStatus.confirmed)
          .toList();

      final reservationEndTime = dateTime.add(
        const Duration(hours: AppConstants.reservationDurationHours),
      );

      // Get occupied table numbers
      Set<int> occupiedTables = {};
      for (var reservation in confirmedReservations) {
        final existingEndTime = reservation.dateTime.add(
          const Duration(hours: AppConstants.reservationDurationHours),
        );

        if (dateTime.isBefore(existingEndTime) && 
            reservationEndTime.isAfter(reservation.dateTime)) {
          occupiedTables.add(reservation.tableNumber);
        }
      }

      // Find first available suitable table
      for (var table in suitableTables) {
        if (!occupiedTables.contains(table.tableNumber)) {
          return Right(table.tableNumber);
        }
      }

      return Left(ValidationFailure('No tables available'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<RestaurantTable>>> getAvailableTables(
    DateTime startTime, 
    DateTime endTime, 
    int partySize, {
    String? excludeReservationId,
  }) async {
    try {
      // Get all active tables
      final allTables = await tableDataSource.getAllTables();
      final activeTables = allTables.where((t) => t.isActive).toList();

      // Filter tables by capacity
      final suitableTables = activeTables.where((t) => t.capacity >= partySize).toList();

      if (suitableTables.isEmpty) {
        return Left(ValidationFailure('No tables available with capacity for $partySize guests'));
      }

      // Get reservations for the date
      final reservations = await remoteDataSource.getReservationsByDate(startTime);
      final confirmedReservations = reservations
          .where((r) => r.status == ReservationStatus.confirmed)
          .where((r) => r.id != excludeReservationId) // Exclude current reservation when editing
          .toList();

      // Filter out occupied tables
      List<RestaurantTable> availableTables = [];
      for (var table in suitableTables) {
        bool isOccupied = false;
        
        for (var reservation in confirmedReservations) {
          // Check if this table is occupied during the requested time
          if (reservation.tableNumber == table.tableNumber) {
            // Check time overlap
            if (startTime.isBefore(reservation.endDateTime) && 
                endTime.isAfter(reservation.startDateTime)) {
              isOccupied = true;
              break;
            }
          }
        }
        
        if (!isOccupied) {
          availableTables.add(table);
        }
      }

      // Sort by capacity (smallest first for best fit)
      availableTables.sort((a, b) => a.capacity.compareTo(b.capacity));

      return Right(availableTables);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<Reservation>> watchReservations() {
    return remoteDataSource.watchReservations();
  }

  @override
  Future<Either<Failure, List<Reservation>>> getWaitlistReservations() async {
    try {
      final reservations = await remoteDataSource.getAllReservations();
      final waitlistReservations = reservations
          .where((r) => r.status == ReservationStatus.waitlist)
          .toList();
      
      // Sort by creation date (oldest first)
      waitlistReservations.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      
      return Right(waitlistReservations);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Reservation>> moveWaitlistToConfirmed(
    String reservationId, 
    String tableId, 
    int tableNumber,
  ) async {
    try {
      // Get the reservation
      final allReservations = await remoteDataSource.getAllReservations();
      final reservation = allReservations.firstWhere(
        (r) => r.id == reservationId,
        orElse: () => throw Exception('Reservation not found'),
      );

      if (reservation.status != ReservationStatus.waitlist) {
        return Left(ValidationFailure('Reservation is not on waitlist'));
      }

      // Check if the table is available for this time slot
      final availableTables = await getAvailableTables(
        reservation.startDateTime,
        reservation.endDateTime,
        reservation.partySize,
      );

      final isTableAvailable = availableTables.fold(
        (failure) => false,
        (tables) => tables.any((t) => t.id == tableId && t.tableNumber == tableNumber),
      );

      if (!isTableAvailable) {
        return Left(ValidationFailure('Selected table is not available for this time slot'));
      }

      // Update reservation to confirmed with table assignment
      final updatedReservation = Reservation(
        id: reservation.id,
        firstName: reservation.firstName,
        lastName: reservation.lastName,
        phoneNumber: reservation.phoneNumber,
        dateTime: reservation.dateTime,
        partySize: reservation.partySize,
        tableId: tableId,
        tableNumber: tableNumber,
        status: ReservationStatus.confirmed,
        specialRequests: reservation.specialRequests,
        createdBy: reservation.createdBy,
        createdAt: reservation.createdAt,
        startDateTime: reservation.startDateTime,
        endDateTime: reservation.endDateTime,
      );

      final model = ReservationModel.fromEntity(updatedReservation);
      final updated = await remoteDataSource.updateReservation(model);
      
      return Right(updated);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
