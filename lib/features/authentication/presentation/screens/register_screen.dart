
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AuthController authController;

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Validates the username format.
  bool _isValidUsername(String username) {
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]{3,20}$');
    return usernameRegex.hasMatch(username);
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final username = _usernameController.text.trim();

    if (!_isValidUsername(username)) {
      Get.snackbar(
        'Invalid Username',
        'Use 3–20 letters, numbers, or underscores.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Username will be connected to the registration flow in the next step.
    final success = await authController.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      displayName: _nameController.text.trim(),
      username: _usernameController.text.trim().toLowerCase(),
    );

    if (!mounted) return;

    if (success) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.snackbar(
        'Registration Failed',
        authController.errorMessage.value ?? 'Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),

                const Text(
                  'Join Vibely',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text('Create your account to get started.'),

                const SizedBox(height: 32),

                AuthTextField(
                  controller: _nameController,
                  hintText: 'Full name',
                ),

                const SizedBox(height: 16),

                AuthTextField(
                  controller: _usernameController,
                  hintText: 'Username',
                ),

                const SizedBox(height: 8),

                Text(
                  '3–20 characters. Letters, numbers, and underscores only.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),

                const SizedBox(height: 16),

                AuthTextField(
                  controller: _emailController,
                  hintText: 'Email address',
                ),

                const SizedBox(height: 16),

                AuthTextField(
                  controller: _passwordController,
                  hintText: 'Password',
                  obscureText: true,
                ),

                const SizedBox(height: 24),

                Obx(
                      () => AuthButton(
                    text: 'Create Account',
                    isLoading: authController.isLoading.value,
                    onPressed: _register,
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
