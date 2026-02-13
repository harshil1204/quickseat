part of 'table_bloc.dart';

abstract class TableEvent extends Equatable {
  const TableEvent();

  @override
  List<Object> get props => [];
}

class LoadTablesEvent extends TableEvent {}

class CreateTableEvent extends TableEvent {
  final RestaurantTable table;

  const CreateTableEvent(this.table);

  @override
  List<Object> get props => [table];
}

class UpdateTableEvent extends TableEvent {
  final RestaurantTable table;

  const UpdateTableEvent(this.table);

  @override
  List<Object> get props => [table];
}

class DeleteTableEvent extends TableEvent {
  final String tableId;

  const DeleteTableEvent(this.tableId);

  @override
  List<Object> get props => [tableId];
}

class LoadAvailableTablesEvent extends TableEvent {
  final DateTime startTime;
  final DateTime endTime;
  final int partySize;
  final String? excludeReservationId;

  const LoadAvailableTablesEvent({
    required this.startTime,
    required this.endTime,
    required this.partySize,
    this.excludeReservationId,
  });

  @override
  List<Object> get props => [startTime, endTime, partySize];
}
