import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../reservation/data/datasources/reservation_remote_datasource.dart';
import '../../../reservation/domain/entities/reservation.dart';
import '../../../tables/data/datasources/table_remote_datasource.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/usecases/get_dashboard_stats.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDashboardStats getDashboardStats;
  final ReservationRemoteDataSource reservationDataSource;
  final TableRemoteDataSource tableDataSource;

  DashboardBloc({
    required this.getDashboardStats,
    required this.reservationDataSource,
    required this.tableDataSource,
  }) : super(DashboardInitial()) {
    on<LoadDashboardEvent>(_onLoadDashboard);
    on<LoadFilteredDashboardEvent>(_onLoadFilteredDashboard);
  }

  Future<void> _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    final result = await getDashboardStats(NoParams());
    result.fold(
      (failure) => emit(DashboardError(failure.message)),
      (stats) => emit(DashboardLoaded(stats)),
    );
  }

  Future<void> _onLoadFilteredDashboard(
    LoadFilteredDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    // Keep the current state but emit loading for filtered data
    final currentState = state;
    if (currentState is DashboardLoaded) {
      emit(DashboardFilterLoading(currentState.stats));
    }

    try {
      // Get all reservations
      final allReservations = await reservationDataSource.getAllReservations();
      
      // Filter by selected date
      final filteredReservations = allReservations.where((r) {
        final reservationDate = DateTime(
          r.dateTime.year,
          r.dateTime.month,
          r.dateTime.day,
        );
        final filterDate = DateTime(
          event.selectedDate.year,
          event.selectedDate.month,
          event.selectedDate.day,
        );
        return reservationDate == filterDate;
      }).toList();

      // Count confirmed reservations
      final confirmedReservations = filteredReservations
          .where((r) => r.status == ReservationStatus.confirmed)
          .length;

      // Count waitlist
      final waitlistCount = filteredReservations
          .where((r) => r.status == ReservationStatus.waitlist)
          .length;

      // Get total tables
      final allTables = await tableDataSource.getAllTables();
      final totalTables = allTables.length;

      // Calculate available tables
      final occupiedTables = confirmedReservations;
      final availableTables = totalTables - occupiedTables;

      final baseStatsResult = await getDashboardStats(NoParams());
      
      baseStatsResult.fold(
        (failure) => emit(DashboardError(failure.message)),
        (baseStats) {
          final filteredStats = DashboardStats(
            totalReservations: confirmedReservations,
            todayReservations: baseStats.todayReservations,
            availableTables: availableTables,
            totalTables: totalTables,
            waitlistCount: waitlistCount,
            weeklyReservations: baseStats.weeklyReservations,
          );
          
          emit(DashboardFilteredLoaded(filteredStats, event.selectedDate));
        },
      );
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
