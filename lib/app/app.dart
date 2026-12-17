import 'package:edpapp/features/home/presentation/pages/home_page.dart';
import 'package:edpapp/features/home/presentation/pages/landing_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/common.dart';
import 'package:edpapp/common/video_service.dart';
import '../core/utils/connectivity_check.dart';
import '../core/utils/custom_loader.dart';
import '../features/home/application/home_bloc.dart';
import 'localization.dart';
import '../features/loading/application/loader_bloc.dart';
import '../l10n/app_localizations.dart';
import 'package:video_player/video_player.dart';
import 'dart:async';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
            create: (context) =>
                LocalizationBloc()..add(LocalizationGetEvent())),
        BlocProvider(create: (context) => LoaderBloc()),
        BlocProvider(create: (context) => HomeBloc()),
      ],
      child: BlocBuilder<LocalizationBloc, LocalizationState>(
        builder: (context, state) {         
          Locale locale =
              (state is LocalizationInitialState && state.locale != null)
                  ? state.locale!
                  : const Locale('en');
          bool isDark =
              (state is LocalizationInitialState) ? state.isDark : false;    
          return MaterialApp(
            scaffoldMessengerKey: scaffoldMessengerKey,
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            theme: AppThemes.applicationDefaultTheme(),
            onGenerateRoute: AppRoutes.onGenerateRoutes,
            // onUnknownRoute: AppRoutes.onUnknownRoute,
            initialRoute: HomePage.routeName,
            title: 'Al-Daleela',
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            darkTheme: AppThemes.darkTheme(),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SplashScreen(),
          );
        },
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  static const String routeName = '/splash';

  const SplashScreen({super.key});
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    VideoService.instance.initialize();
    Timer(Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
                      ? Color(0XFF121213)
                      : AppColors.secondary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/splashLogo1.png',
              width: 250,
              height: 250,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 16),
                // Text(
                //   'Environmental Data Platform EDP',
                //   style: TextStyle(
                //     fontSize: 16,
                //     color: Theme.of(context).brightness == Brightness.dark
                //       ? AppColors.white.withOpacity(0.7)
                //       : Color(0XFF121213),
                //     // fontWeight: FontWeight.w600,
                //   ),
                //   textAlign: TextAlign.center,
                // ),
          ],
        ),
      ),
    );
  }
}

