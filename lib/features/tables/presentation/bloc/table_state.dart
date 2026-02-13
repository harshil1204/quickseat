part of 'table_bloc.dart';

abstract class TableState extends Equatable {
  const TableState();

  @override
  List<Object> get props => [];
}

class TableInitial extends TableState {}

class TableLoading extends TableState {}

class TablesLoaded extends TableState {
  final List<RestaurantTable> tables;

  const TablesLoaded(this.tables);

  @override
  List<Object> get props => [tables];
}

class TableCreated extends TableState {
  final RestaurantTable table;

  const TableCreated(this.table);

  @override
  List<Object> get props => [table];
}

class TableUpdated extends TableState {
  final RestaurantTable table;

  const TableUpdated(this.table);

  @override
  List<Object> get props => [table];
}

class TableDeleted extends TableState {}

class TableError extends TableState {
  final String message;

  const TableError(this.message);

  @override
  List<Object> get props => [message];
}

class AvailableTablesLoaded extends TableState {
  final List<RestaurantTable> tables;

  const AvailableTablesLoaded(this.tables);

  @override
  List<Object> get props => [tables];
}
