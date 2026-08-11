// Import the Flutter material package
import "dart:math";

import "package:flutter/material.dart";

class TimeInputScreen extends StatefulWidget {
  const TimeInputScreen({super.key});

  @override
  State<TimeInputScreen> createState() => _TimeInputScreenState();
}

class _TimeInputScreenState extends State<TimeInputScreen> {
  // Variables to be used
  TimeOfDay? _selectedTime;
  final TextEditingController _timeController = TextEditingController();
  int _guests = 1;
  DateTime? _selectedDate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      if (args['guests'] is int) {
        _guests = args['guests'];
      }
      if (args['date'] is DateTime) {
        _selectedDate = args['date'] as DateTime;
      }
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (!mounted) return;
    if (!context.mounted) return;

    if (picked != null && picked != _selectedTime) {
      // Validate time based on the operating hours
      if (_isValidTime(picked)) {
        _selectedTime = picked;
        _timeController.text = _selectedTime!.format(context);
      } else {
        // Show error message
        String errorMessage = _getTimeErrorMessage();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    }
  }

  // Method to validate booking times
  bool _isValidTime(TimeOfDay time) {
    if (_selectedDate == null) return false;

    int weekday = _selectedDate!.weekday;
    int hour = time.hour;
    int minutes = time.minute;

    // Monday - Firday
    if (weekday >= DateTime.monday && weekday <= DateTime.friday) {
      if (hour < 8 || (hour == 22 && minutes > 0) || hour > 22) return false;
    }

    // Saturday
    if (weekday == DateTime.saturday) {
      if (hour < 9 || (hour == 23 && minutes > 0) || hour > 23) return false;
    }

    if (weekday == DateTime.sunday) return false;

    return true;
  }

  // Method to display an apt error message
  String _getTimeErrorMessage() {
    if (_selectedDate == null) return "Please select a date first";

    int weekday = _selectedDate!.weekday;
    if (weekday >= DateTime.monday && weekday <= DateTime.friday) {
      return "Restaurant is open on monday - friday from 8 - 10";
    } else if (weekday == DateTime.saturday) {
      return "Restaurant is open on saturday from 9 - 11";
    } else if (weekday == DateTime.sunday) {
      return "Restaurant is closed on sundays";
    }
    return "invalid time selected";
  }

  @override
  void dispose() {
    super.dispose();
    _timeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("select Time"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Select a time",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12),
                if (_selectedDate != null)
                  Text(
                    "Date: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                    textAlign: TextAlign.center,
                  ),
                SizedBox(height: 12),
                TextField(
                  controller: _timeController,
                  decoration: InputDecoration(
                    labelText: "Time",
                    suffixIcon: IconButton(
                      onPressed: () => _selectTime(context),
                      icon: Icon(Icons.access_time_rounded),
                    ),
                    border: OutlineInputBorder(),
                  ),
                  readOnly: true,
                  onTap: () => _selectTime(context),
                ),
                SizedBox(height: 20),
                if (_selectedTime != null)
                  Text(
                    "selected: ${_selectedTime!.format(context)}",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    if (_selectedTime == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Please select a time")),
                      );
                      return;
                    }
                    Navigator.pushNamed(
                      context,
                      '/details',
                      arguments: {
                        "guests": _guests,
                        "date": _selectedDate,
                        "time": _selectedTime,
                      },
                    );
                  },
                  child: Text("Review Reservation"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
