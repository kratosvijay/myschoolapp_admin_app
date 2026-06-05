import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:school_core/school_core.dart';

class LoginController extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final schoolIdController = TextEditingController();

  final RxBool isSignUp = false.obs;
  final RxBool isLoading = false.obs;
  final Rx<UserRole> selectedRole = UserRole.principal.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    schoolIdController.dispose();
    super.onClose();
  }

  Future<void> handleAuth() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Field Check", "Please fill in email and password fields.");
      return;
    }

    try {
      isLoading.value = true;
      if (isSignUp.value) {
        final name = nameController.text.trim();
        final phone = phoneController.text.trim();
        final schoolId = schoolIdController.text.trim();

        if (name.isEmpty || schoolId.isEmpty) {
          Get.snackbar("Field Check", "Name and School ID are required for registration.");
          return;
        }

        final user = await _authService.signUp(
          email: email,
          password: password,
          name: name,
          schoolId: schoolId,
          role: selectedRole.value,
          phone: phone,
        );

        if (user != null) {
          Get.snackbar("Success", "Account created successfully as ${selectedRole.value.name}!");
          _navigateBasedOnRole(user.role);
        }
      } else {
        final user = await _authService.signIn(email, password);
        if (user != null) {
          Get.snackbar("Success", "Logged in successfully!");
          _navigateBasedOnRole(user.role);
        }
      }
    } catch (e) {
      Get.log("Authentication failed: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void _navigateBasedOnRole(UserRole role) {
    switch (role) {
      case UserRole.superAdmin:
        Get.offAllNamed('/super-admin/dashboard');
        break;
      case UserRole.admin:
        Get.offAllNamed('/admin/dashboard');
        break;
      case UserRole.principal:
        Get.offAllNamed('/principal/dashboard');
        break;
      case UserRole.vicePrincipal:
        Get.offAllNamed('/vice-principal/dashboard');
        break;
      case UserRole.officeStaff:
        Get.offAllNamed('/office/dashboard');
        break;
      case UserRole.teacher:
        Get.offAllNamed('/teacher/dashboard');
        break;
      case UserRole.driver:
        Get.offAllNamed('/driver/dashboard');
        break;
      case UserRole.gateKeeper:
        Get.offAllNamed('/gate/dashboard');
        break;
      case UserRole.parent:
        Get.offAllNamed('/parent/dashboard');
        break;
    }
  }

  void toggleAuthMode() {
    isSignUp.value = !isSignUp.value;
  }
}

