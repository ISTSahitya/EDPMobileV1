import 'package:edpapp/application/application_model/application_model.dart';
import 'package:dio/dio.dart';
import 'package:edpapp/common/api_constants.dart';

class ApplicationRepository {
  final Dio dio = Dio();

  // ApplicationRepository({required this.dio});

  // Method to fetch applications by userId
  Future<List<Application>> getApplications(int userId) async {
    try {
      final response = await dio.get(ApiConstants.GET_APPLICATION_THEMES,
       queryParameters: {'userId': userId});

      if (response.statusCode == 200) {
        List<Application> applications = (response.data['applications'] as List)
            .map((data) => Application.fromJson(data))
            .toList();
        return applications;
      } else {
        throw Exception('Failed to load applications');
      }
    } catch (e) {
      throw Exception('Failed to load applications: $e');
    }
  }
  Future<List<ThemeModel>> getThemes(int userId) async {
    try {
      final response = await dio.get(ApiConstants.GET_APPLICATION_THEMES, queryParameters: {'userId': userId});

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
