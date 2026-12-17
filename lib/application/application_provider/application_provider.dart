import 'package:edpapp/application/application_model/application_model.dart';
import 'package:edpapp/application/application_repo/application_repository.dart';
import 'package:flutter/material.dart';

class ApplicationProvider extends ChangeNotifier {
  final ApplicationRepository applicationRepository = ApplicationRepository();
  List<Application> _applications = [];
  List<ThemeModel> _themes = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // ApplicationProvider({required this.applicationRepository});
 List<ThemeModel> get themes => _themes;
  List<Application> get applications => _applications;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Fetch applications
  Future<void> fetchApplications() async {
    _isLoading = true;
    notifyListeners();

    try {
      _applications = await applicationRepository.getApplications();
      _errorMessage = '';
    } catch (e) {
      _errorMessage = 'Failed to load applications';
    }

    _isLoading = false;
    notifyListeners();
  }
  Future<void> fetchThemes() async {
    _isLoading = true;
    notifyListeners();

    try {
      _themes = await applicationRepository.getThemes();
      _errorMessage = '';
    } catch (e) {
      _errorMessage = 'Failed to load themes';
    }

    _isLoading = false;
    notifyListeners();
  }
}
