import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_pages.dart';

class ProfileEditController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final nameController = TextEditingController();
  final occupationController = TextEditingController();
  final birthdateController = TextEditingController();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();

  RxString userInitials = ''.obs;
  RxString imagePath = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
  }

  @override
  void onClose() {
    nameController.dispose();
    occupationController.dispose();
    birthdateController.dispose();
    addressController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void _loadUserData() {
    if (_authService.user.value != null) {
      final user = _authService.user.value!;
      nameController.text = user.namaSiswa;
      // Default values for the fields not available in the current user model
      occupationController.text = 'Student';
      birthdateController.text = '18 / 08 / 1996';
      addressController.text = 'Jl Beo, Catur tunggal,Sleman';
      phoneController.text = '+6284541245';

      // Set user initials
      _setUserInitials(user.namaSiswa);
    }
  }

  void _setUserInitials(String name) {
    if (name.isEmpty) {
      userInitials.value = '';
      return;
    }

    final parts = name.split(' ');
    if (parts.length == 1) {
      userInitials.value = parts[0][0].toUpperCase();
    } else {
      userInitials.value = (parts[0][0] + parts[1][0]).toUpperCase();
    }
  }

  void saveProfile() {
    // In a real app, this would update the user's profile on the server
    // For now, just go back to the previous screen
    Get.back();
  }

  void logout() {
    _authService.logout();
    Get.offAllNamed(Routes.LOGIN);
  }
}
