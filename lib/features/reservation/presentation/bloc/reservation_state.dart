part of 'reservation_bloc.dart';

abstract class ReservationState extends Equatable {
  const ReservationState();

  @override
  List<Object> get props => [];
}

class ReservationInitial extends ReservationState {}

class ReservationLoading extends ReservationState {}

class CheckingAvailability extends ReservationState {}

class ReservationsLoaded extends ReservationState {
  final List<Reservation> reservations;

  const ReservationsLoaded(this.reservations);

  @override
  List<Object> get props => [reservations];
}

class ReservationCreated extends ReservationState {
  final Reservation reservation;

  const ReservationCreated(this.reservation);

  @override
  List<Object> get props => [reservation];
}

class ReservationCancelled extends ReservationState {}

class ReservationUpdated extends ReservationState {
  final Reservation reservation;

  const ReservationUpdated(this.reservation);

  @override
  List<Object> get props => [reservation];
}

class ReservationStatusUpdated extends ReservationState {
  final Reservation reservation;

  const ReservationStatusUpdated(this.reservation);

  @override
  List<Object> get props => [reservation];
}

class AvailabilityChecked extends ReservationState {
  final bool isAvailable;

  const AvailabilityChecked(this.isAvailable);

  @override
  List<Object> get props => [isAvailable];
}

class ReservationError extends ReservationState {
  final String message;

  const ReservationError(this.message);

  @override
  List<Object> get props => [message];
}

class WaitlistReservationsLoaded extends ReservationState {
  final List<Reservation> waitlistReservations;

  const WaitlistReservationsLoaded(this.waitlistReservations);

  @override
  List<Object> get props => [waitlistReservations];
}

class WaitlistMovedToConfirmed extends ReservationState {
  final Reservation reservation;

  const WaitlistMovedToConfirmed(this.reservation);

  @override
  List<Object> get props => [reservation];
}

class TableAvailabilityChecked extends ReservationState {
  final List<dynamic> availableTables; // List<RestaurantTable>
  final bool canAccommodatePartySize;

  const TableAvailabilityChecked({
    required this.availableTables,
    required this.canAccommodatePartySize,
  });

  @override
  List<Object> get props => [availableTables, canAccommodatePartySize];
}
