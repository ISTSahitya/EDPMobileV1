import 'package:edpapp/application/application_provider/application_provider.dart';
import 'package:edpapp/core/utils/app_image.dart';
import 'package:edpapp/features/enviroportal/presentation/pages/enviroportal_map_screen.dart';
import 'package:edpapp/common/api_constants.dart';
import 'package:edpapp/core/utils/custom_divider.dart';
import 'package:edpapp/core/utils/custom_loader.dart';
import 'package:edpapp/core/utils/custom_text.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:edpapp/features/home/presentation/pages/profile_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common/common.dart';
import '../../../../core/utils/custom_button.dart';
import '../../../../core/utils/custom_textfield.dart';
import '../../../../l10n/app_localizations.dart';

class ExploreApplication extends StatefulWidget {
  final int userId;
  final String token;
  static const String routeName = '/feedBackPage';
  const ExploreApplication(
      {super.key, required this.userId, required this.token});

  @override
  State<ExploreApplication> createState() => _ExploreApplicationState();
}

class _ExploreApplicationState extends State<ExploreApplication> {
  String? token;
  String? adToken;
  int? userId;
  String? selectedLanguage;
  bool? selectedtheme;


  void loadLanguage() async {
    String language = await AppSharedPreference.getSelectedLanguageCode();
    bool theme = await AppSharedPreference.getDarkThemeStatus();
    setState(() {
      selectedLanguage = language;
      selectedtheme = theme;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadUserId();
    loadLanguage();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final applicationProvider =
          Provider.of<ApplicationProvider>(context, listen: false);
      applicationProvider.fetchApplications();
    });
  }

  Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getInt('userId');
      token = prefs.getString('user_access_token');
      adToken = prefs.getString('adToken');
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return feedBack(size, widget.userId, widget.token, adToken ?? "",selectedLanguage ??"",selectedtheme ?? false, context);
  }
}

