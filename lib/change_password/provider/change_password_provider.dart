// Provider
import 'package:edpapp/change_password/repository/change_password_repository.dart';
import 'package:flutter/material.dart';

class ChangePassProvider with ChangeNotifier {
  final ChangePassRepository _authRepository = ChangePassRepository();
  bool _isLoading = false;

  bool get isLoading => _isLoading;
Future<void> changePassword({
  required String email,
  required String oldPassword,
  required String newPassword,
  required String confirmNewPassword,
}) async {
  if (newPassword != confirmNewPassword) {
    throw Exception('New password and confirmation do not match');
  }

  try {
    _isLoading = true;
    notifyListeners();

    await _authRepository.changePassword(
      email: email,
      oldPassword: oldPassword,
      newPassword: newPassword,
    );

    print("Password changed successfully");
  } catch (e) {
    print("Error: $e");
    throw Exception(e.toString());  // Ensure UI gets the error message
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}

  // Future<void> changePassword({
  //   required String email,
  //   required String oldPassword,
  //   required String newPassword,
  //   required String confirmNewPassword,
  // }) async {
  //   if (newPassword != confirmNewPassword) {
  //     throw Exception('New password and confirmation do not match');
  //   }

  //   try {
  //     _isLoading = true;
  //     notifyListeners();
  //     await _authRepository.changePassword(
  //       email: email,
  //       oldPassword: oldPassword,
  //       newPassword: newPassword,
  //     );
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }
}