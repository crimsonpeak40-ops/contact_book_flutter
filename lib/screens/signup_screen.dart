import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'contact_list_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Password strength state
  String _passwordStrength = '';
  Color _strengthColor = Colors.red;
  double _strengthValue = 0.0;  // for progress bar (0 to 1)

  void _checkPasswordStrength(String password) {
    if (password.isEmpty) {
      _passwordStrength = '';
      _strengthValue = 0.0;
      return;
    }

    int strength = 0;
    String message = '';

    if (password.length >= 8) strength += 1;
    if (password.contains(RegExp(r'[A-Z]'))) strength += 1;
    if (password.contains(RegExp(r'[0-9]'))) strength += 1;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 1;

    switch (strength) {
      case 0:
      case 1:
        message = 'Weak';
        _strengthColor = Colors.red;
        _strengthValue = 0.25;
        break;
      case 2:
        message = 'Medium';
        _strengthColor = Colors.orange;
        _strengthValue = 0.5;
        break;
      case 3:
        message = 'Good';
        _strengthColor = Colors.yellow[700]!;
        _strengthValue = 0.75;
        break;
      case 4:
        message = 'Strong';
        _strengthColor = Colors.green;
        _strengthValue = 1.0;
        break;
    }

    setState(() {
      _passwordStrength = message;
    });
  }

  Future<void> _signup() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    if (_strengthValue < 0.75) {  // Minimum "Good" required
      setState(() => _error = 'Password is not strong enough');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.signUp(email, password);

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ContactListScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'This email is already registered. Try a different email.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Icon(Icons.person_add_alt_1, size: 100, color: Colors.indigo),
              const SizedBox(height: 24),
              const Text(
                'Join Cloud Contacts',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
              const SizedBox(height: 48),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'yourname@gmail.com',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                onChanged: _checkPasswordStrength,  // Real-time check
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'At least 8 characters with number & symbol',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              // Password Strength Indicator
              if (_passwordStrength.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Password strength: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(_passwordStrength, style: TextStyle(color: _strengthColor, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: _strengthValue,
                      backgroundColor: Colors.grey[300],
                      color: _strengthColor,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Use 8+ characters with uppercase, number & symbol for strong password',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
              if (_error != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading || _strengthValue < 0.75 ? null : _signup,  // Button disable if weak
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Create Account', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}