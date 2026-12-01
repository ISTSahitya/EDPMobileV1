import 'package:edpapp/forget_password/repository/forget_password_repository.dart';
import 'package:flutter/material.dart';

class ForgotPassProvider with ChangeNotifier {
  final ForgotPassRepository userRepository = ForgotPassRepository();
  bool isLoading = false;
  String forgetPasswordResponseMessage = '';
  String status = ''; // Add the status field

  Future<void> forgotPassword(String email) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await userRepository.postForgotPassword(email);
      print(response);
      status = response['status'] ?? ''; // Get the status from the API response
      forgetPasswordResponseMessage = response['message'] ?? 'Password reset email sent successfully';
    } catch (e) {
      status = 'error'; // Set status to error if an exception occurs
      forgetPasswordResponseMessage = 'Error: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
