import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/common/app_constants.dart';
import 'package:edpapp/common/app_images.dart';
import 'package:edpapp/common/app_text_styles.dart';
import 'package:edpapp/core/utils/custom_background.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/features/home/presentation/pages/base_map_page.dart';
import 'package:edpapp/features/home/presentation/pages/book_marks_page.dart';
import 'package:edpapp/features/home/presentation/pages/catalogue.dart';
import 'package:edpapp/features/home/presentation/pages/profile_menu.dart';
import 'package:edpapp/features/home/presentation/widgets/signin_widgets.dart';
import 'package:edpapp/features/home/presentation/widgets/signup_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/utils/custom_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/home_bloc.dart';

class HomePage extends StatefulWidget {
  static const String routeName = '/homePage';

  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  @override
  void initState() {
    _loadUserId();
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  int? userId;
  String? token;

  Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getInt('userId'); // Load userId from SharedPreferences
      token = prefs.getString('user_access_token');
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return builderWidget(size);
  }

  Widget builderWidget(Size size) {
    return BlocProvider(
      create: (context) => HomeBloc()
        ..add(GetDirectionEvent())
        ..add(GetLayersEvent()),
      child: BlocListener<HomeBloc, HomeState>(
        listener: (context, state) async {},
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            bool isMobile = size.width < 768;
            bool isTablet = size.width >= 768 && size.width < 1024;
             final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
            return PopScope(
              canPop: true,
              child: Directionality(
                textDirection: context.read<HomeBloc>().textDirection == 'rtl'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Scaffold(
                  resizeToAvoidBottomInset: false,
                  key: context.read<HomeBloc>().scaffoldKey,
                  // drawer: sideMenu(context, size),
                  body: Stack(
                    alignment: Alignment.center,
                    children: [
                      context.read<HomeBloc>().menu == 0
                          ? BaseMapPage(
                              userId: userId ?? 0,
                              token: token ?? '',
                            )
                          : context.read<HomeBloc>().menu == 1
                              ? BookMarksPage(
                                  userId: userId ?? 0,
                                )
                              : context.read<HomeBloc>().menu == 2
                                  ? CataloguePage(
                                      userId: userId ?? 0,
                                    )
                                  : (context.read<HomeBloc>().menu == 3)
                                      ? ProfileMenu()
                                      : (context.read<HomeBloc>().menu == 0)
                                          ? CataloguePage(
                                              userId: userId ?? 0,
                                            )
                                          : BaseMapPage(
                                              userId: userId ?? 0,
                                              token: token ?? ''),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          width: size.width,
                          // height: size.width * 0.11, // Adjust height for your navbar
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.black
                              : AppColors.white, // Background color
                          child: isMobile
                              ? Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    // Home button
                                    InkWell(
                                      onTap: () {
                                        context.read<HomeBloc>().add(
                                            ChangeMenuEvent(choosenMenu: 0));
                                      },
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // if (context.read<HomeBloc>().menu == 0|| context.watch<HomeBloc>().menu == null)
                                          AnimatedOpacity(
                                            opacity: (context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        0 ||
                                                    context
                                                            .watch<HomeBloc>()
                                                            .menu ==
                                                        null)
                                                ? 1.0
                                                : 0.0,
                                            duration:
                                                const Duration(milliseconds: 0),
                                            child: Container(
                                              height: 2,
                                              width: 50,
                                              color: Color(0xFF1199A8),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Image.asset(
                                            'assets/images/home.png',
                                            color: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        0 ||
                                                    context
                                                            .watch<HomeBloc>()
                                                            .menu ==
                                                        null
                                                ? Color(0xFF1199A8)
                                                : Theme.of(context)
                                                            .brightness ==
                                                        Brightness.dark
                                                    ? Colors.white
                                                    : Color(0XFF5A5A5A),
                                            height: 24,
                                            // scale: 24,
                                          ),
                                          const SizedBox(height: 4),

                                          Text(
                                            AppLocalizations.of(context)!.home,
                                            style: TextStyle(
                                                color: context
                                                                .read<
                                                                    HomeBloc>()
                                                                .menu ==
                                                            0 ||
                                                        context
                                                                .watch<
                                                                    HomeBloc>()
                                                                .menu ==
                                                            null
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                                fontSize: 13.0,
                                                fontWeight: context
                                                                .read<
                                                                    HomeBloc>()
                                                                .menu ==
                                                            0 ||
                                                        context
                                                                .watch<
                                                                    HomeBloc>()
                                                                .menu ==
                                                            null
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontFamily: "Omnes"),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                    // Application button
                                    InkWell(
                                      onTap: () {
                                        context.read<HomeBloc>().add(
                                            ChangeMenuEvent(choosenMenu: 1));
                                      },
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // if (context.read<HomeBloc>().menu == 1)
                                          AnimatedOpacity(
                                            opacity: (context
                                                        .read<HomeBloc>()
                                                        .menu ==
                                                    1)
                                                ? 1.0
                                                : 0.0,
                                            duration:
                                                const Duration(milliseconds: 0),
                                            child: Container(
                                              height: 2,
                                              width: 50,
                                              color: Color(0xFF1199A8),
                                            ),
                                          ),
                                          const SizedBox(height: 4),

                                          Image.asset(
                                            'assets/images/application.png',
                                            color:
                                                context.read<HomeBloc>().menu ==
                                                        1
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                            height: 24,
                                            // scale: 24,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            AppLocalizations.of(context)!
                                                .applicationName,
                                            style: TextStyle(
                                                color: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        1
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                                fontSize: 13.0,
                                                fontWeight: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        1
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontFamily: "Omnes"),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                    // Catalogue button
                                    InkWell(
                                      onTap: () {
                                        context.read<HomeBloc>().add(
                                            ChangeMenuEvent(choosenMenu: 2));
                                      },
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // if (context.read<HomeBloc>().menu == 2)
                                          AnimatedOpacity(
                                            opacity: (context
                                                        .read<HomeBloc>()
                                                        .menu ==
                                                    2)
                                                ? 1.0
                                                : 0.0,
                                            duration:
                                                const Duration(milliseconds: 0),
                                            child: Container(
                                              height: 2,
                                              width: 50,
                                              color: Color(0xFF1199A8),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Image.asset(
                                            'assets/images/catalogue.png',
                                            color:
                                                context.read<HomeBloc>().menu ==
                                                        2
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                            height: 24,
                                            // scale: 24,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            AppLocalizations.of(context)!
                                                .catalogue,
                                            style: TextStyle(
                                                color: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        2
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                                fontSize: 13.0,
                                                fontWeight: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        2
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontFamily: "Omnes"),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                    // Profile button
                                    InkWell(
                                      onTap: () {
                                        context.read<HomeBloc>().add(
                                            ChangeMenuEvent(choosenMenu: 3));
                                      },
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // if (context.read<HomeBloc>().menu == 3)
                                          AnimatedOpacity(
                                            opacity: (context
                                                        .read<HomeBloc>()
                                                        .menu ==
                                                    3)
                                                ? 1.0
                                                : 0.0,
                                            duration:
                                                const Duration(milliseconds: 0),
                                            child: Container(
                                              height: 2,
                                              width: 50,
                                              color: Color(0xFF1199A8),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Image.asset(
                                            'assets/images/profile.png',
                                            color:
                                                context.read<HomeBloc>().menu ==
                                                        3
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                            height: 24,
                                            // scale: 24,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            AppLocalizations.of(context)!
                                                .profile,
                                            style: TextStyle(
                                                color: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        3
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                                fontSize: 13.0,
                                                fontWeight: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        3
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontFamily: "Omnes"),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    // Home button
                                    InkWell(
                                      onTap: () {
                                        context.read<HomeBloc>().add(
                                            ChangeMenuEvent(choosenMenu: 0));
                                      },
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // if (context.read<HomeBloc>().menu == 0|| context.watch<HomeBloc>().menu == null)
                                          AnimatedOpacity(
                                            opacity: (context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        0 ||
                                                    context
                                                            .watch<HomeBloc>()
                                                            .menu ==
                                                        null)
                                                ? 1.0
                                                : 0.0,
                                            duration:
                                                const Duration(milliseconds: 0),
                                            child: Container(
                                              height: 4,
                                              width: 60,
                                              color: Color(0xFF1199A8),
                                              // decoration: BoxDecoration(
                                              //  color :Color(0xFF1199A8),
                                              //   borderRadius: BorderRadius.circular(2),
                                              // ),
                                              // Top border for the active item
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Image.asset(
                                            'assets/images/home.png',
                                            color: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        0 ||
                                                    context
                                                            .watch<HomeBloc>()
                                                            .menu ==
                                                        null
                                                ? Color(0xFF1199A8)
                                                : Theme.of(context)
                                                            .brightness ==
                                                        Brightness.dark
                                                    ? Colors.white
                                                    : Color(0XFF5A5A5A),
                                            height: 40,
                                            // scale: 24,
                                          ),
                                          const SizedBox(height: 4),

                                          Text(
                                            AppLocalizations.of(context)!.home,
                                            style: TextStyle(
                                                color: context
                                                                .read<
                                                                    HomeBloc>()
                                                                .menu ==
                                                            0 ||
                                                        context
                                                                .watch<
                                                                    HomeBloc>()
                                                                .menu ==
                                                            null
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                                fontSize: 20.0,
                                                fontWeight: context
                                                                .read<
                                                                    HomeBloc>()
                                                                .menu ==
                                                            0 ||
                                                        context
                                                                .watch<
                                                                    HomeBloc>()
                                                                .menu ==
                                                            null
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontFamily: "Omnes"),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                    // Application button
                                    InkWell(
                                      onTap: () {
                                        context.read<HomeBloc>().add(
                                            ChangeMenuEvent(choosenMenu: 1));
                                      },
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // if (context.read<HomeBloc>().menu == 1)
                                          AnimatedOpacity(
                                            opacity: (context
                                                        .read<HomeBloc>()
                                                        .menu ==
                                                    1)
                                                ? 1.0
                                                : 0.0,
                                            duration:
                                                const Duration(milliseconds: 0),
                                            child: Container(
                                              height: 4,
                                              width: 60,
                                              color: Color(0xFF1199A8),
                                            ),
                                          ),
                                          const SizedBox(height: 4),

                                          Image.asset(
                                            'assets/images/application.png',
                                            color:
                                                context.read<HomeBloc>().menu ==
                                                        1
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                            height: 40,
                                            // scale: 24,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            AppLocalizations.of(context)!
                                                .applicationName,
                                            style: TextStyle(
                                                color: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        1
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                                fontSize: 20.0,
                                                fontWeight: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        1
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontFamily: "Omnes"),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                    // Catalogue button
                                    InkWell(
                                      onTap: () {
                                        context.read<HomeBloc>().add(
                                            ChangeMenuEvent(choosenMenu: 2));
                                      },
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // if (context.read<HomeBloc>().menu == 2)
                                          AnimatedOpacity(
                                            opacity: (context
                                                        .read<HomeBloc>()
                                                        .menu ==
                                                    2)
                                                ? 1.0
                                                : 0.0,
                                            duration:
                                                const Duration(milliseconds: 0),
                                            child: Container(
                                              height: 4,
                                              width: 60,
                                              color: Color(0xFF1199A8),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Image.asset(
                                            'assets/images/catalogue.png',
                                            color:
                                                context.read<HomeBloc>().menu ==
                                                        2
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                            height: 40,
                                            // scale: 24,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            AppLocalizations.of(context)!
                                                .catalogue,
                                            style: TextStyle(
                                                color: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        2
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                                fontSize: 20.0,
                                                fontWeight: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        2
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontFamily: "Omnes"),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                    // Profile button
                                    InkWell(
                                      onTap: () {
                                        context.read<HomeBloc>().add(
                                            ChangeMenuEvent(choosenMenu: 3));
                                      },
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // if (context.read<HomeBloc>().menu == 3)
                                          AnimatedOpacity(
                                            opacity: (context
                                                        .read<HomeBloc>()
                                                        .menu ==
                                                    3)
                                                ? 1.0
                                                : 0.0,
                                            duration:
                                                const Duration(milliseconds: 0),
                                            child: Container(
                                              height: 4,
                                              width: 60,
                                              color: Color(0xFF1199A8),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Image.asset(
                                            'assets/images/profile.png',
                                            color:
                                                context.read<HomeBloc>().menu ==
                                                        3
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                            height: 40,
                                            // scale: 24,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            AppLocalizations.of(context)!
                                                .profile,
                                            style: TextStyle(
                                                color: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        3
                                                    ? Color(0xFF1199A8)
                                                    : Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                        : Color(0XFF5A5A5A),
                                                fontSize: 20.0,
                                                fontWeight: context
                                                            .read<HomeBloc>()
                                                            .menu ==
                                                        3
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontFamily: "Omnes"),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
