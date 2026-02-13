import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../tables/data/datasources/table_remote_datasource.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/usecases/cancel_reservation.dart';
import '../../domain/usecases/check_availability.dart';
import '../../domain/usecases/create_reservation.dart';
import '../../domain/usecases/get_all_reservations.dart';
import '../../domain/usecases/get_waitlist_reservations.dart';
import '../../domain/usecases/move_waitlist_to_confirmed.dart';
import '../../domain/usecases/update_reservation.dart';

part 'reservation_event.dart';
part 'reservation_state.dart';

class ReservationBloc extends Bloc<ReservationEvent, ReservationState> {
  final GetAllReservations getAllReservations;
  final CreateReservation createReservation;
  final CancelReservation cancelReservation;
  final UpdateReservation updateReservation;
  final CheckAvailability checkAvailability;
  final GetWaitlistReservations getWaitlistReservations;
  final MoveWaitlistToConfirmed moveWaitlistToConfirmed;
  final TableRemoteDataSource tableDataSource;

  ReservationBloc({
    required this.getAllReservations,
    required this.createReservation,
    required this.cancelReservation,
    required this.updateReservation,
    required this.checkAvailability,
    required this.getWaitlistReservations,
    required this.moveWaitlistToConfirmed,
    required this.tableDataSource,
  }) : super(ReservationInitial()) {
    on<LoadReservationsEvent>(_onLoadReservations);
    on<CreateReservationEvent>(_onCreateReservation);
    on<CancelReservationEvent>(_onCancelReservation);
    on<UpdateReservationEvent>(_onUpdateReservation);
    on<UpdateReservationStatusEvent>(_onUpdateReservationStatus);
    on<CheckAvailabilityEvent>(_onCheckAvailability);
    on<LoadWaitlistReservationsEvent>(_onLoadWaitlistReservations);
    on<MoveWaitlistToConfirmedEvent>(_onMoveWaitlistToConfirmed);
    on<CheckTableAvailabilityEvent>(_onCheckTableAvailability);
  }

  Future<void> _onLoadReservations(
    LoadReservationsEvent event,
    Emitter<ReservationState> emit,
  ) async {
    emit(ReservationLoading());
    final result = await getAllReservations(NoParams());
    result.fold(
      (failure) => emit(ReservationError(failure.message)),
      (reservations) {
        // Return all reservations, let the UI handle filtering
        final sortedReservations = reservations.toList()
          ..sort((a, b) => b.dateTime.compareTo(a.dateTime)); // Sort by date descending (newest first)
        emit(ReservationsLoaded(sortedReservations));
      },
    );
  }

  Future<void> _onCreateReservation(
    CreateReservationEvent event,
    Emitter<ReservationState> emit,
  ) async {
    emit(ReservationLoading());
    final result = await createReservation(
      CreateReservationParams(event.reservation),
    );
    result.fold(
      (failure) => emit(ReservationError(failure.message)),
      (reservation) => emit(ReservationCreated(reservation)),
    );
  }

  Future<void> _onCancelReservation(
    CancelReservationEvent event,
    Emitter<ReservationState> emit,
  ) async {
    emit(ReservationLoading());
    final result = await cancelReservation(
      CancelReservationParams(event.reservationId),
    );
    result.fold(
      (failure) => emit(ReservationError(failure.message)),
      (_) => emit(ReservationCancelled()),
    );
  }

  Future<void> _onCheckAvailability(
    CheckAvailabilityEvent event,
    Emitter<ReservationState> emit,
  ) async {
    emit(CheckingAvailability());
    final result = await checkAvailability(
      CheckAvailabilityParams(event.dateTime, event.partySize),
    );
    result.fold(
      (failure) => emit(ReservationError(failure.message)),
      (isAvailable) => emit(AvailabilityChecked(isAvailable)),
    );
  }

