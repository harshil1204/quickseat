import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/table_bloc.dart';
import 'add_edit_table_page.dart';

class TablesManagementPage extends StatelessWidget {
  final String userId;

  const TablesManagementPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Tables'),
      ),
      body: SafeArea(
        child: BlocConsumer<TableBloc, TableState>(
          listener: (context, state) {
            if (state is TableCreated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Table created successfully!')),
              );
              context.read<TableBloc>().add(LoadTablesEvent());
            } else if (state is TableUpdated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Table updated successfully!')),
              );
              context.read<TableBloc>().add(LoadTablesEvent());
            } else if (state is TableDeleted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Table deleted successfully!')),
              );
              context.read<TableBloc>().add(LoadTablesEvent());
            } else if (state is TableError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            if (state is TableLoading) {
              return const Center(child: CircularProgressIndicator());
            }
        
            if (state is TablesLoaded) {
              if (state.tables.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<TableBloc>().add(LoadTablesEvent());
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height - 200,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.table_restaurant, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              'No tables yet',
                              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap + to add your first table',
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Pull down to refresh',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }
        
              final sortedTables = List.from(state.tables)
                ..sort((a, b) => a.tableNumber.compareTo(b.tableNumber));
        
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<TableBloc>().add(LoadTablesEvent());
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedTables.length,
                  itemBuilder: (context, index) {
                    final table = sortedTables[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: table.isActive ? Colors.green : Colors.grey,
                          child: Text(
                            '${table.tableNumber}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text('Table ${table.tableNumber}'),
                        subtitle: Text(
                          'Capacity: ${table.capacity} guests • ${table.isActive ? "Active" : "Inactive"}',
                        ),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit, size: 20),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, size: 20, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Delete', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'edit') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BlocProvider.value(
                                    value: context.read<TableBloc>(),
                                    child: AddEditTablePage(table: table, userId: userId),
                                  ),
                                ),
                              );
                            } else if (value == 'delete') {
                              _showDeleteDialog(context, table.id, table.tableNumber);
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
              );
            }
        
            return const SizedBox.shrink();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<TableBloc>(),
                child: AddEditTablePage(userId: userId),
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String tableId, int tableNumber) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Table'),
        content: Text('Are you sure you want to delete Table $tableNumber?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<TableBloc>().add(DeleteTableEvent(tableId));
              Navigator.pop(dialogContext);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
