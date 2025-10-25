import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
// ⭐️ ADD THIS IMPORT
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mohan/view/main_screen.dart';
import 'package:mohan/view/signin_screen.dart';

class AuthController extends GetxController {
  final _storage = GetStorage();
  final SupabaseClient _supabase = Supabase.instance.client;

  final RxBool _isFirstTime = true.obs;
  final RxBool _isLoggedIn = false.obs;

  bool get isFirstTime => _isFirstTime.value;
  bool get isLoggedIn => _isLoggedIn.value;

  @override
  void onInit() {
    super.onInit();
    _loadInitialState();

    // Listen for Supabase auth state changes
    _supabase.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      if (session != null) {
        _isLoggedIn.value = true;
        _storage.write('isLoggedIn', true);
        // ⭐️ FIX: Navigate to MainScreen when auth state changes to logged in
        // This will automatically handle the redirect from Google
        Get.offAll(() => const MainScreen());
      } else {
        _isLoggedIn.value = false;
        _storage.write('isLoggedIn', false);
      }
    });
  }

  void _loadInitialState() {
    _isFirstTime.value = _storage.read('isFirstTime') ?? true;

    final currentUser = _supabase.auth.currentUser;
    _isLoggedIn.value = currentUser != null;

    _storage.write('isLoggedIn', _isLoggedIn.value);
  }

  void setFirstTimeDone() {
    _isFirstTime.value = false;
    _storage.write('isFirstTime', false);
  }

  /// 🔐 Login using Supabase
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

  // ⭐️ START: NEW METHOD FOR GOOGLE SIGN IN
  /// 🇬 Google Sign In
  Future<void> signInWithGoogle() async {
    try {
      await _supabase.auth.signInWithOAuth(OAuthProvider.google);
      // The onAuthStateChange listener will handle navigation
      // when the user is successfully redirected back.
    } on AuthException catch (e) {
      Get.snackbar('Auth Error', e.message);
    } catch (e) {
      Get.snackbar('Error', 'An unexpected error occurred');
    }
  }
  // ⭐️ END: NEW METHOD

  /// 🧾 Sign up new user
  Future<bool> signUp(String name, String email, String password) async {
    // ... (rest of the method is unchanged)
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

  /// 🚪 Logout user
  Future<void> logout() async {
    // ... (rest of the method is unchanged)
    await _supabase.auth.signOut();
    _isLoggedIn.value = false;
    _storage.write('isLoggedIn', false);
    Get.offAll(() => SigninScreen());
  }

  /// 🔄 Reset password
  Future<void> resetPassword(String email) async {
    // ... (rest of the method is unchanged)
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      Get.snackbar('Success', 'Password reset email sent');
    } on AuthException catch (e) {
      Get.snackbar('Error', e.message);
    } catch (e) {
      Get.snackbar('Unexpected Error', e.toString());
    }
  }
}
