import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/auth_data_model.dart';
import '../services/api_services/api_endpoints.dart';
import '../services/api_services/api_services.dart';
import '../services/local_storage/local_storage.dart';
import '../services/local_storage/local_storage_keys.dart';
import '../utils/app_routes.dart';

class AuthController extends GetxController {

  final TextEditingController loginEmailController = TextEditingController();
  final TextEditingController loginPasswordController = TextEditingController();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  RxBool isLoading = false.obs;
  RxBool isLoginObscure = true.obs;
  RxBool isPasswordObscure = true.obs;
  RxBool isConfirmPasswordObscure = true.obs;
  RxString errorMessage = ''.obs;

  Future<void> login() async {
    try {
      errorMessage.value = '';
      isLoading.value = true;

      final email = loginEmailController.text.trim();
      final password = loginPasswordController.text.trim();

      final responseFromApi = await ApiServices().postMethod(
        ApiEndpoints.loginUrl(),
        {
          "email": email,
          "password": password,
        },
      );

      final decoded = jsonDecode(responseFromApi);
      final authData = AuthDataModel.fromJson(
        Map<String, dynamic>.from(decoded['data']),
      );

      await _saveSession(
        token: authData.token,
        id: authData.user?.id,
        name: authData.user?.name ?? email.split('@').first,
        email: authData.user?.email ?? email,
      );

      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    try {
      errorMessage.value = '';
      isLoading.value = true;

      final name = nameController.text.trim();
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      final responseFromApi = await ApiServices().postMethod(
        ApiEndpoints.registerUrl(),
        {
          "name": name,
          "email": email,
          "password": password,
        },
      );

      final decoded = jsonDecode(responseFromApi);
      final authData = AuthDataModel.fromJson(
        Map<String, dynamic>.from(decoded['data']),
      );

      await _saveSession(
        token: authData.token,
        id: authData.user?.id,
        name: authData.user?.name ?? name,
        email: authData.user?.email ?? email,
      );

      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _saveSession({
    required String token,
    String? id,
    required String name,
    required String email,
  }) async {
    if (token.isNotEmpty) {
      await LocalStorage.saveData(
        key: LocalStorageKeys.authToken,
        value: token,
      );
    }
    if (id != null && id.isNotEmpty) {
      await LocalStorage.saveData(
        key: LocalStorageKeys.userId,
        value: id,
      );
    }
    await LocalStorage.saveData(
      key: LocalStorageKeys.userName,
      value: name,
    );
    await LocalStorage.saveData(
      key: LocalStorageKeys.userEmail,
      value: email,
    );
    await LocalStorage.saveData(
      key: LocalStorageKeys.isLoggedIn,
      value: true,
    );
  }

  Future<void> logout() async {
    await LocalStorage.removeData(key: LocalStorageKeys.authToken);
    await LocalStorage.removeData(key: LocalStorageKeys.userId);
    await LocalStorage.removeData(key: LocalStorageKeys.userName);
    await LocalStorage.removeData(key: LocalStorageKeys.userEmail);
    await LocalStorage.saveData(
      key: LocalStorageKeys.isLoggedIn,
      value: false,
    );

    loginEmailController.clear();
    loginPasswordController.clear();

    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
