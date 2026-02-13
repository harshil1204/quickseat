import 'package:equatable/equatable.dart';

enum ReservationStatus { confirmed, cancelled, completed, noShow, waitlist }

class Reservation extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final DateTime dateTime;
  final int partySize;
  final String tableId;
  final int tableNumber;
  final ReservationStatus status;
  final String? specialRequests;
  final String createdBy;
  final DateTime createdAt;
  final DateTime startDateTime;
  final DateTime endDateTime;

  const Reservation({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.dateTime,
    required this.partySize,
    required this.tableId,
    required this.tableNumber,
    required this.status,
    this.specialRequests,
    required this.createdBy,
    required this.createdAt,
    required this.startDateTime,
    required this.endDateTime,
  });

  String get fullName => '$firstName $lastName';
  String get date => '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  String get time => '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';

  @override
  List<Object?> get props => [
        id,
        firstName,
        lastName,
        phoneNumber,
        dateTime,
        partySize,
        tableId,
        tableNumber,
        status,
        specialRequests,
        createdBy,
        createdAt,
        startDateTime,
        endDateTime,
      ];
}
