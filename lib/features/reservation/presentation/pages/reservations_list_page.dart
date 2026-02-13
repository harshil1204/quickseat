import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/entities/reservation.dart';
import '../bloc/reservation_bloc.dart';
import 'edit_reservation_page.dart';

class ReservationsListPage extends StatefulWidget {
  final User? user;

  const ReservationsListPage({super.key, this.user});

  @override
  State<ReservationsListPage> createState() => _ReservationsListPageState();
}

class _ReservationsListPageState extends State<ReservationsListPage> {
  DateTime? _selectedDate;
  ReservationStatus? _selectedStatus;
  List<Reservation>? _cachedReservations; // Cache to prevent blinking
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Reservation> _filterReservations(List<Reservation> reservations) {
    return reservations.where((reservation) {
      // Search filter (by name or table number)
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesName = reservation.fullName.toLowerCase().contains(query);
        final matchesTable = 'table ${reservation.tableNumber}'.toLowerCase().contains(query) ||
                             reservation.tableNumber.toString().contains(query);
        if (!matchesName && !matchesTable) return false;
      }

      // Date filter
      if (_selectedDate != null) {
        final reservationDate = DateTime(
          reservation.dateTime.year,
          reservation.dateTime.month,
          reservation.dateTime.day,
        );
        final filterDate = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
        );
        if (reservationDate != filterDate) return false;
      }

      // Status filter
      if (_selectedStatus != null && reservation.status != _selectedStatus) {
        return false;
      }

      return true;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _selectedDate = null;
      _selectedStatus = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FilterBottomSheet(
        selectedDate: _selectedDate,
        selectedStatus: _selectedStatus,
        onDateSelected: (date) {
          setState(() {
            _selectedDate = date;
          });
        },
        onStatusSelected: (status) {
          setState(() {
            _selectedStatus = status;
          });
        },
        onClearFilters: _clearFilters,
      ),
    );
  }

  int get _activeFilterCount {
    int count = 0;
    if (_selectedDate != null) count++;
    if (_selectedStatus != null) count++;
    if (_searchQuery.isNotEmpty) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveFilters = _selectedDate != null || _selectedStatus != null || _searchQuery.isNotEmpty;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Reservations'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.filter_list),
                tooltip: 'Filters',
                onPressed: _showFilterBottomSheet,
              ),
              if (hasActiveFilters)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '$_activeFilterCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          if (hasActiveFilters)
            IconButton(
              icon: const Icon(Icons.clear_all),
              tooltip: 'Clear Filters',
              onPressed: _clearFilters,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Field
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade200,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by name or table number...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
            // Active Filters Summary
            if (hasActiveFilters)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  border: Border(
                    bottom: BorderSide(color: Colors.blue.shade200),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.filter_alt, size: 20, color: Colors.blue.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (_searchQuery.isNotEmpty)
                            Chip(
                              avatar: const Icon(Icons.search, size: 16),
                              label: Text('Search: "$_searchQuery"'),
                              onDeleted: () {
                                setState(() {
                                  _searchQuery = '';
                                  _searchController.clear();
                                });
                              },
                              backgroundColor: Colors.white,
                              deleteIconColor: Colors.blue.shade700,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade900,
                              ),
                            ),
                          if (_selectedDate != null)
                            Chip(
                              avatar: const Icon(Icons.calendar_today, size: 16),
                              label: Text(DateFormat('MMM dd, yyyy').format(_selectedDate!)),
                              onDeleted: () {
                                setState(() {
                                  _selectedDate = null;
                                });
                              },
                              backgroundColor: Colors.white,
                              deleteIconColor: Colors.blue.shade700,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade900,
                              ),
                            ),
                          if (_selectedStatus != null)
                            Chip(
                              avatar: Icon(
                                _getStatusIcon(_selectedStatus!),
                                size: 16,
                                color: _getStatusColor(_selectedStatus!),
                              ),
                              label: Text(_getStatusText(_selectedStatus!)),
                              onDeleted: () {
                                setState(() {
                                  _selectedStatus = null;
                                });
                              },
                              backgroundColor: Colors.white,
                              deleteIconColor: Colors.blue.shade700,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade900,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            // Reservations List with StreamBuilder
            Expanded(
              child: BlocBuilder<ReservationBloc, ReservationState>(
                builder: (context, state) {
                  // Get the repository from the bloc
                  final repository = context.read<ReservationBloc>().getAllReservations.repository;
                  
                  return StreamBuilder<List<Reservation>>(
                    stream: repository.watchReservations(),
                    builder: (context, snapshot) {
                      // Update cache when we have data
                      if (snapshot.hasData) {
                        _cachedReservations = snapshot.data;
                      }

                      // Show loader only on first load (when no cache exists)
                      if (snapshot.connectionState == ConnectionState.waiting && _cachedReservations == null) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 16),
                              Text(
                                'Loading reservations...',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return RefreshIndicator(
                          onRefresh: () async {
                            setState(() {
                              _cachedReservations = null;
                            });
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
                                    Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Error loading reservations',
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Pull down to retry',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      // Use cached data if available, otherwise use snapshot data
                      final reservationsData = snapshot.hasData ? snapshot.data! : (_cachedReservations ?? []);

                      if (reservationsData.isEmpty) {
                        return RefreshIndicator(
                          onRefresh: () async {
                            setState(() {
                              _cachedReservations = null;
                            });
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
                                    Container(
                                      padding: const EdgeInsets.all(24),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.event_busy,
                                        size: 64,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Text(
                                      'No reservations yet',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Pull down to refresh',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      // Sort reservations by date (newest first)
                      final allReservations = reservationsData.toList()
                        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

                      // Apply filters
                      final filteredReservations = _filterReservations(allReservations);

                      if (filteredReservations.isEmpty) {
                        return RefreshIndicator(
                          onRefresh: () async {
                            setState(() {
                              _cachedReservations = null;
                            });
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
                                    Container(
                                      padding: const EdgeInsets.all(24),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.search_off,
                                        size: 64,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Text(
                                      'No reservations found',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      hasActiveFilters
                                          ? 'Try adjusting your filters'
                                          : 'Pull down to refresh',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    if (hasActiveFilters) ...[
                                      const SizedBox(height: 24),
                                      ElevatedButton.icon(
                                        onPressed: _clearFilters,
                                        icon: const Icon(Icons.clear_all),
                                        label: const Text('Clear Filters'),
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 24,
                                            vertical: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          // Trigger a refresh by clearing cache
                          setState(() {
                            _cachedReservations = null;
                          });
                          // Wait a bit for the stream to emit new data
                          await Future.delayed(const Duration(milliseconds: 500));
                        },
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredReservations.length,
                          itemBuilder: (context, index) {
                            final reservation = filteredReservations[index];
                            return _ReservationCard(
                              reservation: reservation,
                              user: widget.user,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.confirmed:
        return Colors.green;
      case ReservationStatus.cancelled:
        return Colors.red;
      case ReservationStatus.completed:
        return Colors.blue;
      case ReservationStatus.noShow:
        return Colors.orange;
      case ReservationStatus.waitlist:
        return Colors.amber;
    }
  }

  IconData _getStatusIcon(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.confirmed:
        return Icons.check_circle;
      case ReservationStatus.cancelled:
        return Icons.cancel;
      case ReservationStatus.completed:
        return Icons.done_all;
      case ReservationStatus.noShow:
        return Icons.person_off;
      case ReservationStatus.waitlist:
        return Icons.hourglass_empty;
    }
  }

  String _getStatusText(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.confirmed:
        return 'Confirmed';
      case ReservationStatus.cancelled:
        return 'Cancelled';
      case ReservationStatus.completed:
        return 'Completed';
      case ReservationStatus.noShow:
        return 'No Show';
      case ReservationStatus.waitlist:
        return 'Waitlist';
    }
  }
}

class _ReservationCard extends StatelessWidget {
  final Reservation reservation;
  final User? user;

  const _ReservationCard({
    required this.reservation,
    this.user,
  });

  Color _getStatusColor(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.confirmed:
        return Colors.green;
      case ReservationStatus.cancelled:
        return Colors.red;
      case ReservationStatus.completed:
        return Colors.blue;
      case ReservationStatus.noShow:
        return Colors.orange;
      case ReservationStatus.waitlist:
        return Colors.amber;
    }
  }

  String _getStatusText(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.confirmed:
        return 'Confirmed';
      case ReservationStatus.cancelled:
        return 'Cancelled';
      case ReservationStatus.completed:
        return 'Completed';
      case ReservationStatus.noShow:
        return 'No Show';
      case ReservationStatus.waitlist:
        return 'Waitlist';
    }
  }

  void _showStatusChangeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: const Text('Confirmed'),
              onTap: () {
                context.read<ReservationBloc>().add(
                      UpdateReservationStatusEvent(
                        reservation.id,
                        ReservationStatus.confirmed,
                      ),
                    );
                Navigator.pop(dialogContext);
              },
            ),
            ListTile(
              leading: Icon(Icons.cancel, color: Colors.red),
              title: const Text('Cancelled'),
              onTap: () {
                context.read<ReservationBloc>().add(
                      UpdateReservationStatusEvent(
                        reservation.id,
                        ReservationStatus.cancelled,
                      ),
                    );
                Navigator.pop(dialogContext);
              },
            ),
            ListTile(
              leading: Icon(Icons.done_all, color: Colors.blue),
              title: const Text('Completed'),
              onTap: () {
                context.read<ReservationBloc>().add(
                      UpdateReservationStatusEvent(
                        reservation.id,
                        ReservationStatus.completed,
                      ),
                    );
                Navigator.pop(dialogContext);
              },
            ),
            ListTile(
              leading: Icon(Icons.person_off, color: Colors.orange),
              title: const Text('No Show'),
              onTap: () {
                context.read<ReservationBloc>().add(
                      UpdateReservationStatusEvent(
                        reservation.id,
                        ReservationStatus.noShow,
                      ),
                    );
                Navigator.pop(dialogContext);
              },
            ),
            ListTile(
              leading: Icon(Icons.hourglass_empty, color: Colors.amber),
              title: const Text('Waitlist'),
              onTap: () {
                context.read<ReservationBloc>().add(
                      UpdateReservationStatusEvent(
                        reservation.id,
                        ReservationStatus.waitlist,
                      ),
                    );
                Navigator.pop(dialogContext);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canChangeStatus = user != null; // Both manager and staff can change status
    final bool canEdit = user?.isManager ?? false; // Only manager can edit

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    reservation.fullName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Chip(
                      label: Text('Table ${reservation.tableNumber}'),
                      backgroundColor: Colors.blue.shade100,
                    ),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(_getStatusText(reservation.status)),
                      backgroundColor: _getStatusColor(reservation.status).withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: _getStatusColor(reservation.status),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 8),
                Text(DateTimeUtils.formatDateTime(reservation.dateTime)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.people, size: 16),
                const SizedBox(width: 8),
                Text('${reservation.partySize} guests'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.phone, size: 16),
                const SizedBox(width: 8),
                Text(reservation.phoneNumber),
              ],
            ),
            if (reservation.specialRequests != null) ...[
              const SizedBox(height: 8),
              Text(
                'Special Requests: ${reservation.specialRequests}',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (canEdit && (reservation.status == ReservationStatus.confirmed || reservation.status == ReservationStatus.waitlist))
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context.read<ReservationBloc>(),
                            child: EditReservationPage(reservation: reservation),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                if (canEdit && (reservation.status == ReservationStatus.confirmed || reservation.status == ReservationStatus.waitlist))
                  const SizedBox(width: 8),
                if (canChangeStatus)
                  TextButton.icon(
                    onPressed: () => _showStatusChangeDialog(context),
                    icon: const Icon(Icons.change_circle),
                    label: const Text('Change Status'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


class _StatusChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? color : Colors.grey.shade600,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? color : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBottomSheet extends StatefulWidget {
  final DateTime? selectedDate;
  final ReservationStatus? selectedStatus;
  final Function(DateTime?) onDateSelected;
  final Function(ReservationStatus?) onStatusSelected;
  final VoidCallback onClearFilters;

  const _FilterBottomSheet({
    required this.selectedDate,
    required this.selectedStatus,
    required this.onDateSelected,
    required this.onStatusSelected,
    required this.onClearFilters,
  });

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late DateTime? _tempSelectedDate;
  late ReservationStatus? _tempSelectedStatus;

  @override
  void initState() {
    super.initState();
    _tempSelectedDate = widget.selectedDate;
    _tempSelectedStatus = widget.selectedStatus;
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _tempSelectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _tempSelectedDate = date;
      });
    }
  }

  void _applyFilters() {
    widget.onDateSelected(_tempSelectedDate);
    widget.onStatusSelected(_tempSelectedStatus);
    Navigator.pop(context);
  }

  void _clearFilters() {
    setState(() {
      _tempSelectedDate = null;
      _tempSelectedStatus = null;
    });
    widget.onClearFilters();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(Icons.filter_list, color: Colors.blue.shade700, size: 28),
                const SizedBox(width: 12),
                const Text(
                  'Filter Reservations',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _clearFilters,
                  child: const Text('Clear All'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Filter Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Date Filter
                  Text(
                    'Date',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: _tempSelectedDate != null 
                            ? Colors.blue.shade300 
                            : Colors.grey.shade300,
                        width: _tempSelectedDate != null ? 2 : 1,
                      ),
                    ),
                    child: InkWell(
                      onTap: _selectDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _tempSelectedDate != null 
                                    ? Colors.blue.shade100 
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.calendar_today,
                                color: _tempSelectedDate != null 
                                    ? Colors.blue.shade700 
                                    : Colors.grey.shade600,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Select Date',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _tempSelectedDate == null
                                        ? 'All Dates'
                                        : DateFormat('EEEE, MMM dd, yyyy').format(_tempSelectedDate!),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: _tempSelectedDate != null 
                                          ? Colors.blue.shade900 
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_tempSelectedDate != null)
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _tempSelectedDate = null;
                                  });
                                },
                                color: Colors.grey.shade600,
                              )
                            else
                              Icon(Icons.arrow_forward_ios, 
                                size: 16, 
                                color: Colors.grey.shade400,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Status Filter
                  Text(
                    'Status',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _StatusChip(
                        label: 'All',
                        icon: Icons.all_inclusive,
                        color: Colors.grey,
                        isSelected: _tempSelectedStatus == null,
                        onTap: () {
                          setState(() {
                            _tempSelectedStatus = null;
                          });
                        },
                      ),
                      _StatusChip(
                        label: 'Confirmed',
                        icon: Icons.check_circle,
                        color: Colors.green,
                        isSelected: _tempSelectedStatus == ReservationStatus.confirmed,
                        onTap: () {
                          setState(() {
                            _tempSelectedStatus = ReservationStatus.confirmed;
                          });
                        },
                      ),
                      _StatusChip(
                        label: 'Completed',
                        icon: Icons.done_all,
                        color: Colors.blue,
                        isSelected: _tempSelectedStatus == ReservationStatus.completed,
                        onTap: () {
                          setState(() {
                            _tempSelectedStatus = ReservationStatus.completed;
                          });
                        },
                      ),
                      _StatusChip(
                        label: 'Cancelled',
                        icon: Icons.cancel,
                        color: Colors.red,
                        isSelected: _tempSelectedStatus == ReservationStatus.cancelled,
                        onTap: () {
                          setState(() {
                            _tempSelectedStatus = ReservationStatus.cancelled;
                          });
                        },
                      ),
                      _StatusChip(
                        label: 'No Show',
                        icon: Icons.person_off,
                        color: Colors.orange,
                        isSelected: _tempSelectedStatus == ReservationStatus.noShow,
                        onTap: () {
                          setState(() {
                            _tempSelectedStatus = ReservationStatus.noShow;
                          });
                        },
                      ),
                      _StatusChip(
                        label: 'Waitlist',
                        icon: Icons.hourglass_empty,
                        color: Colors.amber,
                        isSelected: _tempSelectedStatus == ReservationStatus.waitlist,
                        onTap: () {
                          setState(() {
                            _tempSelectedStatus = ReservationStatus.waitlist;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          // Apply Button
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
