// This reusable widget displays individual vehicle information.
// It shows the vehicle details and daily rental rate,
// with a Book button for customers to proceed with a booking.
import 'package:material_ui/material_ui.dart';

class VehicleCard extends StatelessWidget {
  final Map<String, Object?> vehicle;
  final VoidCallback? onBook;

  const VehicleCard({
    super.key,
    required this.vehicle,
    this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final rate = (vehicle['daily_rate'] as num).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Row(
          children: [
            // Vehicle icon.
            const Icon(
              Icons.directions_car,
              size: 44,
            ),

            const SizedBox(width: 14),

            // Display vehicle information.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${vehicle['make']} ${vehicle['model']}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),

                  Text(
                    '${vehicle['year']} • ${vehicle['plate']}',
                  ),

                  Text(
                    'OMR ${rate.toStringAsFixed(2)} per day',
                  ),],),),

            // Display the booking button when a callback is provided.
            if (onBook != null)
              FilledButton(
                onPressed: onBook,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF10115D), // Navy button
                  foregroundColor: Color(0xFFFF6B6B), // Coral
                ),
                child: const Text('Book'),
              ),],),),);}}