import 'package:get/get.dart';

import '../models/user_model.dart';
import '../services/auth_api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../app/routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthApiService _authApiService = AuthApiService();
  final StorageService _storageService = Get.find<StorageService>();

  UserModel? currentUser;
  bool isLoading = false;
  String errorMessage = '';

  @override
  void onInit() {
    super.onInit();
    _loadStoredSession();
  }

  void _loadStoredSession() {
    currentUser = _storageService.getUser();
    update();
  }

  bool get isLoggedIn => currentUser != null;

  Future<void> login({required String email, required String password}) async {
    isLoading = true;
    errorMessage = '';
    update();

    try {
      final user = await _authApiService.login(
        email: email.trim(),
        password: password,
      );
      _storageService.saveUser(user);
      currentUser = user;
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = '';
    update();

    try {
      await _authApiService.register(email: email.trim(), password: password);
      Get.offAllNamed(AppRoutes.login);
      Get.snackbar('Success', 'Account created. Please login.');
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      update();
    }
  }

  void logout() {
    _storageService.clearUser();
    currentUser = null;
    update();
    Get.offAllNamed(AppRoutes.login);
  }
}
