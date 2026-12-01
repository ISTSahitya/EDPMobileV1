import 'package:dio/dio.dart';
import 'package:edpapp/common/api_constants.dart';

class ForgotPassRepository {
  final Dio dio = Dio();

  Future<Map<String, dynamic>> postForgotPassword(String email) async {
      dio.interceptors.add(InterceptorsWrapper(
    onResponse: (response, handler) {
      // Let successful responses pass through
      handler.next(response);
    },
    onError: (DioException error, handler) {
  if (error.response?.statusCode == 400) {
    // Convert the error into a successful response
    final mockResponse = Response(
      requestOptions: error.requestOptions,
      data: {"message": error.response?.data['message'],"status" : "error"},
      statusCode: 200,
    );
    handler.resolve(mockResponse);
  } else {
    handler.next(error); // Continue error chain
  }
}
  ));
    try {
      final response = await dio.post(
        ApiConstants.FORGOT_PASSWORD,
        data: {
          "email": email,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception("Failed to send forgot password request");
      }
    } catch (e) {
      throw Exception("Error in forgot password request: $e");
    }
  }
}
