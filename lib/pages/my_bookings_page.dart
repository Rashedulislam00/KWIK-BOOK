// This page displays the bookings made by the logged-in customer.
// It retrieves bookings using the customer's ID and shows
// the vehicle details, rental dates, total cost and booking status.
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';

class MyBookingsPage extends StatefulWidget {
  final int userId;

  const MyBookingsPage({
    super.key,
    required this.userId,
  });

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  late Future<List<Map<String, Object?>>> _bookings;

  @override
  void initState() {
    super.initState();

    // Retrieve only bookings associated with this customer ID.
    _bookings = DatabaseHelper.instance.getBookings(
      userId: widget.userId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
      ),

      body: FutureBuilder<List<Map<String, Object?>>>(
        future: _bookings,

        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final bookings = snapshot.data ?? [];

          if (bookings.isEmpty) {
            return const Center(
              child: Text('You have no bookings yet.',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF10115D),
                  fontWeight: FontWeight.bold,),
              ));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: bookings.length,

            itemBuilder: (context, index) {
              final booking = bookings[index];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.car_rental),

                  title: Text(
                    '${booking['make']} ${booking['model']}',
                  ),

                  subtitle: Text(
                    '${booking['start_date']} to ${booking['end_date']}\n'
                        'Total: OMR ${(booking['total'] as num).toStringAsFixed(2)}',
                  ),

                  isThreeLine: true,

                  // Display the current booking status.
                  trailing: Text(
                    booking['status'] as String,
                  ),),);},);},),);}}