import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mohan/view/main_screen.dart';
import 'package:mohan/view/signin_screen.dart';
import 'package:mohan/view/reset_password_form_screen.dart';

//hello there final test of if its pushing correctleyeifhosdfhishrgohrsgi
class AuthController extends GetxController {
  final _storage = GetStorage();
  final SupabaseClient _supabase = Supabase.instance.client;

  final RxBool _isFirstTime = true.obs;
  final RxBool _isLoggedIn = false.obs;

  final RxString userName = ''.obs;
  final RxString userAvatarUrl = ''.obs;
  final RxString userPhone = ''.obs;

  User? get currentUser => _supabase.auth.currentUser;

  bool get isFirstTime => _isFirstTime.value;
  bool get isLoggedIn => _isLoggedIn.value;

  @override
  void onInit() {
    super.onInit();
    _loadInitialState();

    _supabase.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      final event = data.event;

      if (event == AuthChangeEvent.passwordRecovery) {
        Get.offAll(() => const ResetPasswordFormScreen());
      } else if (session != null) {
        _isLoggedIn.value = true;
        _storage.write('isLoggedIn', true);
        _loadUserData(session.user);
        Get.offAll(() => const MainScreen());
      } else {
        _isLoggedIn.value = false;
        _storage.write('isLoggedIn', false);
        userName.value = '';
        userAvatarUrl.value = '';
        userPhone.value = '';
      }
    });
  }

  void _loadUserData(User user) {
    userName.value =
        user.userMetadata?['full_name'] ??
        user.appMetadata['full_name'] ??
        'TourEz User';

    userAvatarUrl.value = user.userMetadata?['avatar_url'] ?? '';
    userPhone.value = user.phone ?? user.appMetadata['phone'] ?? '';
  }

  void _loadInitialState() {
    _isFirstTime.value = _storage.read('isFirstTime') ?? true;
    _isLoggedIn.value = currentUser != null;

    if (currentUser != null) {
      _loadUserData(currentUser!);
    }
    _storage.write('isLoggedIn', _isLoggedIn.value);
  }

  void setFirstTimeDone() {
    _isFirstTime.value = false;
    _storage.write('isFirstTime', false);
  }

  Future<void> login(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user ?? response.session?.user;

      if (user != null) {
        _isLoggedIn.value = true;
        _storage.write('isLoggedIn', true);
        _loadUserData(user);
        Get.offAll(() => const MainScreen());
      } else {
        Get.snackbar('Login Failed', 'Invalid credentials or missing session');
      }
    } on AuthException catch (e) {
      Get.snackbar('Auth Error', e.message);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      await _supabase.auth.signInWithOAuth(OAuthProvider.google);
    } on AuthException catch (e) {
      Get.snackbar('Auth Error', e.message);
    } catch (e) {
      Get.snackbar('Error', 'An unexpected error occurred');
    }
  }

  /// ⭐️ THIS IS THE FUNCTION THAT SAVES TO SUPABASE ⭐️
  Future<void> updateUserProfile(String newName, String newPhone) async {
    // We store name and phone in appMetadata (for email users)
    final newAppMetadata = {'full_name': newName, 'phone': newPhone};

    try {
      final response = await _supabase.auth.updateUser(
        UserAttributes(
          phone: newPhone, // This updates the core 'phone' field
          data: newAppMetadata, // This updates 'appMetadata'
        ),
      );

      if (response.user != null) {
        // Reload local data from the response
        _loadUserData(response.user!);
        Get.snackbar('Success', 'Profile updated successfully!');
        Get.back(); // Go back from EditProfileScreen
      }
    } on AuthException catch (e) {
      Get.snackbar('Update Error', e.message);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(UserAttributes(password: newPassword));
      Get.snackbar(
        'Success',
        'Your password has been updated. Please sign in.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      Get.offAll(() => SigninScreen());
    } on AuthException catch (e) {
      Get.snackbar('Auth Error', e.message);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  Future<bool> signUp(String name, String email, String password) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
      if (response.user != null) {
        Get.snackbar('Success', 'Check your email for confirmation link');
        return true;
      }
      return false;
    } on AuthException catch (e) {
      Get.snackbar('Error', e.message);
      return false;
    } catch (e) {
      Get.snackbar('Unexpected Error', e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    _isLoggedIn.value = false;
    _storage.write('isLoggedIn', false);
    Get.offAll(() => SigninScreen());
  }

  Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      Get.snackbar('Error', e.message);
    } catch (e) {
      Get.snackbar('Unexpected Error', e.toString());
    }
  }
}
