import 'package:edpapp/application/application_provider/application_provider.dart';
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
import '../../../../l10n/app_localizations.dart';

class ExploreCataloge extends StatefulWidget {
  final int userId;
  final String token;
  static const String routeName = '/aboutPage';
  const ExploreCataloge({super.key, required this.userId, required this.token});

  @override
  State<ExploreCataloge> createState() => _ExploreCatalogeState();
}

class _ExploreCatalogeState extends State<ExploreCataloge> {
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
      applicationProvider.fetchApplications(widget.userId);
      applicationProvider.fetchThemes(widget.userId);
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
    return aboutUs(size, widget.userId, widget.token, adToken ?? '',selectedLanguage??'',selectedtheme ?? false, context);
  }
}

Widget aboutUs(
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
                backgroundColor: Colors.white,
                appBar: AppBar(
                  centerTitle: true,
                  title: Text(
                    "${AppLocalizations.of(context)!.catalogue} (${applicationProvider.themes.length})",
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
                body: Container(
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
                                    itemCount:
                                        applicationProvider.themes.length,
                                    itemBuilder: (context, index) {
                                      final item =
                                          applicationProvider.themes[index];
                                      final imageitem =
                                          applicationProvider.applications;
                                      // String appUrl = item.url;
                                      // if (item.url ==
                                      //         '${ApiConstants.SITE_URL}/edpweb/eadadmin' ||
                                      //     item.url ==
                                      //         '${ApiConstants.SITE_URL}/edpweb/map') {
                                      //   appUrl =
                                      //       '$appUrl?token=$token&adtoken=$adToken';
                                      // }

Uri baseUri = Uri.parse(item.url);

// Set default query parameters
Map<String, String> queryParams = {'language': selectedLanguage ?? '','theme' : selectedtheme == true ? 'dark' : 'light',};

// Add token/adtoken only for specific URLs
if ((item.url == '${ApiConstants.SITE_URL}/edpweb/eadadmin' ||
     item.url == '${ApiConstants.SITE_URL}/edpweb/map') &&
    userId != null) {
  queryParams.addAll({
    'token': token ??'',
    'adtoken': adToken ??'',
    // 'theme' : selectedtheme == true ? 'dark' : 'light'
  });
}

// Build the final URL safely
String appUrl = baseUri.replace(queryParameters: queryParams).toString();
                                      return Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        WebViewScreen(
                                                          url: appUrl,
                                                          text: context
                                                                      .read<
                                                                          HomeBloc>()
                                                                      .textDirection ==
                                                                  'rtl'
                                                              ? item.themeNameAr
                                                              : item.themeName,
                                                        )));
                                            print("Web View Open");
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: Theme.of(context)
                                                            .brightness ==
                                                        Brightness.dark
                                                    ? Colors.white
                                                        .withOpacity(0.10)
                                                    : Colors.black
                                                        .withOpacity(0.10),
                                              ),
                                              color: Theme.of(context)
                                                          .brightness ==
                                                      Brightness.dark
                                                  ? Color(0XFF303031)
                                                  : AppColors.white,
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(16.0),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  GestureDetector(
                                                    // onTap: () => launchUrl(Uri.parse(item.url)),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      child: Image.network(
                                                        "${ApiConstants.GETIMAGE}/${item.imageId}",
                                                        height: 106,
                                                        width: 140,
                                                        fit: BoxFit.cover,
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
                                                            context
                                                                        .read<
                                                                            HomeBloc>()
                                                                        .textDirection ==
                                                                    'rtl'
                                                                ? item
                                                                    .themeNameAr
                                                                : item
                                                                    .themeName,
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontFamily:
                                                                  "Omnes",
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(height: 10),
                                                        Text(
                                                          context
                                                                      .read<
                                                                          HomeBloc>()
                                                                      .textDirection ==
                                                                  'rtl'
                                                              ? item.themeDescAr
                                                                  .replaceAll(
                                                                      '\r\n',
                                                                      '')
                                                              : item.themeDesc
                                                                  .replaceAll(
                                                                      '\r\n',
                                                                      ''),
                                                          style: TextStyle(
                                                            fontSize: isTablet
                                                                ? 15
                                                                : 12,
                                                            fontFamily: "Omnes",
                                                            color: Theme.of(context)
                                                                        .brightness ==
                                                                    Brightness
                                                                        .dark
                                                                ? Colors.white
                                                                    .withOpacity(
                                                                        0.8)
                                                                : Colors.black
                                                                    .withOpacity(
                                                                        0.6),
                                                          ),
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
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
                                                        SizedBox(height: 16),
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
                                                                  fontSize: 14,
                                                                  fontFamily:
                                                                      "Omnes",
                                                                  color: Color(
                                                                      0xFF1199A8),
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                  width: 4),
                                                              Icon(
                                                                Icons
                                                                    .arrow_forward,
                                                                size: 20,
                                                                color: Color(
                                                                    0xFF1199A8),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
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
          );
        },
      ),
    ),
  );
}
