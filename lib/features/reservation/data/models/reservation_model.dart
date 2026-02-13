import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/reservation.dart';

class ReservationModel extends Reservation {
  const ReservationModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.phoneNumber,
    required super.dateTime,
    required super.partySize,
    required super.tableId,
    required super.tableNumber,
    required super.status,
    super.specialRequests,
    required super.createdBy,
    required super.createdAt,
    required super.startDateTime,
    required super.endDateTime,
  });

  factory ReservationModel.fromEntity(Reservation reservation) {
    return ReservationModel(
      id: reservation.id,
      firstName: reservation.firstName,
      lastName: reservation.lastName,
      phoneNumber: reservation.phoneNumber,
      dateTime: reservation.dateTime,
      partySize: reservation.partySize,
      tableId: reservation.tableId,
      tableNumber: reservation.tableNumber,
      status: reservation.status,
      specialRequests: reservation.specialRequests,
      createdBy: reservation.createdBy,
      createdAt: reservation.createdAt,
      startDateTime: reservation.startDateTime,
      endDateTime: reservation.endDateTime,
    );
  }

  factory ReservationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReservationModel(
      id: doc.id,
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      partySize: data['partySize'] ?? 0,
      tableId: data['tableId'] ?? '',
      tableNumber: data['tableNumber'] ?? 0,
      status: _parseStatus(data['status']),
      specialRequests: data['specialRequests'],
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      startDateTime: (data['startDateTime'] as Timestamp).toDate(),
      endDateTime: (data['endDateTime'] as Timestamp).toDate(),
    );
  }

  static ReservationStatus _parseStatus(String? status) {
    switch (status) {
      case 'confirmed':
        return ReservationStatus.confirmed;
      case 'cancelled':
        return ReservationStatus.cancelled;
      case 'completed':
        return ReservationStatus.completed;
      case 'no_show':
        return ReservationStatus.noShow;
      case 'waitlist':
        return ReservationStatus.waitlist;
      default:
        return ReservationStatus.confirmed;
    }
  }

  Map<String, dynamic> toFirestore() {
    String statusString;
    switch (status) {
      case ReservationStatus.confirmed:
        statusString = 'confirmed';
        break;
      case ReservationStatus.cancelled:
        statusString = 'cancelled';
        break;
      case ReservationStatus.completed:
        statusString = 'completed';
        break;
      case ReservationStatus.noShow:
        statusString = 'no_show';
        break;
      case ReservationStatus.waitlist:
        statusString = 'waitlist';
        break;
    }

    return {
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'dateTime': Timestamp.fromDate(dateTime),
      'date': date,
      'time': time,
      'partySize': partySize,
      'tableId': tableId,
      'tableNumber': tableNumber,
      'status': statusString,
      'specialRequests': specialRequests,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'startDateTime': Timestamp.fromDate(startDateTime),
      'endDateTime': Timestamp.fromDate(endDateTime),
    };
  }
}
