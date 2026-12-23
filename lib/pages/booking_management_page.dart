// This page allows administrators to view all customer bookings.
// It displays booking and customer information and allows administrators
// to update the status of each booking.
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';

class BookingManagementPage extends StatefulWidget {
  const BookingManagementPage({super.key});

  @override
  State<BookingManagementPage> createState() =>
      _BookingManagementPageState();
}

class _BookingManagementPageState extends State<BookingManagementPage> {
  List<Map<String, dynamic>> bookings = [];

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  // Retrieve all customer bookings from the database.
  Future<void> loadBookings() async {
    final result = await DatabaseHelper.instance.getBookings();

    if (!mounted) return;
    setState(() {
      bookings = result;
    });
  }

  // Update a booking's status.
  Future<void> changeStatus(int bookingId, String status) async {
    await DatabaseHelper.instance.updateBookingStatus(
      bookingId,
      status,
    );
    loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Management')),

      body: bookings.isEmpty
          ? const Center(child: Text('No bookings found.',
          style: TextStyle(
            fontSize: 18,
            color: Color(0xFF10115D),
            fontWeight: FontWeight.bold,)))
          : ListView.builder(
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];

          return Card(
            margin: const EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${booking['make']} ${booking['model']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),

                  Text('Customer: ${booking['username']}'),
                  Text('Start Date: ${booking['start_date']}'),
                  Text('End Date: ${booking['end_date']}'),
                  Text('Total: OMR ${booking['total']}'),

                  Text('Status: ${booking['status']}'),

                  const SizedBox(height: 10),

                  // Administrator can change the booking status.
                  DropdownButton<String>(
                    value: booking['status'],
                    items: const [
                      DropdownMenuItem(
                        value: 'Pending',
                        child: Text('Pending'),
                      ),
                      DropdownMenuItem(
                        value: 'Confirmed',
                        child: Text('Confirmed'),
                      ),
                      DropdownMenuItem(
                        value: 'Cancelled',
                        child: Text('Cancelled'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        changeStatus(booking['id'], value);
                      }},),],),),);
          },),);}}