import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/reservation_model.dart';

abstract class ReservationRemoteDataSource {
  Future<List<ReservationModel>> getAllReservations();
  Future<List<ReservationModel>> getReservationsByDate(DateTime date);
  Future<ReservationModel> createReservation(ReservationModel reservation);
  Future<void> cancelReservation(String reservationId);
  Future<ReservationModel> updateReservation(ReservationModel reservation);
  Stream<List<ReservationModel>> watchReservations();
}

class ReservationRemoteDataSourceImpl implements ReservationRemoteDataSource {
  final FirebaseFirestore firestore;

  ReservationRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<ReservationModel>> getAllReservations() async {
    try {
      final snapshot = await firestore
          .collection(AppConstants.reservationsCollection)
          .orderBy('dateTime', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => ReservationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch reservations: $e');
    }
  }

  @override
  Future<List<ReservationModel>> getReservationsByDate(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final snapshot = await firestore
          .collection(AppConstants.reservationsCollection)
          .where('dateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('dateTime', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .get();

      return snapshot.docs
          .map((doc) => ReservationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch reservations by date: $e');
    }
  }

  @override
  Future<ReservationModel> createReservation(ReservationModel reservation) async {
    try {
      final docRef = await firestore
          .collection(AppConstants.reservationsCollection)
          .add(reservation.toFirestore());

      final doc = await docRef.get();
      return ReservationModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to create reservation: $e');
    }
  }

  @override
  Future<void> cancelReservation(String reservationId) async {
    try {
      await firestore
          .collection(AppConstants.reservationsCollection)
          .doc(reservationId)
          .update({'status': 'cancelled'});
    } catch (e) {
      throw Exception('Failed to cancel reservation: $e');
    }
  }

  @override
  Future<ReservationModel> updateReservation(ReservationModel reservation) async {
    try {
      await firestore
          .collection(AppConstants.reservationsCollection)
          .doc(reservation.id)
          .update(reservation.toFirestore());

      final doc = await firestore
          .collection(AppConstants.reservationsCollection)
          .doc(reservation.id)
          .get();

      return ReservationModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to update reservation: $e');
    }
  }

  @override
  Stream<List<ReservationModel>> watchReservations() {
    return firestore
        .collection(AppConstants.reservationsCollection)
        .orderBy('dateTime', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReservationModel.fromFirestore(doc))
            .toList());
  }
}
