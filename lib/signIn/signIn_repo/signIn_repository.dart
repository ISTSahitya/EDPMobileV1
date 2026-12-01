import 'package:edpapp/common/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:edpapp/common/login_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SigninRepository {
  final Dio _dio = Dio();

  Future<Map<String, dynamic>?> signIn(String email, String password) async {
    try {
      final Response response = await _dio.post(
        ApiConstants.USER_LOGIN,
        data: {
          "username": email,
          "password": password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final prefs = await SharedPreferences.getInstance();

        // await prefs.setString('user_access_token', data['jwtToken']['token'].toString());
        await prefs.setString('user_email', email); // Store email
       int expirationMinutes = data['jwtToken']['tokenExpirationTime'];
      //  int expirationTimestamp = DateTime.now().add(Duration(minutes: expirationMinutes)).millisecondsSinceEpoch;


      
        DateTime currentTime = DateTime.now();
        DateTime expiriTime = currentTime.add(Duration(minutes: expirationMinutes));
        print("Current Time: $currentTime");
        print("New Time: $expiriTime");
        String expirationTimeString = expiriTime.toIso8601String();
        await prefs.setString('login_expiry_time', expirationTimeString);

        
/*
 int expirationTime = (data['jwtToken']['tokenExpirationTime'] as num).toInt(); // Ensure it's an int
await prefs.setInt('token_expiration_time', 
    DateTime.now().millisecondsSinceEpoch + (expirationTime * 1000));
*/
        // await prefs.setInt('token_expiration_time', DateTime.now().millisecondsSinceEpoch + (data['jwtToken']['tokenExpirationTime'] * 1000));
         final value = data;
          await prefs.setString('user_token', value['jwtToken']['token'].toString());
          // await prefs.setString('userName', value['username'].toString());
          // await prefs.setString('user_last_name', value['lastName'].toString());
          // await prefs.setString('user_first_name', value['firstName'].toString());
          // await prefs.setString('user_email', value['email'].toString());
          // await prefs.setString('user_phone_number', value['phone_number'].toString());
          await prefs.setString('user_access_token', value['jwtToken']['token'].toString());
          await prefs.setInt('userId', value['userId']);
        print("Token Saved: ${data['jwtToken']['token']}");
        return data;
      } else {
        print('HTTP error: ${response.statusCode}');
      }
    } catch (e) {
      print('Sign in error: $e');
    }
    return null;
  }

}

