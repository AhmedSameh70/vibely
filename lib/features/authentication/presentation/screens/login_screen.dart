
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../../../../app/routes/app_routes.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final Future<void> Function(ThemeMode mode) onSetTheme;
  final Rx<ThemeMode> currentTheme;

  const LoginScreen({
    super.key,
    required this.onToggleTheme,
    required this.onSetTheme,
    required this.currentTheme,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  late final AuthController authController;

  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }


  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await authController.signIn(
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      showMessage(
        authController.errorMessage.value ?? 'Login failed.',
      );
    }
  }


  Future<void> _resetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      showMessage('Please enter your email address first.');
      return;
    }

    final success = await authController.resetPassword(
      email: email,
    );

    if (!mounted) return;

    if (success) {
      showMessage(
        'Password reset email sent. Check your inbox.',
      );
    } else {
      showMessage(
        authController.errorMessage.value ??
            'Could not send password reset email.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Read the current theme directly from Flutter.
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? Colors.white
        : const Color(0xFF10233A);

    final secondaryColor = isDark
        ? Colors.white60
        : const Color(0xFF718096);

    const accentColor = Color(0xFF00CDBB);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [
              Color(0xFF071525),
              Color(0xFF0B2940),
              Color(0xFF061321),
            ]
                : const [
              Color(0xFFFFFFFF),
              Color(0xFFEAF3FF),
              Color(0xFFF7FAFF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 18,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Theme toggle button
                      Align(
                        alignment: Alignment.topRight,
                        child: PopupMenuButton<ThemeMode>(
                          tooltip: 'Choose appearance',
                          icon: Icon(
                            isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                            color: textColor,
                          ),
                          initialValue: widget.currentTheme.value,
                          onSelected: (ThemeMode mode) {
                            widget.onSetTheme(mode);
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: ThemeMode.light,
                              child: Row(
                                children: [
                                  const Icon(Icons.light_mode_rounded),
                                  const SizedBox(width: 12),
                                  const Text('Light'),
                                  const Spacer(),
                                  if (widget.currentTheme.value == ThemeMode.light)
                                    const Icon(Icons.check_rounded, color: accentColor),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: ThemeMode.dark,
                              child: Row(
                                children: [
                                  const Icon(Icons.dark_mode_rounded),
                                  const SizedBox(width: 12),
                                  const Text('Dark'),
                                  const Spacer(),
                                  if (widget.currentTheme.value == ThemeMode.dark)
                                    const Icon(Icons.check_rounded, color: accentColor),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: ThemeMode.system,
                              child: Row(
                                children: [
                                  const Icon(Icons.settings_brightness_rounded),
                                  const SizedBox(width: 12),
                                  const Text('System Default'),
                                  const Spacer(),
                                  if (widget.currentTheme.value == ThemeMode.system)
                                    const Icon(Icons.check_rounded, color: accentColor),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),


                      const SizedBox(height: 12),

                      // Vibely logo
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF103D4B)
                              : const Color(0xFFDCEEFF),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: const Icon(
                          Icons.forum_rounded,
                          size: 49,
                          color: accentColor,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        'Vibely',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Connect beyond messages.',
                        style: TextStyle(
                          fontSize: 15,
                          color: secondaryColor,
                        ),
                      ),

                      const SizedBox(height: 45),

                      // Welcome heading
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Welcome Back!',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Sign in to continue your conversations.',
                          style: TextStyle(
                            fontSize: 14,
                            color: secondaryColor,
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Email field
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.email_outlined),
                          hintText: 'Email address',
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Please enter your email.';
                          }

                          if (!GetUtils.isEmail(value.trim())) {
                            return 'Please enter a valid email.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      // Password field
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _signIn(),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                          ),
                          hintText: 'Password',
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword =
                                !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      // Forgot password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _resetPassword,
                          child: const Text('Forgot Password?'),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Sign in button
                      Obx(
                            () => SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: FilledButton(
                            onPressed:
                            authController.isLoading.value
                                ? null
                                : _signIn,
                            style: FilledButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor:
                              const Color(0xFF06202A),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(16),
                              ),
                            ),
                            child: authController.isLoading.value
                                ? const SizedBox(
                              width: 23,
                              height: 23,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF06202A),
                              ),
                            )
                                : const Text(
                              'Sign In',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Divider
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: secondaryColor.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                            ),
                            child: Text(
                              'Or continue with',
                              style: TextStyle(
                                color: secondaryColor,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: secondaryColor.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Google and Apple buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                showMessage(
                                  'Google sign-in will be available soon.',
                                );
                              },
                              icon: const Icon(
                                Icons.g_mobiledata,
                                size: 28,
                              ),
                              label: const Text('Google'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: textColor,
                                side: BorderSide(
                                  color: secondaryColor.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                                minimumSize: const Size(0, 52),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                showMessage(
                                  'Apple sign-in will be available soon.',
                                );
                              },
                              icon: const Icon(
                                Icons.apple,
                                size: 25,
                              ),
                              label: const Text('Apple'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: textColor,
                                side: BorderSide(
                                  color: secondaryColor.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                                minimumSize: const Size(0, 52),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 35),

                      // Sign up navigation
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: TextStyle(
                              color: secondaryColor,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Get.toNamed(AppRoutes.register);
                            },
                            child: const Text(
                              'Sign Up',
                              style: TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
