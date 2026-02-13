part of 'dashboard_bloc.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object> get props => [];
}

class LoadDashboardEvent extends DashboardEvent {}

class LoadFilteredDashboardEvent extends DashboardEvent {
  final DateTime selectedDate;

  const LoadFilteredDashboardEvent(this.selectedDate);

  @override
  List<Object> get props => [selectedDate];
}
