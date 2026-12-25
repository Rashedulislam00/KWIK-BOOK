// This page allows registered customers and administrators to log in.
// It validates the entered email and password and checks the details
// against the database before directing users to their respective dashboards.
import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';
import 'admin_dashboard.dart';
import 'customer_home_page.dart';
import 'register_page.dart';
import 'package:flutter/services.dart' as services;
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers retrieve the text entered by the user.
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    // Release controllers when the page is closed.
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Validate the form and check the user's login details.
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final user = await DatabaseHelper.instance.login(
        _email.text,
        _password.text,
      );

      if (!mounted) return;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Incorrect email or password.'),
          ),
        );
        return;
      }

      final id = user['id'] as int;
      final name = user['name'] as String;
      final role = user['role'] as String;

      // Direct administrators and customers to different pages.
      final page = role == 'admin'
          ? AdminDashboard(userId: id)
          : CustomerHomePage(
        userId: id,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => page),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }}}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KWIK BOOK'),
        actions: [
          IconButton(
            tooltip: 'Close application',
            icon: const Icon(
              Icons.close,
              color: Color(0xFFFF6B6B),
            ),
            onPressed: () {
              services.SystemNavigator.pop();
            },),],
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),

            child: Form(
              key: _formKey,

              child: Column(
                children: [
                  const Icon(
                    Icons.directions_car,
                    size: 72,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Welcome to Auto Rentals',
                    style: Theme.of(context).textTheme.titleLarge,

                  ),

                  const SizedBox(height: 24),

                  // Email input field.
                  TextFormField(
                    controller: _email,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || !value.contains('@')) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },),
                  const SizedBox(height: 12),
                  // Password input field.
                  TextFormField(
                    controller: _password,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter your password';
                      }
                      return null;
                    },),
                  const SizedBox(height: 20),
                  // Login button.
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _loading ? null : _login,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF10115D), // Navy
                          foregroundColor: Color(0xFFFF6B6B), // Coral
                        ),
                      child: Text(
                        _loading ? 'Please wait...' : 'Login',
                      )),),
                  // Navigate to the registration page.
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterPage(),
                        ),);},
                    child: const Text(
                      'Create a customer account',
                      style: TextStyle(
                        color: Color(0xFFFF6B6B),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),),),],),
            ),),
        ),),);}}