import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/table.dart';
import '../bloc/table_bloc.dart';

class AddEditTablePage extends StatefulWidget {
  final RestaurantTable? table;
  final String userId;

  const AddEditTablePage({super.key, this.table, required this.userId});

  @override
  State<AddEditTablePage> createState() => _AddEditTablePageState();
}

class _AddEditTablePageState extends State<AddEditTablePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tableNumberController;
  late TextEditingController _capacityController;
  late bool _isActive;

  bool get isEditing => widget.table != null;

  @override
  void initState() {
    super.initState();
    _tableNumberController = TextEditingController(
      text: widget.table?.tableNumber.toString() ?? '',
    );
    _capacityController = TextEditingController(
      text: widget.table?.capacity.toString() ?? '',
    );
    _isActive = widget.table?.isActive ?? true;
  }

  @override
  void dispose() {
    _tableNumberController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  void _saveTable() {
    if (!_formKey.currentState!.validate()) return;

    final tableNumber = int.parse(_tableNumberController.text);
    final capacity = int.parse(_capacityController.text);

    if (isEditing) {
      final updatedTable = RestaurantTable(
        id: widget.table!.id,
        tableNumber: tableNumber,
        capacity: capacity,
        isActive: _isActive,
        createdBy: widget.table!.createdBy,
        createdAt: widget.table!.createdAt,
      );
      context.read<TableBloc>().add(UpdateTableEvent(updatedTable));
    } else {
      final newTable = RestaurantTable(
        id: const Uuid().v4(),
        tableNumber: tableNumber,
        capacity: capacity,
        isActive: _isActive,
        createdBy: widget.userId,
        createdAt: DateTime.now(),
      );
      context.read<TableBloc>().add(CreateTableEvent(newTable));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Table' : 'Add Table'),
      ),
      body: SafeArea(
        child: BlocConsumer<TableBloc, TableState>(
          listener: (context, state) {
            if (state is TableCreated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Table created successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context, true);
            } else if (state is TableUpdated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Table updated successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context, true);
            } else if (state is TableError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is TableLoading;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _tableNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Table Number',
                        border: OutlineInputBorder(),
                        helperText: 'Unique number for this table',
                      ),
                      keyboardType: TextInputType.number,
                      enabled: !isLoading,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Required';
                        final number = int.tryParse(value!);
                        if (number == null || number <= 0) {
                          return 'Must be a positive number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _capacityController,
                      decoration: const InputDecoration(
                        labelText: 'Capacity',
                        border: OutlineInputBorder(),
                        helperText: 'Maximum number of guests',
                      ),
                      keyboardType: TextInputType.number,
                      enabled: !isLoading,
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Required';
                        final number = int.tryParse(value!);
                        if (number == null || number <= 0) {
                          return 'Must be a positive number';
                        }
                        if (number > 20) {
                          return 'Maximum capacity is 20';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Active'),
                      subtitle: Text(
                        _isActive
                            ? 'Table is available for reservations'
                            : 'Table is not available',
                      ),
                      value: _isActive,
                      onChanged: isLoading ? null : (value) => setState(() => _isActive = value),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: isLoading ? null : _saveTable,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(isEditing ? 'Update Table' : 'Create Table'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
