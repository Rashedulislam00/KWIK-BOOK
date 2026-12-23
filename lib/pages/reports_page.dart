// This page displays summary reports about the rental system.
// It retrieves the total number of bookings and rental revenue
// from the database and allows administrators to refresh the report.
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  Map<String, dynamic>? report;

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  // Retrieve report information from SQLite.
  Future<void> loadReport() async {
    final result = await DatabaseHelper.instance.getReport();

    if (!mounted) return;

    setState(() {
      report = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),

      body: report == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Rental Reports',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // Display the total number of bookings.
            Card(
              child: ListTile(
                leading: const Icon(Icons.book_online),
                title: const Text('Total Bookings'),
                subtitle: Text(
                  '${report!['booking_count']}',
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),

            // Display the total rental revenue.
            Card(
              child: ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Total Revenue'),
                subtitle: Text(
                  'OMR ${report!['revenue']}',
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: loadReport,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh Report'),
            ),],),),);}}