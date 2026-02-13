import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int totalReservations;
  final int todayReservations;
  final int availableTables;
  final int totalTables;
  final int waitlistCount;
  final Map<String, int> weeklyReservations;

  const DashboardStats({
    required this.totalReservations,
    required this.todayReservations,
    required this.availableTables,
    this.totalTables = 0,
    required this.waitlistCount,
    required this.weeklyReservations,
  });

  @override
  List<Object> get props => [
        totalReservations,
        todayReservations,
        availableTables,
        totalTables,
        waitlistCount,
        weeklyReservations,
      ];
}
