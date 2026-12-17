import 'dart:async';
import 'dart:math';
import 'package:arcgis_maps/arcgis_maps.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:edpapp/application/application_provider/application_provider.dart';
import 'package:edpapp/change_password/provider/change_password_provider.dart';
import 'package:edpapp/forget_password/provider/forget_password_provider.dart';
import 'package:edpapp/signIn/signIn_provider/signIn_provider.dart';
import 'package:edpapp/signIn/signIn_repo/signIn_repository.dart';
import 'package:edpapp/signup/signUp_provider/signUp_provider.dart';
import 'package:edpapp/user_profile/user_provider/user_provider.dart';

import '../../../../app/app.dart';
import '../../../../common/common.dart';
import '../../../../common/app_constants.dart';
import '../../../../env/flavor_config.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ArcGISEnvironment.apiKey = AppConstants.mapKey;

  // 🔧 Set up app flavor
  const values = FlavorValues(
    baseUrl: AppConstants.baseUrl,
    logNetworkInfo: true,
    authProvider: ' ',
  );

  FlavorConfig(
    flavor: Flavor.dev,
    name: 'DEV',
    color: Colors.white,
    values: values,
  );

  // ✅ Determine if device is a tablet (diagonal >= 7 inches)
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final physicalSize = view.physicalSize;
  final pixelRatio = view.devicePixelRatio;
  final width = physicalSize.width / pixelRatio;
  final height = physicalSize.height / pixelRatio;
  final diagonalInInches = sqrt(width * width + height * height) / 160;

  final bool isTablet = diagonalInInches >= 7;

  // ⏳ Do common setup
  await commonSetup();

  // 🔄 Set preferred orientations
  if (isTablet) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  } else {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // 🚀 Run the app
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApplicationProvider()),
        ChangeNotifierProvider(create: (_) => SignUpProvider()),
        ChangeNotifierProvider(create: (_) => SigninProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ForgotPassProvider()),
        ChangeNotifierProvider(create: (_) => ChangePassProvider()),
      ],
      child: const MyApp(),
    ),
  );
}