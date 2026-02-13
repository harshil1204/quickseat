part of 'dashboard_bloc.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardStats stats;

  const DashboardLoaded(this.stats);

  @override
  List<Object> get props => [stats];
}

class DashboardFilterLoading extends DashboardState {
  final DashboardStats baseStats;

  const DashboardFilterLoading(this.baseStats);

  @override
  List<Object> get props => [baseStats];
}

class DashboardFilteredLoaded extends DashboardState {
  final DashboardStats stats;
  final DateTime selectedDate;

  const DashboardFilteredLoaded(this.stats, this.selectedDate);

  @override
  List<Object> get props => [stats, selectedDate];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object> get props => [message];
}
