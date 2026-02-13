import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/table.dart';

class RestaurantTableModel extends RestaurantTable {
  const RestaurantTableModel({
    required super.id,
    required super.tableNumber,
    required super.capacity,
    required super.isActive,
    required super.createdBy,
    required super.createdAt,
  });

  factory RestaurantTableModel.fromEntity(RestaurantTable table) {
    return RestaurantTableModel(
      id: table.id,
      tableNumber: table.tableNumber,
      capacity: table.capacity,
      isActive: table.isActive,
      createdBy: table.createdBy,
      createdAt: table.createdAt,
    );
  }

  factory RestaurantTableModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RestaurantTableModel(
      id: doc.id,
      tableNumber: data['tableNumber'] ?? 0,
      capacity: data['capacity'] ?? 0,
      isActive: data['isActive'] ?? true,
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'tableNumber': tableNumber,
      'capacity': capacity,
      'isActive': isActive,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
