import 'dart:async';

import 'package:edpapp/features/home/presentation/pages/home_page.dart';
import 'package:edpapp/signIn/signIn_repo/signIn_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class SigninProvider with ChangeNotifier {
  final SigninRepository _authRepository = SigninRepository();
  bool _isLoading = false;
  Timer? _tokenRefreshTimer;

  bool get isLoading => _isLoading;
  Future<String?> signIn(String email, String password) async {
  _isLoading = true;
  notifyListeners();

  try {
    final result = await _authRepository.signIn(email, password);

    if (result == null || !result.containsKey('jwtToken')) {
      return "Invalid email or password.";
    }

    // _startTokenRefreshTimer();
    return null; // Success, return null
  } catch (e) {
    return "Sign-in failed. Please try again."; // Return user-friendly error
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
}
class SignInScreen extends StatelessWidget {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<SigninProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Sign In")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),
            authProvider.isLoading
                ? CircularProgressIndicator()
                : 
                ElevatedButton(
                    onPressed: () async {
                      final email = _emailController.text.trim();
                      final password = _passwordController.text.trim();

                      if (email.isEmpty || password.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Please fill in both email and password")),
                        );
                        return;
                      }

                      try {
                        // Attempt to sign in
                        await authProvider.signIn(email, password);

                        // Show success snackbar
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Sign-in successful!"), backgroundColor: Colors.green,duration: Duration(seconds: 2),),
                        );

                        // Navigate to the Home Screen
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => HomePage()),
                        );
                      } catch (e) {
                        // Show error snackbar
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red,duration: Duration(seconds: 2)),
                        );
                      }
                    },
                    child: Text("Sign In"),
                  ),
          ],
        ),
      ),
    );
  }
}