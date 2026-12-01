import 'package:edpapp/common/api_constants.dart';
import 'package:dio/dio.dart';

class SignUpRepository {
  final Dio _dio = Dio();

  Future<Response?> signUp(Map<String, dynamic> data) async {

    try {
      final Response response = await _dio.post(
        ApiConstants.USER_REGISTER,
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );
      return response;
    } catch (e) {
      if (e is DioException) {
        // Handle Dio-specific errors
        print('DioError: ${e.response?.data ?? e.message}');
        return e.response;
      } else {
        print('Error: ${e.toString()}');
        return null;
      }
    }
  }
}
