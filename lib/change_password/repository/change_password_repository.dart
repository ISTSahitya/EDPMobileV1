import 'package:edpapp/change_password/provider/change_password_provider.dart';
import 'package:dio/dio.dart';
import 'package:edpapp/common/api_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Repository
class ChangePassRepository {
  final Dio _dio = Dio();
Future<void> changePassword({
  required String email,
  required String oldPassword,
  required String newPassword,
}) async {
  try {
    final response = await _dio.post(
      ApiConstants.CHANGE_PASSWORD,
      data: {
        'email': email,
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );

    print("Response Data: ${response.data}");  // Debugging

    if (response.statusCode == 200 && response.data['status'] == "success") {
      print('Password changed successfully');
    } else {
      throw Exception(response.data['message'] ?? 'Failed to change password');
    }
  } on DioException catch (e) {
    print("Error Response: ${e.response?.data}");
    throw Exception(e.response?.data['message'] ?? 'An error occurred');
  }
}
}



// UI
class ChangePasswordScreen extends StatefulWidget {
  final String userEmail; // Automatically passed user email

  const ChangePasswordScreen({super.key, 
    required this.userEmail
  });

  @override
  _ChangePasswordScreenState createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  Future<void> _changePassword(ChangePassProvider authProvider) async {
    if (_formKey.currentState?.validate() ?? false) {
      try {
        await authProvider.changePassword(
          email: widget.userEmail,
          oldPassword: _oldPasswordController.text,
          newPassword: _newPasswordController.text,
          confirmNewPassword: _confirmPasswordController.text,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password changed successfully')),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<ChangePassProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                'Email: ${widget.userEmail}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _oldPasswordController,
                decoration: const InputDecoration(labelText: 'Old Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your old password';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _newPasswordController,
                decoration: const InputDecoration(labelText: 'New Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your new password';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _confirmPasswordController,
                decoration: const InputDecoration(labelText: 'Confirm New Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your new password';
                  }
                  if (value != _newPasswordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              authProvider.isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: () => _changePassword(authProvider),
                      child: const Text('Change Password'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
