import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mohan/controllers/auth_controller.dart'; // ⭐️ Import controller
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/view/widgets/custom_textfield.dart';

// ⭐️ FIX: Converted to StatefulWidget
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // ⭐️ FIX: Add Form key
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  // ⭐️ FIX: State variable to track button state
  bool _isButtonEnabled = false;

  // ⭐️ FIX: Add listeners in initState
  @override
  void initState() {
    super.initState();
    _emailController.addListener(_updateButtonState);
  }

  // ⭐️ FIX: Remove listeners in dispose
  @override
  void dispose() {
    _emailController.removeListener(_updateButtonState);
    _emailController.dispose();
    super.dispose();
  }

  // ⭐️ FIX: Method to update button state
  void _updateButtonState() {
    setState(() {
      // Button is enabled only if text is not empty AND is a valid email
      _isButtonEnabled =
          _emailController.text.isNotEmpty &&
          GetUtils.isEmail(_emailController.text);
    });
  }

  // ⭐️ FIX: Add handler for reset password
  void _handleResetPassword() {
    if (_formKey.currentState!.validate()) {
      final authController = Get.find<AuthController>();
      final email = _emailController.text.trim();

      // Call the controller
      authController.resetPassword(email);

      // Show the success dialog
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
          // ⭐️ FIX: Add Form widget
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: const Icon(Icons.arrow_back),
                  color: isDark ? Colors.white : Colors.black,
                ),

                const SizedBox(height: 20),

                // reset password
                Text(
                  'Reset Password',
                  style: AppTextStyle.withColor(
                    AppTextStyle.h1,
                    Theme.of(context).textTheme.bodyLarge!.color!,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Enter your email to reset your password',
                  style: AppTextStyle.withColor(
                    AppTextStyle.bodyLarge,
                    isDark ? Colors.grey[400]! : Colors.grey[600]!,
                  ),
                ),

                const SizedBox(height: 24),

                // email textfield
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

                //send reset Link
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    // ⭐️ FIX: Use state variable for onPressed
                    onPressed: _isButtonEnabled ? _handleResetPassword : null,
                    style: ElevatedButton.styleFrom(
                      // ⭐️ FIX: Use state variable for color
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

  //show success dialog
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
