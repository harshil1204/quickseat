import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/table_model.dart';

abstract class TableRemoteDataSource {
  Future<List<RestaurantTableModel>> getAllTables();
  Future<RestaurantTableModel> createTable(RestaurantTableModel table);
  Future<RestaurantTableModel> updateTable(RestaurantTableModel table);
  Future<void> deleteTable(String tableId);
  Stream<List<RestaurantTableModel>> watchTables();
}

class TableRemoteDataSourceImpl implements TableRemoteDataSource {
  final FirebaseFirestore firestore;

  TableRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<RestaurantTableModel>> getAllTables() async {
    try {
      final snapshot = await firestore
          .collection('tables')
          .orderBy('tableNumber', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => RestaurantTableModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch tables: $e');
    }
  }

  @override
  Future<RestaurantTableModel> createTable(RestaurantTableModel table) async {
    try {
      final docRef = await firestore
          .collection('tables')
          .add(table.toFirestore());

      final doc = await docRef.get();
      return RestaurantTableModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to create table: $e');
    }
  }

  @override
  Future<RestaurantTableModel> updateTable(RestaurantTableModel table) async {
    try {
      await firestore
          .collection('tables')
          .doc(table.id)
          .update(table.toFirestore());

      final doc = await firestore
          .collection('tables')
          .doc(table.id)
          .get();

      return RestaurantTableModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to update table: $e');
    }
  }

  @override
  Future<void> deleteTable(String tableId) async {
    try {
      await firestore.collection('tables').doc(tableId).delete();
    } catch (e) {
      throw Exception('Failed to delete table: $e');
    }
  }

  @override
  Stream<List<RestaurantTableModel>> watchTables() {
    return firestore
        .collection('tables')
        .orderBy('tableNumber', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RestaurantTableModel.fromFirestore(doc))
            .toList());
  }
}
