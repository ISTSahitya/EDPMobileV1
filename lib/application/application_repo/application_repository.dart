import 'package:edpapp/application/application_model/application_model.dart';
import 'package:dio/dio.dart';
import 'package:edpapp/common/api_constants.dart';
import 'package:flutter/foundation.dart';

class ApplicationRepository {
  final Dio dio = Dio()
    ..interceptors.add(LogInterceptor(
      requestHeader: true,
      requestBody: true,
      responseHeader: false,
      responseBody: true,
      error: true,
    ));

  // ApplicationRepository({required this.dio});

  // Method to fetch applications
  Future<List<Application>> getApplications() async {
    try {
      debugPrint('>>> GET ${ApiConstants.GET_APPLICATION_THEMES}');
      final response = await dio.get(ApiConstants.GET_APPLICATION_THEMES);
      debugPrint('>>> STATUS: ${response.statusCode}');
      debugPrint('>>> BODY: ${response.data}');

      if (response.statusCode == 200) {
        List<Application> applications = (response.data['applications'] as List)
            .map((data) => Application.fromJson(data))
            .toList();
        debugPrint('>>> APPS: ${applications.map((a) => 'id=${a.id} imageId=${a.imageId} name=${a.appName}').join(', ')}');
        return applications;
      } else {
        throw Exception('Failed to load applications');
      }
    } catch (e) {
      debugPrint('>>> ERROR: $e');
      throw Exception('Failed to load applications: $e');
    }
  }
  Future<List<ThemeModel>> getThemes() async {
    try {
      final response = await dio.get(ApiConstants.GET_APPLICATION_THEMES);

      if (response.statusCode == 200) {
        List<ThemeModel> themes = (response.data['themes'] as List)
            .map((data) => ThemeModel.fromJson(data))
            .toList();
        return themes;
      } else {
        throw Exception('Failed to load themes');
      }
    } catch (e) {
      throw Exception('Failed to load themes: $e');
    }
  }
}