Widget feedBack(
    Size size, int userId, String token, String adToken,String selectedLanguage,bool selectedtheme, BuildContext context) {
  final applicationProvider = Provider.of<ApplicationProvider>(context);
  Size size = MediaQuery.of(context).size;
  bool isTablet = size.width >= 768;
  return BlocProvider(
    create: (context) => HomeBloc()..add(GetDirectionEvent()),
    child: BlocListener<HomeBloc, HomeState>(
      listener: (context, state) async {},
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return PopScope(
            canPop: true,
            child: Directionality(
                textDirection: context.read<HomeBloc>().textDirection == 'rtl'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Scaffold(
                  appBar: PreferredSize(
                    preferredSize: Size(double.infinity, 60),
                    child: AppBar(
                      centerTitle: true,
                      title: Text(
                        "${AppLocalizations.of(context)!.applicationName} (${applicationProvider.applications.length})",
                        style: TextStyle(
                          fontSize: 18,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : AppColors.black,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Omnes",
                        ),
                      ),
                    ),
                  ),
                  body: SafeArea(
                    child: BlocProvider.value(
                      value: context.read<HomeBloc>(),
                      child: Container(
                        height: size.height,
                        width: size.width,
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.black
                              : AppColors.white,
                        ),
                        child: Stack(
                          children: [
                            if (applicationProvider.isLoading)
                              Positioned(child: Loader())
                            else
                              Column(
                                children: [
                                  Expanded(
                                      child: Column(
                                    children: [
                                      Expanded(
                                        child: ListView.builder(
                                          padding: EdgeInsets.all(16),
                                          itemCount: applicationProvider
                                              .applications.length,
                                          itemBuilder: (context, index) {
                                            final item = applicationProvider
                                                .applications[index];
                                            final imageitem =
                                                applicationProvider
                                                    .applications;
                                            // Resolve relative URLs against SITE_URL
                                            final rawUrl = item.url.startsWith('http')
                                                ? item.url
                                                : '${ApiConstants.SITE_URL}/edpweb${item.url}';
                                            String appUrl = '$rawUrl?language=$selectedLanguage&theme=${selectedtheme == true ? 'dark' : 'light'}&token=$token&adtoken=$adToken';
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: GestureDetector(
                                                onTap: () {
                                                  if (item.url.trimRight().replaceAll(RegExp(r'/+$'), '').endsWith('/map')) {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (_) => EnviroportalMapScreen(
                                                          title: context.read<HomeBloc>().textDirection == 'rtl'
                                                              ? item.appNameAr
                                                              : item.appName,
                                                        ),
                                                      ),
                                                    );
                                                  } else {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (_) => WebViewScreen(
                                                          url: appUrl,
                                                          text: context.read<HomeBloc>().textDirection == 'rtl'
                                                              ? item.appNameAr
                                                              : item.appName,
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                  print("Web View Open");
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                    border: Border.all(
                                                      color: Theme.of(context)
                                                                  .brightness ==
                                                              Brightness.dark
                                                          ? Colors.white
                                                              .withOpacity(0.10)
                                                          : Colors.black
                                                              .withOpacity(
                                                                  0.10),
                                                    ),
                                                    color: Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Color(0XFF303031)
                                                        : AppColors.white,
                                                  ),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            16.0),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        GestureDetector(
                                                          // onTap: () => launchUrl(Uri.parse(item.url)),
                                                          child: ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
                                                            child: AppImage(
                                                            imageId: item.imageId,
                                                            height: 106,
                                                            width: 140,
                                                          ),
                                                          ),
                                                        ),
                                                        SizedBox(width: 16),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              GestureDetector(
                                                                // onTap: () => launchUrl(Uri.parse(item.url)),
                                                                child: Text(
                                                                  context.read<HomeBloc>().textDirection ==
                                                                          'rtl'
                                                                      ? item
                                                                          .appNameAr
                                                                      : item
                                                                          .appName,
                                                                  style:
                                                                      TextStyle(
                                                                    fontSize:
                                                                        16,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontFamily:
                                                                        "Omnes",
                                                                  ),
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                  height: 10),
                                                              Text(
                                                                context.read<HomeBloc>().textDirection ==
                                                                        'rtl'
                                                                    ? item
                                                                        .appDescAr
                                                                        .replaceAll(
                                                                            '\r\n',
                                                                            '')
                                                                    : item
                                                                        .appDesc
                                                                        .replaceAll(
                                                                            '\r\n',
                                                                            ''),
                                                                style:
                                                                    TextStyle(
                                                                  fontSize:
                                                                      isTablet
                                                                          ? 15
                                                                          : 12,
                                                                  fontFamily:
                                                                      "Omnes",
                                                                  color: Theme.of(context)
                                                                              .brightness ==
                                                                          Brightness
                                                                              .dark
                                                                      ? Colors
                                                                          .white
                                                                          .withOpacity(
                                                                              0.8)
                                                                      : Colors
                                                                          .black
                                                                          .withOpacity(
                                                                              0.6),
                                                                ),
                                                                maxLines: 2,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                              SizedBox(
                                                                  height: 16),
                                                                  if(ApiConstants.showText == true)
                                                                  SelectableText(
  appUrl,
  style: TextStyle(
    fontSize: isTablet ? 16 : 14,
    fontFamily: "Omnes",
    color: Color(0xFF1199A8),
    fontWeight: FontWeight.bold,
  ),
),
                                                              InkWell(
                                                                //  onTap: () => launchUrl(Uri.parse(item.url)),
                                                                child: Row(
                                                                  children: [
                                                                    Text(
                                                                      AppLocalizations.of(
                                                                              context)!
                                                                          .explore,
                                                                      style:
                                                                          TextStyle(
                                                                        fontSize:
                                                                            14,
                                                                        color: Color(
                                                                            0xFF1199A8),
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                        fontFamily:
                                                                            "Omnes",
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                        width:
                                                                            4),
                                                                    Icon(
                                                                      Icons
                                                                          .arrow_forward,
                                                                      size: 20,
                                                                      color: Color(
                                                                          0xFF1199A8),
                                                                    ),
                                                                  ],
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ))
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )),
          );
        },
      ),
    ),
  );
}


bool _isFeedbackFormEmpty(BuildContext context) {
  final homeBloc = context.read<HomeBloc>();
  return homeBloc.feedbackNameController.text.isEmpty &&
      homeBloc.feedbackEmailController.text.isEmpty &&
      homeBloc.feedbackDescriptionController.text.isEmpty;
}
