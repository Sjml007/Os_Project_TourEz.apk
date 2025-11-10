import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mohan/controllers/auth_controller.dart';
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/view/widgets/custom_textfield.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // ⭐️ This is the correct State class
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_updateButtonState);
  }

  @override
  void dispose() {
    _emailController.removeListener(_updateButtonState);
    _emailController.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    setState(() {
      _isButtonEnabled =
          _emailController.text.isNotEmpty &&
          GetUtils.isEmail(_emailController.text);
    });
  }

  void _handleResetPassword() {
    if (_formKey.currentState!.validate()) {
      final authController = Get.find<AuthController>();
      final email = _emailController.text.trim();

      authController.resetPassword(email); // 👈 THIS SENDS THE EMAIL
      showSuccessDialog();
    }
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
                IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.arrow_back),
                  color: isDark ? Colors.white : Colors.black,
                ),
                const SizedBox(height: 20),
                Text('Reset Password', style: AppTextStyle.h1),
                const SizedBox(height: 8),
                Text(
                  'Enter your email to reset your password',
                  style: AppTextStyle.bodyLarge,
                ),
                const SizedBox(height: 24),

                // 👇 THIS SCREEN NEEDS THE EMAIL FIELD 👇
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
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isButtonEnabled ? _handleResetPassword : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isButtonEnabled
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Send Reset Link',
                      style: AppTextStyle.withColor(
                        AppTextStyle.buttonMedium,
                        Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showSuccessDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Check Your Email', style: AppTextStyle.h1),
        content: Text(
          'We have sent password recovery instructions to your email.',
          style: AppTextStyle.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Close the dialog
              Get.back(); // Go back from ForgotPasswordScreen
            },
            child: Text(
              'OK',
              style: AppTextStyle.withColor(
                AppTextStyle.buttonMedium,
                Theme.of(Get.context!).primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
