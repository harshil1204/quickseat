import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../reservation/data/datasources/reservation_remote_datasource.dart';
import '../../../reservation/domain/entities/reservation.dart';
import '../../../tables/data/datasources/table_remote_datasource.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final ReservationRemoteDataSource reservationDataSource;
  final TableRemoteDataSource tableDataSource;

  DashboardRepositoryImpl(this.reservationDataSource, this.tableDataSource);

  @override
  Future<Either<Failure, DashboardStats>> getDashboardStats() async {
    try {
      final allReservations = await reservationDataSource.getAllReservations();
      final confirmedReservations = allReservations
          .where((r) => r.status == ReservationStatus.confirmed)
          .toList();

      // Count waitlist reservations
      final waitlistCount = allReservations
          .where((r) => r.status == ReservationStatus.waitlist)
          .length;

      final now = DateTime.now();
      final today = DateTimeUtils.getStartOfDay(now);

      // Today's reservations
      final todayReservations = confirmedReservations
          .where((r) => DateTimeUtils.isSameDay(r.dateTime, today))
          .length;

      // Get total tables from Firestore
      final allTables = await tableDataSource.getAllTables();
      final totalTables = allTables.length;

      // Calculate available tables for today
      final todayOccupiedTables = confirmedReservations
          .where((r) => DateTimeUtils.isSameDay(r.dateTime, today))
          .length;
      final availableTables = totalTables - todayOccupiedTables;

      // Weekly reservations
      final weekDays = DateTimeUtils.getCurrentWeekDays();
      final Map<String, int> weeklyReservations = {};

      for (var day in weekDays) {
        final dayName = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day.weekday - 1];
        final count = confirmedReservations
            .where((r) => DateTimeUtils.isSameDay(r.dateTime, day))
            .length;
        weeklyReservations[dayName] = count;
      }

      final stats = DashboardStats(
        totalReservations: confirmedReservations.length,
        todayReservations: todayReservations,
        availableTables: availableTables,
        totalTables: totalTables,
        waitlistCount: waitlistCount,
        weeklyReservations: weeklyReservations,
      );

      return Right(stats);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
