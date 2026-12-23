// This page displays the vehicles available for rent to customers.
// Customers can view vehicle details, proceed with bookings,
// edit their profile, view their bookings and log out.
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';
import '../widgets/vehicle_card.dart';
import 'booking_page.dart';
import 'my_bookings_page.dart';
import 'login_page.dart';

class CustomerHomePage extends StatefulWidget {
  final int userId;

  const CustomerHomePage({
    super.key,
    required this.userId,
  });

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  List<Map<String, dynamic>> vehicles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadVehicles();
  }

  // Load available vehicles from the database.
  Future<void> loadVehicles() async {
    final result = await DatabaseHelper.instance.getVehicles();

    if (!mounted) return;

    setState(() {
      vehicles = result;
      isLoading = false;
    });
  }

  // Open the profile editing dialog.
  Future<void> editProfile() async {
    final user =
    await DatabaseHelper.instance.getUserById(widget.userId);

    if (!mounted) return;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User details not found.')),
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
          title: const Text('Edit Profile'),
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
              child: const Text('Save Changes'),
            ),],);},);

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
    );}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Rentals - Customer'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.person),
            onPressed: editProfile,
          ),
          IconButton(
            tooltip: 'My Bookings',
            icon: const Icon(Icons.book_online),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MyBookingsPage(userId: widget.userId),
                ),
              );},),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: loadVehicles,
        child: vehicles.isEmpty
            ? ListView(
          children: const [
            SizedBox(height: 150),
            Center(child: Text('No vehicles available.')),
          ],)
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: vehicles.length,
          itemBuilder: (context, index) {
            final vehicle = vehicles[index];

            return VehicleCard(
              vehicle: vehicle,
              onBook: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingPage(
                      userId: widget.userId,
                      vehicle: vehicle,
                    ),),);},);
            },),),);}}