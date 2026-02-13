import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/table.dart';
import '../../domain/usecases/create_table.dart';
import '../../domain/usecases/delete_table.dart';
import '../../domain/usecases/get_all_tables.dart';
import '../../domain/usecases/get_available_tables.dart';
import '../../domain/usecases/update_table.dart';

part 'table_event.dart';
part 'table_state.dart';

class TableBloc extends Bloc<TableEvent, TableState> {
  final GetAllTables getAllTables;
  final CreateTable createTable;
  final UpdateTable updateTable;
  final DeleteTable deleteTable;
  final GetAvailableTables getAvailableTables;

  TableBloc({
    required this.getAllTables,
    required this.createTable,
    required this.updateTable,
    required this.deleteTable,
    required this.getAvailableTables,
  }) : super(TableInitial()) {
    on<LoadTablesEvent>(_onLoadTables);
    on<CreateTableEvent>(_onCreateTable);
    on<UpdateTableEvent>(_onUpdateTable);
    on<DeleteTableEvent>(_onDeleteTable);
    on<LoadAvailableTablesEvent>(_onLoadAvailableTables);
  }

  Future<void> _onLoadTables(
    LoadTablesEvent event,
    Emitter<TableState> emit,
  ) async {
    emit(TableLoading());
    final result = await getAllTables(NoParams());
    result.fold(
      (failure) => emit(TableError(failure.message)),
      (tables) => emit(TablesLoaded(tables)),
    );
  }

  Future<void> _onCreateTable(
    CreateTableEvent event,
    Emitter<TableState> emit,
  ) async {
    emit(TableLoading());
    final result = await createTable(CreateTableParams(event.table));
    result.fold(
      (failure) => emit(TableError(failure.message)),
      (table) => emit(TableCreated(table)),
    );
  }

  Future<void> _onUpdateTable(
    UpdateTableEvent event,
    Emitter<TableState> emit,
  ) async {
    emit(TableLoading());
    final result = await updateTable(UpdateTableParams(event.table));
    result.fold(
      (failure) => emit(TableError(failure.message)),
      (table) => emit(TableUpdated(table)),
    );
  }

  Future<void> _onDeleteTable(
    DeleteTableEvent event,
    Emitter<TableState> emit,
  ) async {
    emit(TableLoading());
    final result = await deleteTable(DeleteTableParams(event.tableId));
    result.fold(
      (failure) => emit(TableError(failure.message)),
      (_) => emit(TableDeleted()),
    );
  }

  Future<void> _onLoadAvailableTables(
    LoadAvailableTablesEvent event,
    Emitter<TableState> emit,
  ) async {
    emit(TableLoading());
    final result = await getAvailableTables(
      GetAvailableTablesParams(
        startTime: event.startTime,
        endTime: event.endTime,
        partySize: event.partySize,
        excludeReservationId: event.excludeReservationId,
      ),
    );
    result.fold(
      (failure) => emit(TableError(failure.message)),
      (tables) => emit(AvailableTablesLoaded(tables)),
    );
  }
}
