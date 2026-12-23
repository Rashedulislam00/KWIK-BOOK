// This page provides the main dashboard for administrators.
// It allows administrators to manage vehicles, view and manage bookings,
// access rental reports, edit their profile and log out.
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';
import 'login_page.dart';
import 'vehicle_management_page.dart';
import 'booking_management_page.dart';
import 'reports_page.dart';

class AdminDashboard extends StatefulWidget {
  final int userId;

  const AdminDashboard({
    super.key,
    required this.userId,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {

  // Open the profile editing dialog.
  Future<void> editProfile() async {
    final user =
    await DatabaseHelper.instance.getUserById(widget.userId);

    if (!mounted) return;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admin details not found.')),
      );
      return;
    }

    final nameController =
    TextEditingController(text: user['name']?.toString() ?? '');

    final emailController =
    TextEditingController(text: user['email']?.toString() ?? '');

    final phoneController =
    TextEditingController(text: user['phone']?.toString() ?? '');

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Admin Profile'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                    ),
                    validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter your name'
                        : null,
                  ),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                    ),
                    validator: (value) {
                      if (value == null ||
                          !value.contains('@') ||
                          !value.contains('.')) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                    ),
                    validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter your phone number'
                        : null,
                  ),],),),),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                try {
                  await DatabaseHelper.instance.updateUser(
                    userId: widget.userId,
                    name: nameController.text.trim(),
                    email: emailController.text.trim(),
                    phone: phoneController.text.trim(),
                  );

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);

                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile updated successfully.'),
                    ),
                  );
                } catch (e) {
                  if (!dialogContext.mounted) return;
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text('Could not update profile: $e')),
                  );}},
              child: const Text('Save Changes'),),],);},);

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
  }

  // Log out and return to the login page.
  void logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Rentals - Admin'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.person),
            onPressed: editProfile,
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Admin Dashboard',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            // Open vehicle management.
            ElevatedButton.icon(
              icon: const Icon(Icons.directions_car),
              label: const Text('Manage Vehicles'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const VehicleManagementPage(),
                  ),);},),

            const SizedBox(height: 12),

            // Open booking management.
            ElevatedButton.icon(
              icon: const Icon(Icons.book_online),
              label: const Text('Manage Bookings'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookingManagementPage(),
                  ),);},),

            const SizedBox(height: 12),

            // Open reports.
            ElevatedButton.icon(
              icon: const Icon(Icons.bar_chart),
              label: const Text('View Reports'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReportsPage(),
                  ),
                );},),],),),);}}