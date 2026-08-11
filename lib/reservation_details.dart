// Import the required packages
import "dart:math";
import "package:flutter/material.dart";

class ReservationDetailsScreen extends StatelessWidget {
  // Function to get a random available table number
  int _getRandomTableNumber() {
    final random = Random();
    int tableNumber;
    do {
      tableNumber = random.nextInt(25) + 1;
    } while (tableNumber == 6); // skip table 6 its broken or reserved for staff
    return tableNumber;
  }

  const ReservationDetailsScreen({super.key});

  // Function to format the date to d/m/yyyy
  String _formatDate(DateTime? date) {
    if (date == null) return "-";
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    // Variables to hold the values passed in as arguments
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final int guests = (args != null && args['guests'] is int)
        ? args['guests'] as int
        : 1;
    final DateTime? date = (args != null && args['date'] is DateTime)
        ? args['date'] as DateTime
        : null;
    final TimeOfDay? time = (args != null && args['time'] is TimeOfDay)
        ? args['time'] as TimeOfDay
        : null;

    // Get a randome table number
    final int tableNumber = _getRandomTableNumber();

    return Scaffold(
      appBar: AppBar(
        title: Text("Review Reservation"),
        backgroundColor: Colors.deepPurple,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Your Reservation",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.people_rounded, color: Colors.deepPurple),
                  SizedBox(width: 8),
                  Text("Guests: $guests", style: TextStyle(fontSize: 16)),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today_rounded, color: Colors.deepPurple),
                  SizedBox(width: 8),
                  Text("date: $date", style: TextStyle(fontSize: 16)),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.access_time_rounded, color: Colors.deepPurple),
                  SizedBox(width: 8),
                  Text("Time: $time", style: TextStyle(fontSize: 16)),
                ],
              ),
              SizedBox(height: 16.0,),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.shade100.withOpacity(0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.table_restaurant,
                      color: Colors.green,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "reserved",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                        Text(
                          "Table Number: $tableNumber",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),



            ],
          ),
        ),
      ),
    );
  }
}