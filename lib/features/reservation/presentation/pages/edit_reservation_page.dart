import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../tables/domain/entities/table.dart';
import '../../domain/entities/reservation.dart';
import '../bloc/reservation_bloc.dart';

class EditReservationPage extends StatefulWidget {
  final Reservation reservation;

  const EditReservationPage({super.key, required this.reservation});

  @override
  State<EditReservationPage> createState() => _EditReservationPageState();
}

class _EditReservationPageState extends State<EditReservationPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _specialRequestsController;
  
  late DateTime _selectedDate;
  late TimeOfDay _selectedStartTime;
  late TimeOfDay _selectedEndTime;
  late int _partySize;
  bool _hasCheckedAvailability = false;
  bool _isAvailable = false;
  List<RestaurantTable> _availableTables = [];
  RestaurantTable? _selectedTable;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.reservation.firstName);
    _lastNameController = TextEditingController(text: widget.reservation.lastName);
    _phoneController = TextEditingController(text: widget.reservation.phoneNumber);
    _specialRequestsController = TextEditingController(text: widget.reservation.specialRequests ?? '');
    
    // Initialize date and times from existing reservation
    _selectedDate = DateTime(
      widget.reservation.startDateTime.year,
      widget.reservation.startDateTime.month,
      widget.reservation.startDateTime.day,
    );
    _selectedStartTime = TimeOfDay.fromDateTime(widget.reservation.startDateTime);
    _selectedEndTime = TimeOfDay.fromDateTime(widget.reservation.endDateTime);
    _partySize = widget.reservation.partySize;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _specialRequestsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
    );

    if (date != null && mounted) {
      setState(() {
        _selectedDate = date;
        _hasCheckedAvailability = false;
        _availableTables = [];
        _selectedTable = null;
      });
    }
  }

  Future<void> _selectStartTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedStartTime,
    );

    if (time != null && mounted) {
      // Validate time is within restaurant hours
      if (time.hour < AppConstants.openingHour || time.hour >= AppConstants.closingHour) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Please select time between ${AppConstants.openingHour}:00 AM and ${AppConstants.closingHour}:00 PM',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      setState(() {
        _selectedStartTime = time;
        _hasCheckedAvailability = false;
        _availableTables = [];
        _selectedTable = null;
      });
    }
  }

  Future<void> _selectEndTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedEndTime,
    );

    if (time != null && mounted) {
      // Validate end time is after start time
      final startMinutes = _selectedStartTime.hour * 60 + _selectedStartTime.minute;
      final endMinutes = time.hour * 60 + time.minute;
      
      if (endMinutes <= startMinutes) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('End time must be after start time'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Validate end time is within restaurant hours
      if (time.hour > AppConstants.closingHour || 
          (time.hour == AppConstants.closingHour && time.minute > 0)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'End time must be before ${AppConstants.closingHour}:00 PM',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      setState(() {
        _selectedEndTime = time;
        _hasCheckedAvailability = false;
        _availableTables = [];
        _selectedTable = null;
      });
    }
  }

  DateTime get _startDateTime {
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedStartTime.hour,
      _selectedStartTime.minute,
    );
  }

  DateTime get _endDateTime {
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedEndTime.hour,
      _selectedEndTime.minute,
    );
  }

  void _checkAvailability() async {
    final startTime = _startDateTime;
    final endTime = _endDateTime;

    // Validate that start time is not in the past
    final now = DateTime.now();
    if (startTime.isBefore(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot update reservation to past time. Please select a future time.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Validate that end time is after start time
    if (endTime.isBefore(startTime) || endTime.isAtSameMomentAs(startTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be after start time'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Trigger BLoC event to check availability (excluding current reservation)
    context.read<ReservationBloc>().add(
      CheckTableAvailabilityEvent(
        startTime: startTime,
        endTime: endTime,
        partySize: _partySize,
        excludeReservationId: widget.reservation.id,
      ),
    );
  }

  void _updateReservation() {
    if (!_formKey.currentState!.validate()) return;

    final startTime = _startDateTime;
    final endTime = _endDateTime;

    // Validate past time before updating
    final now = DateTime.now();
    if (startTime.isBefore(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot update reservation to past time'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_hasCheckedAvailability) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please check availability first')),
      );
      return;
    }

    // Determine new status and table assignment
    ReservationStatus newStatus;
    String tableId;
    int tableNumber;

    if (_isAvailable && _selectedTable != null) {
      // Tables available - set to confirmed (or keep confirmed)
      newStatus = ReservationStatus.confirmed;
      tableId = _selectedTable!.id;
      tableNumber = _selectedTable!.tableNumber;
    } else if (!_isAvailable && widget.reservation.status == ReservationStatus.waitlist) {
      // Still no tables, keep as waitlist
      newStatus = ReservationStatus.waitlist;
      tableId = 'waitlist';
      tableNumber = 0;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a table or keep as waitlist'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final updatedReservation = Reservation(
      id: widget.reservation.id,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      dateTime: startTime,
      partySize: _partySize,
      tableId: tableId,
      tableNumber: tableNumber,
      status: newStatus,
      specialRequests: _specialRequestsController.text.trim().isEmpty
          ? null
          : _specialRequestsController.text.trim(),
      createdBy: widget.reservation.createdBy,
      createdAt: widget.reservation.createdAt,
      startDateTime: startTime,
      endDateTime: endTime,
    );

    context.read<ReservationBloc>().add(UpdateReservationEvent(updatedReservation));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Reservation'),
      ),
      body: SafeArea(
        child: BlocConsumer<ReservationBloc, ReservationState>(
          listener: (context, state) {
            if (state is ReservationUpdated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reservation updated successfully!')),
              );
              Navigator.pop(context, true);
            } else if (state is ReservationError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            } else if (state is TableAvailabilityChecked) {
              // Handle table availability result
              setState(() {
                _isAvailable = state.availableTables.isNotEmpty;
                _hasCheckedAvailability = true;
                _availableTables = state.availableTables.cast();
                
                // Automatically select the current table if it's available, or first available table
                if (state.availableTables.isNotEmpty) {
                  // Try to find current table first
                  final currentTableIndex = state.availableTables.indexWhere(
                    (t) => t.id == widget.reservation.tableId,
                  );
                  _selectedTable = currentTableIndex >= 0 
                      ? state.availableTables[currentTableIndex] 
                      : state.availableTables.first;
                } else {
                  _selectedTable = null;
                }
              });

              if (state.availableTables.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No tables available for this time and party size'),
                    backgroundColor: Colors.red,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${state.availableTables.length} table(s) available!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            }
          },
          builder: (context, state) {
            final isLoading = state is ReservationLoading || state is CheckingAvailability;
        
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Waitlist indicator
                    if (widget.reservation.status == ReservationStatus.waitlist)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange.shade300, width: 2),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.hourglass_empty, color: Colors.orange.shade700, size: 32),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Waitlist Reservation',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.orange.shade900,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Check availability to assign a table and confirm this reservation',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    TextFormField(
                      controller: _firstNameController,
                      decoration: const InputDecoration(
                        labelText: 'First Name',
                        border: OutlineInputBorder(),
                        hintText: 'Enter first name',
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) return 'First name is required';
                        if (value!.trim().length < 2) return 'Minimum 2 characters required';
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim())) {
                          return 'Only letters allowed';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _lastNameController,
                      decoration: const InputDecoration(
                        labelText: 'Last Name',
                        border: OutlineInputBorder(),
                        hintText: 'Enter last name',
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) return 'Last name is required';
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value!.trim())) {
                          return 'Only letters allowed';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(),
                        hintText: '9876543210',
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) return 'Phone number is required';
                        if (!RegExp(r'^[0-9]{10}$').hasMatch(value!.trim())) {
                          return 'Must be exactly 10 digits';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '🕒 Reservation Time',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      title: Text('${DateFormat('MMM dd, yyyy').format(_selectedDate)}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _selectDate,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                      tileColor: Colors.green.shade50,
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      title: Text('${_selectedStartTime.format(context)}'),
                      subtitle: Text(
                        'Hours: ${AppConstants.openingHour}:00 AM - ${AppConstants.closingHour}:00 PM',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      trailing: const Icon(Icons.access_time),
                      onTap: _selectStartTime,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                      tileColor: Colors.green.shade50,
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      title: Text('${_selectedEndTime.format(context)}'),
                      subtitle: Text(
                        'Duration: ${_selectedEndTime.hour * 60 + _selectedEndTime.minute - (_selectedStartTime.hour * 60 + _selectedStartTime.minute)} minutes',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      trailing: const Icon(Icons.access_time),
                      onTap: _selectEndTime,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                      tileColor: Colors.green.shade50,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Party Size',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'Number of Guests: ',
                            style: TextStyle(fontSize: 16),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: _partySize > AppConstants.minPartySize
                                ? () => setState(() {
                                      _partySize--;
                                      _hasCheckedAvailability = false;
                                      _availableTables = [];
                                      _selectedTable = null;
                                    })
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: Colors.red,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$_partySize',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _partySize < AppConstants.maxPartySize
                                ? () => setState(() {
                                      _partySize++;
                                      _hasCheckedAvailability = false;
                                      _availableTables = [];
                                      _selectedTable = null;
                                    })
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: Colors.green,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Range: ${AppConstants.minPartySize} - ${AppConstants.maxPartySize} guests',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _specialRequestsController,
                      decoration: const InputDecoration(
                        labelText: 'Special Requests (Optional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text(
                      '🪑 Table Selection',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (!_hasCheckedAvailability)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Click "Check Availability" to see available tables',
                          style: TextStyle(fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else if (_availableTables.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red, size: 32),
                            SizedBox(height: 8),
                            Text(
                              'No tables available',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Try different time or reduce party size',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green.shade200),
                            ),
                            child: Text(
                              '✅ ${_availableTables.length} table(s) available',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Select a table:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          ...(_availableTables.map((table) {
                            final isSelected = _selectedTable?.id == table.id;
                            final isCurrentTable = table.id == widget.reservation.tableId;
                            final isRecommended = _availableTables.first.id == table.id;
                            
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedTable = table;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? Colors.blue.shade100 
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isSelected 
                                          ? Colors.blue 
                                          : Colors.grey.shade300,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isSelected 
                                            ? Icons.check_circle 
                                            : Icons.radio_button_unchecked,
                                        color: isSelected 
                                            ? Colors.blue 
                                            : Colors.grey,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  'Table ${table.tableNumber}',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                    color: isSelected 
                                                        ? Colors.blue.shade900 
                                                        : Colors.black,
                                                  ),
                                                ),
                                                if (isCurrentTable) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.blue,
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                    child: const Text(
                                                      'CURRENT',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ] else if (isRecommended) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.orange,
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                    child: const Text(
                                                      'BEST FIT',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Capacity: ${table.capacity} guests',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey.shade700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList()),
                        ],
                      ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: isLoading ? null : _checkAvailability,
                      icon: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.search),
                      label: const Text('Check Availability'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: isLoading || !_hasCheckedAvailability || 
                          (!_isAvailable && widget.reservation.status != ReservationStatus.waitlist) ||
                          (_isAvailable && _selectedTable == null)
                          ? null
                          : _updateReservation,
                      icon: const Icon(Icons.check_circle),
                      label: Text(
                        _isAvailable && _selectedTable != null && widget.reservation.status == ReservationStatus.waitlist
                            ? 'Confirm & Assign Table'
                            : 'Update Reservation'
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: _isAvailable && widget.reservation.status == ReservationStatus.waitlist
                            ? Colors.orange
                            : Colors.green,
                        foregroundColor: Colors.white,
                      ),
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
