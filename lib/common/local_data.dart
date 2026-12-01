import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSharedPreference {
  // SET LOCAL DATA
  static Future setSelectedLanguageCode(String choosenLanguage) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('choosenLanguage', choosenLanguage);
  }

  static Future setLanguageDirection(String direction) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('direction', direction);
  }

  static Future setToken(String token) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('token', token);
  }

  static Future setUserId(String userId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('userId', userId);
  }

  static Future setLoginStatus(bool loginStatus) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setBool('login', loginStatus);
  }

  static Future setDarkThemeStatus(bool darkTheme) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setBool('dark', darkTheme);
  }

  static Future setMapType(String setMapType) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('mapType', setMapType);
  }

  static Future setUserDetails(String userDetails) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('userDetails', userDetails);
  }

  // GET LOCAL DATA
  static Future<String> getSelectedLanguageCode() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('choosenLanguage') ?? 'en';
  }

  static Future<String> getUserDetails() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('userDetails') ?? "";
  }

  static Future<String> getLanguageDirection() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('direction') ?? 'ltr';
  }

  static Future<String> getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? '';
  }

  static Future<String> getUserId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId') ?? '';
  }

  static Future getLoginStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('login') ?? false;
  }

  static Future getDarkThemeStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('dark') ?? false;
  }

  static Future<String> getMapType() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('mapType') ?? '';
  }

  // CLEAR
  static Future clear() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.clear();
  }
}

void printWrapped(String text) {
  final pattern = RegExp('.{1,800}'); // 800 is the size of each chunk
  pattern.allMatches(text).forEach((match) => debugPrint(match.group(0)));
}
