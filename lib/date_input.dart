import 'package:flutter/material.dart';

class DateInputScreen extends StatefulWidget {
  final int guestCount;

  const DateInputScreen({super.key, this.guestCount = 1});

  @override
  State<DateInputScreen> createState() => _DateInputScreenState();
}

class _DateInputScreenState extends State<DateInputScreen> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime;
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  late int _guests;

  // Define working hours
  final TimeOfDay _openTime = const TimeOfDay(hour: 9, minute: 0);   // 9:00 AM
  final TimeOfDay _closeTime = const TimeOfDay(hour: 21, minute: 0); // 9:00 PM

  @override
  void initState() {
    super.initState();
    _guests = widget.guestCount;
    _dateController.text =
    "${_selectedDate.day} ${_getMonth(_selectedDate.month)} ${_selectedDate.year}";
  }

  Future<void> _pickDate() async {
    DateTime today = DateTime.now();
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      selectableDayPredicate: (date) {
        // Block Sundays (only Mon–Sat allowed)
        return date.weekday != DateTime.sunday;
      },
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
        _dateController.text =
        "${_getWeekday(pickedDate.weekday)}, ${pickedDate.day} ${_getMonth(pickedDate.month)} ${pickedDate.year}";
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _openTime,
    );

    if (picked != null) {
      // Check if within working hours
      if (_isWithinWorkingHours(picked)) {
        setState(() {
          _selectedTime = picked;
          _timeController.text = picked.format(context);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Please select a time between ${_openTime.format(context)} and ${_closeTime.format(context)}",
            ),
          ),
        );
      }
    }
  }

  bool _isWithinWorkingHours(TimeOfDay time) {
    final totalMinutes = time.hour * 60 + time.minute;
    final openMinutes = _openTime.hour * 60 + _openTime.minute;
    final closeMinutes = _closeTime.hour * 60 + _closeTime.minute;
    return totalMinutes >= openMinutes && totalMinutes <= closeMinutes;
  }

  String _getWeekday(int weekday) {
    return [
      "Monday", "Tuesday", "Wednesday", "Thursday",
      "Friday", "Saturday", "Sunday"
    ][weekday - 1];
  }

  String _getMonth(int month) {
    return [
      "January", "February", "March", "April", "May", "June",
      "July", "August", "September", "October", "November", "December"
    ][month - 1];
  }

  void _bookTable() {
    if (_selectedDate.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a valid date.")),
      );
      return;
    }

    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a time.")),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      '/time',
      arguments: {
        'guest': _guests,
        'date': _selectedDate,
        'time': _selectedTime!.format(context),
      },
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Restaurant Booking")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Date input
            GestureDetector(
              onTap: _pickDate,
              child: AbsorbPointer(
                child: TextField(
                  controller: _dateController,
                  decoration: InputDecoration(
                    hintText: "Choose a date",
                    prefixIcon: const Icon(Icons.calendar_today_rounded, color: Colors.deepPurple),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Time input
            GestureDetector(
              onTap: _pickTime,
              child: AbsorbPointer(
                child: TextField(
                  controller: _timeController,
                  decoration: InputDecoration(
                    hintText: "Choose a time",
                    prefixIcon: const Icon(Icons.access_time, color: Colors.deepPurple),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Show selected date & time
            Text(
              "Selected: ${_getWeekday(_selectedDate.weekday)}, "
                  "${_selectedDate.day} ${_getMonth(_selectedDate.month)} ${_selectedDate.year}"
                  "${_selectedTime != null ? " at ${_selectedTime!.format(context)}" : ""}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),

            // Guests selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Guests", style: TextStyle(fontSize: 18)),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () {
                        if (_guests > 1) {
                          setState(() => _guests--);
                        }
                      },
                    ),
                    Text("$_guests",
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => setState(() => _guests++),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Next button
            ElevatedButton(
              onPressed: _bookTable,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text("Confirm Booking"),
            ),
          ],
        ),
      ),
    );
  }
}
