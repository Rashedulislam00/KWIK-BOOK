// This page allows customers to book their selected vehicle.
// It calculates the rental cost based on the selected dates,
// including applicable discounts and VAT, before confirming the booking.
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';

class BookingPage extends StatefulWidget {
  final int userId;
  final Map<String, dynamic> vehicle;

  const BookingPage({
    super.key,
    required this.userId,
    required this.vehicle,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? startDate;
  DateTime? endDate;

  // Select the rental start or end date.
  Future<void> selectDate(bool isStart) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selected != null) {
      setState(() {
        if (isStart) {
          startDate = selected;
          endDate = null;
        } else {
          endDate = selected;
        }});}}

  // Calculate rental days, discount, VAT and final cost.
  Map<String, double> calculateCost() {
    if (startDate == null || endDate == null) {
      return {
        'days': 0,
        'subtotal': 0,
        'discount': 0,
        'vat': 0,
        'total': 0,
      };
    }

    final days = endDate!.difference(startDate!).inDays + 1;
    final rate = (widget.vehicle['daily_rate'] as num).toDouble();

    final subtotal = rate * days;

    // Apply a 20% discount for rentals of 7 days or more.
    final discount = days >= 7 ? subtotal * 0.20 : 0.0;

    // Calculate 5% VAT after applying the discount.
    final vat = (subtotal - discount) * 0.05;

    final total = subtotal - discount + vat;

    return {
      'days': days.toDouble(),
      'subtotal': subtotal,
      'discount': discount,
      'vat': vat,
      'total': total,
    };
  }

  // Save the booking in SQLite.
  Future<void> confirmBooking() async {
    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select both rental dates.')),
      );
      return;
    }

    if (endDate!.isBefore(startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date must be after start date.')),
      );
      return;
    }

    final cost = calculateCost();

    try {
      await DatabaseHelper.instance.addBooking(
        userId: widget.userId,
        vehicleId: widget.vehicle['id'],
        start: startDate!,
        end: endDate!,
        days: cost['days']!.toInt(),
        subtotal: cost['subtotal']!,
        discount: cost['discount']!,
        vat: cost['vat']!,
        total: cost['total']!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking completed successfully.')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking failed: $e')),
      );}}

  @override
  Widget build(BuildContext context) {
    final cost = calculateCost();

    return Scaffold(
      appBar: AppBar(title: const Text('Book Vehicle')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              '${widget.vehicle['make']} ${widget.vehicle['model']}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),),

            Text('Daily Rate: OMR ${widget.vehicle['daily_rate']}'),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => selectDate(true),
              child: Text(
                startDate == null
                    ? 'Select Start Date'
                    : 'Start: ${startDate!.toString().split(' ')[0]}',
              ),),

            ElevatedButton(
              onPressed: startDate == null
                  ? null
                  : () => selectDate(false),
              child: Text(
                endDate == null
                    ? 'Select End Date'
                    : 'End: ${endDate!.toString().split(' ')[0]}',
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Rental Cost Summary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            Text('Rental Days: ${cost['days']!.toInt()}'),
            Text('Subtotal: OMR ${cost['subtotal']!.toStringAsFixed(2)}'),
            Text('Discount: OMR ${cost['discount']!.toStringAsFixed(2)}'),
            Text('VAT (5%): OMR ${cost['vat']!.toStringAsFixed(2)}'),

            const Divider(),

            Text(
              'Total: OMR ${cost['total']!.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: confirmBooking,
              child: const Text('Confirm Booking'),
            ),

            // Reset the selected dates.
            OutlinedButton(
              onPressed: () {
                setState(() {
                  startDate = null;
                  endDate = null;
                });},
              child: const Text('Reset'),
            ),],),),);}}