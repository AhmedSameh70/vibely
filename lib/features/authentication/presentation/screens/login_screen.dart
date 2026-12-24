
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

  static const Color deepPurple = Color(0xFF190039);
  static const Color violet = Color(0xFF7625F5);
  static const Color lavender = Color(0xFFD28BFF);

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
        backgroundColor: const Color(0xFF33206B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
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
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? Colors.white
        : const Color(0xFF251344);

    final secondaryColor = isDark
        ? Colors.white70
        : const Color(0xFF766B87);

    final cardColor = isDark
        ? const Color(0xFF28164A)
        : const Color(0xFFFFFEFF);

    final fieldColor = isDark
        ? const Color(0xFF352252)
        : const Color(0xFFF8F5FC);

    return Scaffold(
      backgroundColor: deepPurple,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          const Positioned.fill(
            child: _LoginBackground(),
          ),

          SafeArea(
            top: true,
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 680;

                return Column(
                  children: [
                    // Branding section
                    SizedBox(
                      height: compact ? 145 : 175,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: compact ? 62 : 76,
                            height: compact ? 62 : 76,
                            child: CustomPaint(
                              painter: _LoginLogoPainter(),
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Vibely',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 29,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Connect beyond messages.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(
                                alpha: 0.75,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Full-width login surface
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(28),
                            topRight: Radius.circular(28),
                          ),
                          border: Border(
                            top: BorderSide(
                              color: lavender.withValues(
                                alpha: 0.45,
                              ),
                              width: 1.2,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            22,
                            compact ? 17 : 21,
                            22,
                            compact ? 8 : 12,
                          ),
                          child: LayoutBuilder(
                            builder: (context, formConstraints) {
                              final keyboardVisible =
                                  MediaQuery.of(context).viewInsets.bottom > 0;

                              return SingleChildScrollView(
                                physics: keyboardVisible
                                    ? const ClampingScrollPhysics()
                                    : const NeverScrollableScrollPhysics(),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: formConstraints.maxHeight,
                                  ),
                                  child: Form(
                                    key: _formKey,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Welcome Back!',
                                          style: TextStyle(
                                            fontSize: compact ? 22 : 25,
                                            fontWeight: FontWeight.w700,
                                            color: textColor,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          'Sign in to continue your conversations.',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: secondaryColor,
                                          ),
                                        ),

                                        SizedBox(
                                          height: compact ? 13 : 17,
                                        ),

                                        _fieldLabel(
                                          'EMAIL ADDRESS',
                                          secondaryColor,
                                        ),

                                        const SizedBox(height: 6),

                                        TextFormField(
                                          controller: emailController,
                                          keyboardType:
                                          TextInputType.emailAddress,
                                          textInputAction:
                                          TextInputAction.next,
                                          style: TextStyle(
                                            color: textColor,
                                          ),
                                          decoration: _fieldDecoration(
                                            hint: 'Enter your email',
                                            icon: Icons.email_outlined,
                                            fillColor: fieldColor,
                                            secondaryColor: secondaryColor,
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Please enter your email.';
                                            }

                                            if (!GetUtils.isEmail(
                                              value.trim(),
                                            )) {
                                              return 'Please enter a valid email.';
                                            }

                                            return null;
                                          },
                                        ),

                                        SizedBox(
                                          height: compact ? 11 : 15,
                                        ),

                                        _fieldLabel(
                                          'PASSWORD',
                                          secondaryColor,
                                        ),

                                        const SizedBox(height: 6),

                                        TextFormField(
                                          controller: passwordController,
                                          obscureText: obscurePassword,
                                          textInputAction:
                                          TextInputAction.done,
                                          onFieldSubmitted: (_) => _signIn(),
                                          style: TextStyle(
                                            color: textColor,
                                          ),
                                          decoration: _fieldDecoration(
                                            hint: 'Enter your password',
                                            icon:
                                            Icons.lock_outline_rounded,
                                            fillColor: fieldColor,
                                            secondaryColor: secondaryColor,
                                          ).copyWith(
                                            suffixIcon: IconButton(
                                              onPressed: () {
                                                setState(() {
                                                  obscurePassword =
                                                  !obscurePassword;
                                                });
                                              },
                                              icon: Icon(
                                                obscurePassword
                                                    ? Icons
                                                    .visibility_off_outlined
                                                    : Icons
                                                    .visibility_outlined,
                                                color: secondaryColor,
                                              ),
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Please enter your password.';
                                            }

                                            return null;
                                          },
                                        ),

                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                            onPressed: _resetPassword,
                                            style: TextButton.styleFrom(
                                              padding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                                vertical: 5,
                                              ),
                                              minimumSize: const Size(0, 30),
                                              tapTargetSize:
                                              MaterialTapTargetSize
                                                  .shrinkWrap,
                                            ),
                                            child: const Text(
                                              'Forgot Password?',
                                              style: TextStyle(
                                                color: violet,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ),

                                        const SizedBox(height: 8),

                                        Obx(
                                              () => SizedBox(
                                            height: 50,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                gradient:
                                                const LinearGradient(
                                                  colors: [
                                                    Color(0xFF9B58F5),
                                                    Color(0xFF7625F5),
                                                  ],
                                                ),
                                                borderRadius:
                                                BorderRadius.circular(14),
                                              ),
                                              child: FilledButton(
                                                onPressed: authController
                                                    .isLoading.value
                                                    ? null
                                                    : _signIn,
                                                style:
                                                FilledButton.styleFrom(
                                                  backgroundColor:
                                                  Colors.transparent,
                                                  disabledBackgroundColor:
                                                  Colors.transparent,
                                                  foregroundColor:
                                                  Colors.white,
                                                  shadowColor:
                                                  Colors.transparent,
                                                  shape:
                                                  RoundedRectangleBorder(
                                                    borderRadius:
                                                    BorderRadius.circular(
                                                      14,
                                                    ),
                                                  ),
                                                ),
                                                child: authController
                                                    .isLoading.value
                                                    ? const SizedBox(
                                                  width: 21,
                                                  height: 21,
                                                  child:
                                                  CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: Colors.white,
                                                  ),
                                                )
                                                    : const Text(
                                                  'Sign In',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight:
                                                    FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        SizedBox(
                                          height: compact ? 13 : 17,
                                        ),

                                        Row(
                                          children: [
                                            Expanded(
                                              child: Divider(
                                                color: secondaryColor
                                                    .withValues(
                                                  alpha: 0.35,
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 12,
                                              ),
                                              child: Text(
                                                'Or continue with',
                                                style: TextStyle(
                                                  color: secondaryColor,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Divider(
                                                color: secondaryColor
                                                    .withValues(
                                                  alpha: 0.35,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        SizedBox(
                                          height: compact ? 12 : 15,
                                        ),

                                        Row(
                                          children: [
                                            Expanded(
                                              child: _socialButton(
                                                label: 'Google',
                                                icon: Icons.g_mobiledata,
                                                iconSize: 29,
                                                textColor: textColor,
                                                borderColor: secondaryColor,
                                                onPressed: () {
                                                  showMessage(
                                                    'Google sign-in will be available soon.',
                                                  );
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: _socialButton(
                                                label: 'Apple',
                                                icon: Icons.apple,
                                                iconSize: 23,
                                                textColor: textColor,
                                                borderColor: secondaryColor,
                                                onPressed: () {
                                                  showMessage(
                                                    'Apple sign-in will be available soon.',
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        ),

                                        Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                "Don't have an account? ",
                                                style: TextStyle(
                                                  color: secondaryColor,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Get.toNamed(
                                                  AppRoutes.register,
                                                );
                                              },
                                              style: TextButton.styleFrom(
                                                padding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 5,
                                                ),
                                                minimumSize:
                                                const Size(0, 35),
                                                tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                              ),
                                              child: const Text(
                                                'Sign Up',
                                                style: TextStyle(
                                                  color: violet,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label, Color color) {
    return Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    required Color fillColor,
    required Color secondaryColor,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: secondaryColor.withValues(alpha: 0.75),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF8C5BD0),
        size: 20,
      ),
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: const Color(0xFFB99AE8).withValues(
            alpha: 0.35,
          ),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Color(0xFF9B58F5),
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _socialButton({
    required String label,
    required IconData icon,
    required double iconSize,
    required Color textColor,
    required Color borderColor,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: iconSize,
        color: textColor,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 45),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        side: BorderSide(
          color: borderColor.withValues(alpha: 0.35),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    );
  }
}

class _LoginLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 512;

    canvas.save();
    canvas.scale(scale);

    final path = Path()
      ..moveTo(112, 112)
      ..cubicTo(125, 104, 139, 105, 147, 122)
      ..lineTo(240, 294)
      ..cubicTo(248, 309, 264, 309, 272, 294)
      ..lineTo(365, 122)
      ..cubicTo(373, 105, 387, 104, 400, 112);

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFDDA5FF),
          Color(0xFFAC6BFA),
          Color(0xFF7625F5),
        ],
      ).createShader(
        const Rect.fromLTWH(100, 100, 312, 220),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LoginLogoPainter oldDelegate) {
    return false;
  }
}

class _LoginBackground extends StatelessWidget {
  const _LoginBackground();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _LoginRibbonBackgroundPainter(),
      child: SizedBox.expand(),
    );
  }
}

class _LoginRibbonBackgroundPainter extends CustomPainter {
  const _LoginRibbonBackgroundPainter();

  Path _ribbon(
      Size size, {
        required double top,
        required double bottom,
        required double curve,
        required double offsetX,
        required double offsetY,
      }) {
    final w = size.width;
    final h = size.height;

    return Path()
      ..moveTo(-w * 0.35 + offsetX, h * top + offsetY)
      ..cubicTo(
        w * 0.05 + offsetX,
        h * (top - curve) + offsetY,
        w * 0.48 + offsetX,
        h * (top + curve * 0.25) + offsetY,
        w * 1.25 + offsetX,
        h * (top + curve * 0.75) + offsetY,
      )
      ..lineTo(
        w * 1.25 + offsetX,
        h * bottom + offsetY,
      )
      ..cubicTo(
        w * 0.72 + offsetX,
        h * (bottom - curve * 0.35) + offsetY,
        w * 0.28 + offsetX,
        h * (bottom + curve * 0.35) + offsetY,
        -w * 0.35 + offsetX,
        h * (bottom - curve * 0.15) + offsetY,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final layers = [
      (
      const Color(0xFF33206B),
      0.19,
      0.57,
      0.30,
      -0.02,
      0.02,
      0.96,
      ),
      (
      const Color(0xFF6545B8),
      0.36,
      0.78,
      0.27,
      0.03,
      0.04,
      0.90,
      ),
      (
      const Color(0xFF9B7BEA),
      0.54,
      0.98,
      0.22,
      -0.01,
      0.01,
      0.82,
      ),
    ];

    for (final layer in layers) {
      final path = _ribbon(
        size,
        top: layer.$2,
        bottom: layer.$3,
        curve: layer.$4,
        offsetX: size.width * layer.$5,
        offsetY: size.height * layer.$6,
      );

      final paint = Paint()
        ..color = layer.$1.withValues(alpha: layer.$7)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(
      covariant _LoginRibbonBackgroundPainter oldDelegate,
      ) {
    return false;
  }
}
