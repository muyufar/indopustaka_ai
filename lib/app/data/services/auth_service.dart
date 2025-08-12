import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/school_model.dart';

class AuthService extends GetxService {
  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final Rx<SchoolModel?> school = Rx<SchoolModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';
  static const String loginEndpoint = '/user/login';

  Future<AuthService> init() async {
    try {
      await _loadUserFromStorage();
      return this;
    } catch (e) {
      if (kDebugMode) {
        print("Error initializing AuthService: $e");
      }
      // Return this instance even if there was an error
      return this;
    }
  }

  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      final schoolJson = prefs.getString('school');

      if (userJson != null && schoolJson != null) {
        try {
          user.value = UserModel.fromJson(jsonDecode(userJson));
          school.value = SchoolModel.fromJson(jsonDecode(schoolJson));
          if (kDebugMode) {
            print("User loaded from storage: ${user.value?.namaSiswa}");
          }
        } catch (e) {
          if (kDebugMode) {
            print("Error parsing stored user data: $e");
          }
          // Clear invalid data
          await prefs.remove('user');
          await prefs.remove('school');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error loading user from storage: $e");
      }
      // Don't rethrow, just log the error
    }
  }

  Future<void> _saveUserToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    if (user.value != null && school.value != null) {
      await prefs.setString('user', jsonEncode(user.value!.toJson()));
      await prefs.setString('school', jsonEncode(school.value!.toJson()));
    }
  }

  Future<bool> login(String username, String password) async {
    isLoading.value = true;
    error.value = '';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl$loginEndpoint'),
        body: {
          'username_siswa': username,
          'password': password,
        },
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 'Success') {
        user.value = UserModel.fromJson(responseData['data']['user']);
        school.value = SchoolModel.fromJson(responseData['data']['sekolah']);
        await _saveUserToStorage();
        isLoading.value = false;
        return true;
      } else {
        error.value = responseData['message'] ?? 'Failed to login';
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      error.value = 'Something went wrong. Please try again.';
      isLoading.value = false;
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    await prefs.remove('school');
    user.value = null;
    school.value = null;
  }

  bool get isLoggedIn => user.value != null;
}
