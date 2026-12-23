// This page allows administrators to manage the available vehicles.
// It supports adding new vehicles, editing existing vehicle details
// and removing vehicles from the active vehicle list.
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';

class VehicleManagementPage extends StatefulWidget {
  const VehicleManagementPage({super.key});

  @override
  State<VehicleManagementPage> createState() =>
      _VehicleManagementPageState();
}

class _VehicleManagementPageState
    extends State<VehicleManagementPage> {
  List<Map<String, dynamic>> vehicles = [];

  final makeController = TextEditingController();
  final modelController = TextEditingController();
  final yearController = TextEditingController();
  final plateController = TextEditingController();
  final rateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadVehicles();
  }

  // Retrieve vehicles from SQLite.
  Future<void> loadVehicles() async {
    final result = await DatabaseHelper.instance.getVehicles();

    if (!mounted) return;

    setState(() {
      vehicles = result;
    });
  }

  // Display a form for adding or editing a vehicle.
  void showVehicleForm({Map<String, dynamic>? vehicle}) {
    final isEditing = vehicle != null;

    makeController.text = vehicle?['make'] ?? '';
    modelController.text = vehicle?['model'] ?? '';
    yearController.text = vehicle?['year']?.toString() ?? '';
    plateController.text = vehicle?['plate'] ?? '';
    rateController.text = vehicle?['daily_rate']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isEditing ? 'Update Vehicle' : 'Add Vehicle'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: makeController,
                  decoration: const InputDecoration(labelText: 'Make'),
                ),
                TextField(
                  controller: modelController,
                  decoration: const InputDecoration(labelText: 'Model'),
                ),
                TextField(
                  controller: yearController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Year'),
                ),
                TextField(
                  controller: plateController,
                  decoration: const InputDecoration(
                    labelText: 'Registration Number',
                  ),
                ),
                TextField(
                  controller: rateController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Daily Rate (OMR)',
                  ),),],),),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Check that all required fields are entered.
                if (makeController.text.trim().isEmpty ||
                    modelController.text.trim().isEmpty ||
                    yearController.text.trim().isEmpty ||
                    plateController.text.trim().isEmpty ||
                    rateController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please complete all fields.'),
                    ),
                  );
                  return;
                }

                final year = int.tryParse(yearController.text);
                final rate = double.tryParse(rateController.text);

                if (year == null || rate == null || rate <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter a valid year and daily rate.'),
                    ),
                  );
                  return;
                }

                try {
                  if (isEditing) {
                    await DatabaseHelper.instance.updateVehicle(
                      vehicle!['id'],
                      {
                        'make': makeController.text.trim(),
                        'model': modelController.text.trim(),
                        'year': year,
                        'plate': plateController.text.trim(),
                        'daily_rate': rate,
                      },
                    );
                  } else {
                    await DatabaseHelper.instance.addVehicle({
                      'make': makeController.text.trim(),
                      'model': modelController.text.trim(),
                      'year': year,
                      'plate': plateController.text.trim(),
                      'daily_rate': rate,
                    });
                  }

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  loadVehicles();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not save vehicle: $e')),
                  );
                }
              },
              child: const Text('Save'),
            ),],);},);}

  // Remove a vehicle after administrator confirmation.
  Future<void> removeVehicle(int id) async {

    // Ask the administrator to confirm before deleting.
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Vehicle'),
          content: const Text(
            'Are you sure you want to delete this vehicle?',
          ),
          actions: [
            // Cancel the deletion.
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            // Confirm the deletion.
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),],);},);

    // Stop if the administrator cancels.
    if (confirm != true) return;

    // Delete the selected vehicle from SQLite.
    await DatabaseHelper.instance.deleteVehicle(id);

    // Refresh the vehicle list.
    loadVehicles();

    // Display a success message.
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vehicle deleted successfully.'),
      ),);}

  @override
  void dispose() {
    makeController.dispose();
    modelController.dispose();
    yearController.dispose();
    plateController.dispose();
    rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vehicle Management')),

      floatingActionButton: FloatingActionButton(
        onPressed: () => showVehicleForm(),
        child: const Icon(Icons.add),
      ),

      body: vehicles.isEmpty
          ? const Center(child: Text('No vehicles available.'))
          : ListView.builder(
        itemCount: vehicles.length,
        itemBuilder: (context, index) {
          final vehicle = vehicles[index];

          return Card(
            child: ListTile(
              title: Text(
                '${vehicle['make']} ${vehicle['model']}',
              ),
              subtitle: Text(
                'Year: ${vehicle['year']} | '
                    'OMR ${vehicle['daily_rate']} per day',
              ),
              trailing: Wrap(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      showVehicleForm(vehicle: vehicle);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => removeVehicle(vehicle['id']),
                  ),],),),);},),);}}