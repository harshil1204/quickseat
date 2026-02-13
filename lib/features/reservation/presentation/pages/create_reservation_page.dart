import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../tables/domain/entities/table.dart';
import '../../domain/entities/reservation.dart';
import '../bloc/reservation_bloc.dart';

class CreateReservationPage extends StatefulWidget {
  final String? userId;

  const CreateReservationPage({super.key, this.userId});

  @override
  State<CreateReservationPage> createState() => _CreateReservationPageState();
}

class _CreateReservationPageState extends State<CreateReservationPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specialRequestsController = TextEditingController();
  
  DateTime? _selectedDate;
  TimeOfDay? _selectedStartTime;
  TimeOfDay? _selectedEndTime;
  int _partySize = 2;
  bool _isAvailable = false;
  bool _hasCheckedAvailability = false;
  List<RestaurantTable> _availableTables = [];
  RestaurantTable? _selectedTable;
  bool _canAddToWaitlist = false;
  bool _addToWaitlist = false;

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
      initialDate: today.add(const Duration(days: 1)),
      firstDate: today, // Start from today, not past dates
      lastDate: today.add(const Duration(days: 90)),
    );

    if (date != null && mounted) {
      setState(() {
        _selectedDate = date;
        _hasCheckedAvailability = false;
        _availableTables = [];
        _selectedTable = null;
        _canAddToWaitlist = false;
        _addToWaitlist = false;
      });
    }
  }

  Future<void> _selectStartTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 18, minute: 0),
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
        _canAddToWaitlist = false;
        _addToWaitlist = false;
      });
    }
  }

  Future<void> _selectEndTime() async {
    if (_selectedStartTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select start time first')),
      );
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: (_selectedStartTime!.hour + 1) % 24,
        minute: _selectedStartTime!.minute,
      ),
    );

    if (time != null && mounted) {
      // Validate end time is after start time
      final startMinutes = _selectedStartTime!.hour * 60 + _selectedStartTime!.minute;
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
        _canAddToWaitlist = false;
        _addToWaitlist = false;
      });
    }
  }

  DateTime? get _startDateTime {
    if (_selectedDate == null || _selectedStartTime == null) return null;
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedStartTime!.hour,
      _selectedStartTime!.minute,
    );
  }

  DateTime? get _endDateTime {
    if (_selectedDate == null || _selectedEndTime == null) return null;
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedEndTime!.hour,
      _selectedEndTime!.minute,
    );
  }

  void _checkAvailability() async {
    final startTime = _startDateTime;
    final endTime = _endDateTime;
    
    if (startTime == null || endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date, start time, and end time')),
      );
      return;
    }

    // Validate that start time is not in the past
    final now = DateTime.now();
    if (startTime.isBefore(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot create reservation for past time. Please select a future time.'),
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

    // Trigger BLoC event to check availability
    context.read<ReservationBloc>().add(
      CheckTableAvailabilityEvent(
        startTime: startTime,
        endTime: endTime,
        partySize: _partySize,
      ),
    );
  }

  void _createReservation() async {
    if (!_formKey.currentState!.validate()) return;
    
    final startTime = _startDateTime;
    final endTime = _endDateTime;
    
    if (startTime == null || endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date, start time, and end time')),
      );
      return;
    }
    
    if (!_hasCheckedAvailability) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please check availability first')),
      );
      return;
    }

    // Determine status based on availability and waitlist checkbox
    ReservationStatus status;
    String tableId;
    int tableNumber;
    
    if (_isAvailable && _selectedTable != null) {
      // Tables available - create confirmed reservation
      status = ReservationStatus.confirmed;
      tableId = _selectedTable!.id;
      tableNumber = _selectedTable!.tableNumber;
    } else if (_canAddToWaitlist && _addToWaitlist) {
      // No tables available but party size matches - add to waitlist
      status = ReservationStatus.waitlist;
      tableId = 'waitlist';
      tableNumber = 0;
    } else {
      // Cannot create reservation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _canAddToWaitlist 
              ? 'Please check "Add to Waitlist" to continue'
              : 'No tables available for this party size',
          ),
        ),
      );
      return;
    }

    final reservation = Reservation(
      id: const Uuid().v4(),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      dateTime: startTime,
      partySize: _partySize,
      tableId: tableId,
      tableNumber: tableNumber,
      status: status,
      specialRequests: _specialRequestsController.text.trim().isEmpty
          ? null
          : _specialRequestsController.text.trim(),
      createdBy: widget.userId ?? 'unknown',
      createdAt: DateTime.now(),
      startDateTime: startTime,
      endDateTime: endTime,
    );

    context.read<ReservationBloc>().add(CreateReservationEvent(reservation));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Reservation'),
      ),
      body: SafeArea(
        child: BlocConsumer<ReservationBloc, ReservationState>(
          listener: (context, state) {
            if (state is ReservationCreated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reservation created successfully!')),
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
                _selectedTable = state.availableTables.isNotEmpty 
                    ? state.availableTables.first 
                    : null;
                _canAddToWaitlist = state.canAccommodatePartySize && state.availableTables.isEmpty;
                _addToWaitlist = false;
              });

              if (state.availableTables.isEmpty) {
                if (state.canAccommodatePartySize) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No tables available, but you can add to waitlist'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No tables available for this party size'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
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
                      'Reservation Time',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      title: Text(_selectedDate == null
                          ? 'Select Reservation Date'
                          : '${DateFormat('MMM dd, yyyy').format(_selectedDate!)}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _selectDate,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                      tileColor: _selectedDate != null ? Colors.green.shade50 : null,
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      title: Text(_selectedStartTime == null
                          ? 'Select Start Time'
                          : _selectedStartTime!.format(context)),
                      subtitle: Text(
                        'Opening Hours: ${AppConstants.openingHour}:00 AM - ${AppConstants.closingHour}:00 PM',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                      trailing: const Icon(Icons.access_time),
                      onTap: _selectStartTime,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                      tileColor: _selectedStartTime != null ? Colors.green.shade50 : null,
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      title: Text(_selectedEndTime == null
                          ? 'Select End Time'
                          : _selectedEndTime!.format(context)),
                      subtitle: _selectedStartTime != null && _selectedEndTime != null
                          ? Text(
                              'Duration: ${_selectedEndTime!.hour * 60 + _selectedEndTime!.minute - (_selectedStartTime!.hour * 60 + _selectedStartTime!.minute)} minutes',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            )
                          : null,
                      trailing: const Icon(Icons.access_time),
                      onTap: _selectEndTime,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: BorderSide(color: Colors.grey.shade400),
                      ),
                      tileColor: _selectedEndTime != null ? Colors.green.shade50 : null,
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
                                      _canAddToWaitlist = false;
                                      _addToWaitlist = false;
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
                                      _canAddToWaitlist = false;
                                      _addToWaitlist = false;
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
                      'Table Selection',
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _canAddToWaitlist ? Colors.orange.shade50 : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _canAddToWaitlist ? Colors.orange.shade200 : Colors.red.shade200,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  _canAddToWaitlist ? Icons.hourglass_empty : Icons.error_outline,
                                  color: _canAddToWaitlist ? Colors.orange : Colors.red,
                                  size: 32,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'No tables available',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _canAddToWaitlist ? Colors.orange.shade900 : Colors.red,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _canAddToWaitlist
                                      ? 'But we can accommodate your party size'
                                      : 'No tables can accommodate this party size',
                                  style: const TextStyle(fontSize: 12),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          if (_canAddToWaitlist) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'Waitlist Available',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'We have tables that can accommodate your party size, but they are currently booked. You can join the waitlist and we\'ll notify you when a table becomes available.',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(height: 12),
                                  CheckboxListTile(
                                    value: _addToWaitlist,
                                    onChanged: (value) {
                                      setState(() {
                                        _addToWaitlist = value ?? false;
                                      });
                                    },
                                    title: const Text(
                                      'Add to Waitlist',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: const Text(
                                      'I want to be added to the waiting list',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    controlAffinity: ListTileControlAffinity.leading,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: Colors.orange,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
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
                              '${_availableTables.length} table(s) available',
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
                                                if (isRecommended) ...[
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
                          (!_isAvailable && !(_canAddToWaitlist && _addToWaitlist)) ||
                          (_isAvailable && _selectedTable == null)
                          ? null
                          : _createReservation,
                      icon: const Icon(Icons.check_circle),
                      label: Text(_canAddToWaitlist && _addToWaitlist && !_isAvailable
                          ? 'Add to Waitlist'
                          : 'Confirm Reservation'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: _canAddToWaitlist && _addToWaitlist && !_isAvailable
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
