import 'dart:async';
import 'dart:math';
import 'dart:ui';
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
import '../../../../env/flavor_config.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
  final windowSize = window.physicalSize;
  final pixelRatio = window.devicePixelRatio;
  final width = windowSize.width / pixelRatio;
  final height = windowSize.height / pixelRatio;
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
// import 'dart:async';


// import 'package:edpapp/application/application_provider/application_provider.dart';
// import 'package:edpapp/change_password/provider/change_password_provider.dart';
// import 'package:edpapp/forget_password/provider/forget_password_provider.dart';
// import 'package:edpapp/signIn/signIn_provider/signIn_provider.dart';
// import 'package:edpapp/signIn/signIn_repo/signIn_repository.dart';
// import 'package:edpapp/signup/signUp_provider/signUp_provider.dart';
// import 'package:edpapp/user_profile/user_provider/user_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../../../app/app.dart';
// import '../../../../common/common.dart';
// import '../../../../env/flavor_config.dart';
// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
// Future<void> main() async {
//     WidgetsFlutterBinding.ensureInitialized();
//   const values = FlavorValues(
//     baseUrl: AppConstants.baseUrl,
//     logNetworkInfo: true,
//     authProvider: ' ',
//   );

//   FlavorConfig(
//     flavor: Flavor.dev,
//     name: 'DEV',
//     color: Colors.white,
//     values: values,
//   );
//   await commonSetup();
//     SystemChrome.setPreferredOrientations([
//   DeviceOrientation.portraitUp,
//   DeviceOrientation.portraitDown,
//   DeviceOrientation.landscapeLeft,
//   DeviceOrientation.landscapeRight,
// ]).then((_) {


//   // runApp(const MyApp());
//    runApp( MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => ApplicationProvider()),
//         ChangeNotifierProvider(create: (_) => SignUpProvider()),
//         ChangeNotifierProvider(create: (_) => SigninProvider()),
//         ChangeNotifierProvider(create: (_) => UserProvider()),
//         ChangeNotifierProvider(create: (_) => ForgotPassProvider()),
//         ChangeNotifierProvider(create: (_) => ChangePassProvider()),
//       ],
//       child: const MyApp(),
//     ),
//     );
//       });
//     // //Initiall One Time
//     // checkAndRefreshToken();
    
//     // //Timing to Check
//     // Timer.periodic(Duration(minutes: 30), (timer){
//     //   print("Attempting to refresh token...");
//     //   checkAndRefreshToken();
//     // });
// }


// // Future<void> checkAndRefreshToken() async {
// //   final SharedPreferences prefs = await SharedPreferences.getInstance();

// //   String? storedToken = prefs.getString('user_access_token');
// //   String? storedExpiryTime = prefs.getString('login_expiry_time');
// //   print("Old token : $storedToken");


// //   if (storedToken != null && storedExpiryTime != null) {
// //     DateTime currentTime = DateTime.now();
// //     DateTime expiryTime = DateTime.parse(storedExpiryTime);

// //     if (currentTime.isAfter(expiryTime)) {
// //       print("Token is expired. Regenerating...");
// //       await SigninRepository().reGenerateToken();
// //       String? newToken = prefs.getString('user_access_token');
// //       print("New token : $newToken");
// //       print("New token saved!");
// //     } else {
// //       print("Token is still valid.");
// //     }
// //   } else {
// //     print("No stored token found.");
// //   }
// // }