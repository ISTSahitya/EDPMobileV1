import 'package:edpapp/signup/signUp_Repo/signUp_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:edpapp/signup/signUp_Provider/signUp_provider.dart';
class SignUpProvider with ChangeNotifier {
  final SignUpRepository _authRepository = SignUpRepository();
  bool _isLoading = false;
  String? _responseMessage; // To store the API response message

  bool get isLoading => _isLoading;
  String? get responseMessage => _responseMessage;
  Future<bool> signUp({
  required String userName,
  required String password,
  required String firstName,
  required String lastName,
  required String email,
  required String jobTitle,
  required String organization,
  required String address,
  required String city,
  required String state,
  required String phone,
  required String postalCode,
}) async {
  final Map<String, dynamic> signUpData = {
    "userName": userName,
    "password": password,
    "firstName": firstName,
    "lastName": lastName,
    "email": email,
    "jobTitle": jobTitle,
    "organization": organization,
    "address": address,
    "city": city,
    "state": state,
    "phone": phone,
    "postalCode": postalCode,
    "roleId": 0,
    "status": 1,
  };

  _isLoading = true;
  notifyListeners();

  try {
    final response = await _authRepository.signUp(signUpData);

    print("Response Status Code: ${response?.statusCode}");
    print("Response Data: ${response?.data}");

    if (response != null) {
      if (response.data != null && response.data is Map<String, dynamic>) {
        _responseMessage = response.data['message'] ?? 'Sign-up successful!';
        return response.data['status'] == 'success'; // Check status field
      } else {
        _responseMessage = 'Sign-up successful!';
        return true;
      }
    } else {
      _responseMessage = "Unexpected response from server.";
    }
  } catch (e) {
    if (e is DioException && e.response != null) {
      print("DioError Response: ${e.response?.data}");

      if (e.response!.data is Map<String, dynamic>) {
        _responseMessage = e.response!.data['message'] ?? "An error occurred.";
      } else {
        _responseMessage = "An error occurred. Please try again.";
      }
    } else {
      _responseMessage = "An unexpected error occurred.";
    }
  } finally {
    _isLoading = false;
    notifyListeners();
  }

  return false; // Failure
}
}
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for each field
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _jobTitleController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();

  @override
  void dispose() {
    // Dispose controllers when the widget is removed
    _userNameController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _jobTitleController.dispose();
    _organizationController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _phoneController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _submitForm(BuildContext context) async {
    if (_formKey.currentState?.validate() ?? false) {
      final signUpProvider = Provider.of<SignUpProvider>(context, listen: false);

      final success = await signUpProvider.signUp(
        userName: _userNameController.text,
        password: _passwordController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        email: _emailController.text,
        jobTitle: _jobTitleController.text,
        organization: _organizationController.text,
        address: _addressController.text,
        city: _cityController.text,
        state: _stateController.text,
        phone: _phoneController.text,
        postalCode: _postalCodeController.text,
      );

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text(success ? 'Sign-up successful!' : 'Sign-up failed. Please try again.'),
      //   ),
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sign Up'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildTextFormField(
                label: "Username",
                controller: _userNameController,
                validator: (value) =>
                    value == null || value.isEmpty ? "Username is required" : null,
              ),
              _buildTextFormField(
                label: "Password",
                controller: _passwordController,
                obscureText: true,
                validator: (value) =>
                    value == null || value.length < 6 ? "Password must be at least 6 characters" : null,
              ),
              _buildTextFormField(
                label: "First Name",
                controller: _firstNameController,
                validator: (value) =>
                    value == null || value.isEmpty ? "First name is required" : null,
              ),
              _buildTextFormField(
                label: "Last Name",
                controller: _lastNameController,
              ),
              _buildTextFormField(
                label: "Email",
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    value == null || !value.contains('@') ? "Enter a valid email" : null,
              ),
              _buildTextFormField(
                label: "Job Title",
                controller: _jobTitleController,
              ),
              _buildTextFormField(
                label: "Organization",
                controller: _organizationController,
              ),
              _buildTextFormField(
                label: "Address",
                controller: _addressController,
              ),
              _buildTextFormField(
                label: "City",
                controller: _cityController,
              ),
              _buildTextFormField(
                label: "State",
                controller: _stateController,
              ),
              _buildTextFormField(
                label: "Phone",
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value == null || value.length != 10 ? "Enter a valid phone number" : null,
              ),
              _buildTextFormField(
                label: "Postal Code",
                controller: _postalCodeController,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => _submitForm(context),
                child: Text('Sign Up'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required String label,
    required TextEditingController controller,
    FormFieldValidator<String>? validator,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        validator: validator,
      ),
    );
  }
}
