import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mohan/controllers/auth_controller.dart';
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/view/forgot_password_screen.dart';
import 'package:mohan/view/sign_up_screen.dart';
import 'package:mohan/view/widgets/custom_textfield.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isButtonEnabled = false;
  bool _isPressed = false; // For email/password button animation
  bool _isGooglePressed = false; // ⭐️ NEW: For Google button animation

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_updateButtonState);
    _passwordController.addListener(_updateButtonState);
  }

  @override
  void dispose() {
    _emailController.removeListener(_updateButtonState);
    _passwordController.removeListener(_updateButtonState);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    setState(() {
      _isButtonEnabled =
          _emailController.text.isNotEmpty &&
          _passwordController.text.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Text(
                  'Welcome Back!',
                  style: AppTextStyle.withColor(
                    AppTextStyle.h1,
                    Theme.of(context).textTheme.bodyLarge!.color!,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to continue',
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodyLarge,
                    isDark ? Colors.grey[400]! : Colors.grey[600]!,
                  ),
                ),
                const SizedBox(height: 40),

                // Email TextField
                CustomTextField(
                  label: 'Email',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!GetUtils.isEmail(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Password TextField
                CustomTextField(
                  label: 'Password',
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  controller: _passwordController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Get.to(() => ForgotPasswordScreen()),
                    child: Text(
                      'Forgot Password?',
                      style: AppTextStyle.withColor(
                        AppTextStyle.buttonMedium,
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Sign In Button (Email/Password)
                AnimatedScale(
                  scale: _isPressed ? 0.95 : 1.0,
                  duration: const Duration(milliseconds: 150),
                  child: GestureDetector(
                    onTapDown: (_) {
                      if (_isButtonEnabled) {
                        setState(() => _isPressed = true);
                      }
                    },
                    onTapUp: (_) {
                      if (_isButtonEnabled) {
                        setState(() => _isPressed = false);
                      }
                    },
                    onTapCancel: () {
                      if (_isButtonEnabled) {
                        setState(() => _isPressed = false);
                      }
                    },
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isButtonEnabled ? _handleSignIn : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isButtonEnabled
                              ? Theme.of(context).primaryColor
                              : Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Sign In',
                          style: AppTextStyle.withColor(
                            AppTextStyle.buttonLarge,
                            Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // "OR" Divider
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey[400])),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: AppTextStyle.withColor(
                          AppTextStyle.bodyMedium,
                          isDark ? Colors.grey[400]! : Colors.grey[600]!,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey[400])),
                  ],
                ),
                const SizedBox(height: 16),

                // ⭐️ START: NEW GOOGLE CIRCLE BUTTON
                Center(
                  child: AnimatedScale(
                    scale: _isGooglePressed
                        ? 0.9
                        : 1.0, // Slightly more pronounced scale for small button
                    duration: const Duration(milliseconds: 150),
                    child: GestureDetector(
                      onTapDown: (_) => setState(() => _isGooglePressed = true),
                      onTapUp: (_) {
                        setState(() => _isGooglePressed = false);
                        _handleGoogleSignIn(); // Trigger login on tap up
                      },
                      onTapCancel: () =>
                          setState(() => _isGooglePressed = false),
                      child: CircleAvatar(
                        radius: 28, // Adjust size as needed
                        backgroundColor: isDark
                            ? Colors.grey[800]
                            : Colors.white,
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/google_logo.png', // Ensure this path is correct
                            width: 32, // Adjust logo size within the circle
                            height: 32,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // ⭐️ END: NEW GOOGLE CIRCLE BUTTON

                // Sign Up Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Don\'t have an account?',
                      style: AppTextStyle.withColor(
                        AppTextStyle.bodyMedium,
                        isDark ? Colors.grey[400]! : Colors.grey[600]!,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Get.to(() => SignUpScreen()),
                      child: Text(
                        'Sign Up',
                        style: AppTextStyle.withColor(
                          AppTextStyle.bodyMedium,
                          Theme.of(context).colorScheme.primary,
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
    );
  }

  void _handleSignIn() {
    if (_formKey.currentState!.validate()) {
      final AuthController authController = Get.find<AuthController>();
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      authController.login(email, password);
    }
  }

  void _handleGoogleSignIn() {
    final AuthController authController = Get.find<AuthController>();
    authController.signInWithGoogle();
  }
}
