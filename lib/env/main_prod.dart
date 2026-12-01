import 'package:edpapp/application/application_provider/application_provider.dart';
import 'package:edpapp/change_password/provider/change_password_provider.dart';
import 'package:edpapp/forget_password/provider/forget_password_provider.dart';
import 'package:edpapp/signIn/signIn_provider/signIn_provider.dart';
import 'package:edpapp/signup/signUp_provider/signUp_provider.dart';
import 'package:edpapp/user_profile/user_provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/app.dart';
import '../../../../common/common.dart';
import '../../../../env/flavor_config.dart';

Future<void> main() async {
  const values = FlavorValues(
    baseUrl: '',
    logNetworkInfo: true,
    authProvider: ' ',
  );

  FlavorConfig(
    flavor: Flavor.production,
    name: 'Release',
    color: Colors.white,
    values: values,
  );

  await commonSetup();

  // runApp(const MyApp());
   runApp( MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApplicationProvider()),
        ChangeNotifierProvider(create: (_) => SignUpProvider()),
        ChangeNotifierProvider(create: (_) => SigninProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ForgotPassProvider()),
        ChangeNotifierProvider(create: (_) => ChangePassProvider()),
      ],
      child: const MyApp(),
    ),);
}
