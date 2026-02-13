part of 'reservation_bloc.dart';

abstract class ReservationEvent extends Equatable {
  const ReservationEvent();

  @override
  List<Object?> get props => [];
}

class LoadReservationsEvent extends ReservationEvent {}

class CreateReservationEvent extends ReservationEvent {
  final Reservation reservation;

  const CreateReservationEvent(this.reservation);

  @override
  List<Object> get props => [reservation];
}

class CancelReservationEvent extends ReservationEvent {
  final String reservationId;

  const CancelReservationEvent(this.reservationId);

  @override
  List<Object> get props => [reservationId];
}

class CheckAvailabilityEvent extends ReservationEvent {
  final DateTime dateTime;
  final int partySize;

  const CheckAvailabilityEvent(this.dateTime, this.partySize);

  @override
  List<Object> get props => [dateTime, partySize];
}

class UpdateReservationEvent extends ReservationEvent {
  final Reservation reservation;

  const UpdateReservationEvent(this.reservation);

  @override
  List<Object> get props => [reservation];
}

class UpdateReservationStatusEvent extends ReservationEvent {
  final String reservationId;
  final ReservationStatus newStatus;

  const UpdateReservationStatusEvent(this.reservationId, this.newStatus);

  @override
  List<Object> get props => [reservationId, newStatus];
}


class MoveWaitlistToConfirmedEvent extends ReservationEvent {
  final String reservationId;
  final String tableId;
  final int tableNumber;

  const MoveWaitlistToConfirmedEvent({
    required this.reservationId,
    required this.tableId,
    required this.tableNumber,
  });

  @override
  List<Object> get props => [reservationId, tableId, tableNumber];
}

class CheckTableAvailabilityEvent extends ReservationEvent {
  final DateTime startTime;
  final DateTime endTime;
  final int partySize;
  final String? excludeReservationId;

  const CheckTableAvailabilityEvent({
    required this.startTime,
    required this.endTime,
    required this.partySize,
    this.excludeReservationId,
  });

  @override
  List<Object?> get props => [startTime, endTime, partySize, excludeReservationId];
}

class LoadWaitlistReservationsEvent extends ReservationEvent {}
