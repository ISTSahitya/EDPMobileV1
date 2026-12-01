
import 'package:dio/dio.dart';
import 'package:edpapp/common/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserRepository {
  final Dio dio = Dio();

  Future<Map<String, dynamic>> getUserProfile(int userId) async {
    print("GP userId : $userId");
    try {
       final prefs = await SharedPreferences.getInstance();
       print("RESPONSE++++++++++++++++++++++++++ 1");
       final token = prefs.getString('user_access_token');
       print("RESPONSE++++++++++++++++++++++++++ 2 $token");
      final response = await dio.get(
        "${ApiConstants.USER_PROFILE}/$userId",
       options: Options(
            headers: {
              'Authorization': 'Bearer $token',
              // eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJBUVVzZXJAZ21haWwuY29tIiwianRpIjoiYjAzZWRiMzctMmQ1ZS00NGIxLTlkMDktNDY2ZjBjNmI5M2Q2IiwiaWF0IjoiMTczNTg5ODM1NCIsIlVzZXJJZCI6Ijc4IiwiVXNlck5hbWUiOiJBUSBVc2VyIiwiRW1haWwiOiJBUVVzZXJAZ21haWwuY29tIiwiZXhwIjoxNzM1OTA1NTU0LCJpc3MiOiJZb3VySXNzdWVyTmFtZSIsImF1ZCI6IllvdXJBdWRpZW5jZU5hbWUifQ.WrJnzC-yAgNDirfKhPoOEyeTNB9khdvY9xEvNqQmrtA',
              // ${prefs.getString('user_token')}',
            }
        ),
      );
      print("RESPONSE++++++++++++++++++++++++++ 3");
      if (response.statusCode == 200) {
        // return response.data;
        final data = response.data;
        print("DATA------------$data");
         final value = data;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userName', value['username'].toString());
          await prefs.setString('user_first_name', value['firstName'].toString());
          await prefs.setString('user_last_name', value['lastName'].toString());
          await prefs.setString('user_email', value['email'].toString());
          await prefs.setString('user_phone_number', value['phone'].toString());
          // await prefs.setInt('userId', value['userId']);
          return value;
      } else {
        //  await LoginHelper.clearLoginData();
        //  await SigninProvider().stopTokenRefreshTimer;
        print("RESPONSE++++++++++++++++++++++++++ 4");
        throw Exception("Failed to load user profile");
      }
    } catch (e) {
     // await LoginHelper.clearLoginData();
      throw Exception("Error fetching user profile: $e");
    }
  }

   Future<bool> updateUserProfile(int userId, Map<String, dynamic> updatedData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('user_access_token');
      print("Update Profile Token $token");

      final response = await dio.put(
        '${ApiConstants.USER_PROFILE}/$userId',
        data: updatedData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception("Failed to update user profile");
      }
    } catch (e) {
      print("Error updating profile: $e");
      return false;
    }
  }
}