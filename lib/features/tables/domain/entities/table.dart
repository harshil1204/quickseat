import 'package:equatable/equatable.dart';

class RestaurantTable extends Equatable {
  final String id;
  final int tableNumber;
  final int capacity;
  final bool isActive;
  final String createdBy;
  final DateTime createdAt;

  const RestaurantTable({
    required this.id,
    required this.tableNumber,
    required this.capacity,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
  });

  @override
  List<Object> get props => [id, tableNumber, capacity, isActive, createdBy, createdAt];
}
