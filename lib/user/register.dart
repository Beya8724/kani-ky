import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  // --- Controllers and State ---
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool isLoading = false;

  // Supabase client instance
  final supabase = Supabase.instance.client;

  // --- Core Registration Logic ---
  Future<void> _registerUser() async {
    // 1. Basic validation
    if (nameCtrl.text.isEmpty || emailCtrl.text.isEmpty || passCtrl.text.isEmpty) {
      _showSnackBar('Please fill in all fields.', isError: true);
      return;
    }

    setState(() => isLoading = true);

    try {
      // 2. 🚀 SIGN UP USER AND PASS FULL NAME AS METADATA
      // The Supabase trigger will use this 'data' field (raw_user_meta_data)
      // to populate the 'full_name' column in your public 'users' table.
      final AuthResponse response = await supabase.auth.signUp(
        email: emailCtrl.text.trim(),
        password: passCtrl.text.trim(),
        data: {'full_name': nameCtrl.text.trim()}, // 👈 Crucial change here
      );

      if (response.user != null) {
        // Success: User is created in auth.users, and the trigger handles public.users insertion.
        _showSnackBar('Registration successful! Please check your email for confirmation.', isError: false);
        Navigator.pop(context); // Go back to the login screen
      } else if (response.session == null) {
        // This usually means email confirmation is required, and the user hasn't automatically logged in.
        _showSnackBar('Account created. Check your email to confirm your registration.', isError: false);
        Navigator.pop(context);
      } else {
        // Fallback for unexpected auth issues
        _showSnackBar('Registration failed: Please try again.', isError: true);
      }
    } on AuthException catch (e) {
      _showSnackBar('Error: ${e.message}', isError: true);
    } catch (e) {
      _showSnackBar('Unexpected error: $e', isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  // --- Utility Methods ---
  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon, {bool isPassword = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: const Color(0xFFD4A056)),
        filled: true,
        fillColor: Colors.black54,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  // --- Widget Lifecycle ---
  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  // --- Widget Build Method ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background/yes.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black87, BlendMode.darken),
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Sign Up for Brew Bliss',
                  style: TextStyle(
                    color: Color(0xFFD4A056),
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),
                _buildTextField(nameCtrl, 'Full Name', Icons.person),
                const SizedBox(height: 15),
                _buildTextField(emailCtrl, 'Email Address', Icons.email),
                const SizedBox(height: 15),
                _buildTextField(passCtrl, 'Password', Icons.lock, isPassword: true),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4A056),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: isLoading ? null : _registerUser,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text('Register', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Already have an account? Log in',
                    style: TextStyle(color: Color(0xFFD4A056), fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}