  Future<void> _onUpdateReservation(
    UpdateReservationEvent event,
    Emitter<ReservationState> emit,
  ) async {
    emit(ReservationLoading());
    final result = await updateReservation(
      UpdateReservationParams(event.reservation),
    );
    result.fold(
      (failure) => emit(ReservationError(failure.message)),
      (reservation) => emit(ReservationUpdated(reservation)),
    );
  }

  Future<void> _onUpdateReservationStatus(
    UpdateReservationStatusEvent event,
    Emitter<ReservationState> emit,
  ) async {
    emit(ReservationLoading());
    
    // Get current reservation
    final allReservationsResult = await getAllReservations(NoParams());
    
    await allReservationsResult.fold(
      (failure) async => emit(ReservationError(failure.message)),
      (reservations) async {
        final reservation = reservations.firstWhere(
          (r) => r.id == event.reservationId,
          orElse: () => throw Exception('Reservation not found'),
        );
        
        // Create updated reservation with new status
        final updatedReservation = Reservation(
          id: reservation.id,
          firstName: reservation.firstName,
          lastName: reservation.lastName,
          phoneNumber: reservation.phoneNumber,
          dateTime: reservation.dateTime,
          partySize: reservation.partySize,
          tableId: reservation.tableId,
          tableNumber: reservation.tableNumber,
          status: event.newStatus,
          specialRequests: reservation.specialRequests,
          createdBy: reservation.createdBy,
          createdAt: reservation.createdAt,
          startDateTime: reservation.startDateTime,
          endDateTime: reservation.endDateTime,
        );
        
        final result = await updateReservation(
          UpdateReservationParams(updatedReservation),
        );
        
        result.fold(
          (failure) => emit(ReservationError(failure.message)),
          (reservation) => emit(ReservationStatusUpdated(reservation)),
        );
      },
    );
  }

  Future<void> _onLoadWaitlistReservations(
    LoadWaitlistReservationsEvent event,
    Emitter<ReservationState> emit,
  ) async {
    emit(ReservationLoading());
    final result = await getWaitlistReservations(NoParams());
    result.fold(
      (failure) => emit(ReservationError(failure.message)),
      (waitlistReservations) => emit(WaitlistReservationsLoaded(waitlistReservations)),
    );
  }

  Future<void> _onMoveWaitlistToConfirmed(
    MoveWaitlistToConfirmedEvent event,
    Emitter<ReservationState> emit,
  ) async {
    emit(ReservationLoading());
    final result = await moveWaitlistToConfirmed(
      MoveWaitlistToConfirmedParams(
        reservationId: event.reservationId,
        tableId: event.tableId,
        tableNumber: event.tableNumber,
      ),
    );
    result.fold(
      (failure) => emit(ReservationError(failure.message)),
      (reservation) => emit(WaitlistMovedToConfirmed(reservation)),
    );
  }

  Future<void> _onCheckTableAvailability(
    CheckTableAvailabilityEvent event,
    Emitter<ReservationState> emit,
  ) async {
    emit(CheckingAvailability());
    
    try {
      // Get available tables
      final tablesResult = await getAllReservations.repository.getAvailableTables(
        event.startTime,
        event.endTime,
        event.partySize,
        excludeReservationId: event.excludeReservationId,
      );

      // Get all tables to check if party size can be accommodated
      final allTables = await tableDataSource.getAllTables();
      final canAccommodatePartySize = allTables.any(
        (table) => table.isActive && table.capacity >= event.partySize,
      );

      await tablesResult.fold(
        (failure) async {
          // No tables available, but check if party size can be accommodated
          emit(TableAvailabilityChecked(
            availableTables: [],
            canAccommodatePartySize: canAccommodatePartySize,
          ));
        },
        (tables) async {
          emit(TableAvailabilityChecked(
            availableTables: tables,
            canAccommodatePartySize: canAccommodatePartySize,
          ));
        },
      );
    } catch (e) {
      emit(ReservationError(e.toString()));
    }
  }
}
