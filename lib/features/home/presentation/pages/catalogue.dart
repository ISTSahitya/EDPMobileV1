import 'package:edpapp/application/application_provider/application_provider.dart';
import 'package:edpapp/common/api_constants.dart';
import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/common/local_data.dart';
import 'package:edpapp/core/utils/custom_loader.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:edpapp/features/home/presentation/pages/profile_menu.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class CataloguePage extends StatefulWidget {
  final int userId;
  const CataloguePage({super.key, required this.userId});

  @override
  State<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends State<CataloguePage> {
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
    loadLanguage();
    _loadUserId();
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
    final applicationProvider = Provider.of<ApplicationProvider>(context);
    Size size = MediaQuery.of(context).size;
    bool isTablet = size.width >= 768; // Tablet view detection
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: Text(
          "${AppLocalizations.of(context)!.catalogue} (${applicationProvider.themes.length})",
          style: TextStyle(
            fontSize: isTablet ? 22 : 18,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : AppColors.black,
            fontWeight: FontWeight.bold,
            fontFamily: "Omnes",
          ),
        ),
      ),
      body: SafeArea(
        child: BlocProvider.value(
          value: context.read<HomeBloc>(),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: isTablet ? 40 : 16),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.black
                  : AppColors.white,
            ),
            child: applicationProvider.isLoading
                ? Center(child: Loader())
                : applicationProvider.themes.isEmpty
                    ? Center(child: Text('No applications available'))
                    : Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              itemCount: applicationProvider.themes.length,
                              itemBuilder: (context, index) {
                                final item = applicationProvider.themes[index];
                                // String appUrl = item.url;
                                // if (item.url ==
                                //         '${ApiConstants.SITE_URL}/edpweb/eadadmin' ||
                                //     item.url ==
                                //         '${ApiConstants.SITE_URL}/edpweb/map') {
                                //   if (userId != null) {
                                //     appUrl =
                                //         '$appUrl?token=$token&adtoken=$adToken&language=$selectedLanguage';
                                //   }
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
    
  });
}

// Build the final URL safely
String appUrl = baseUri.replace(queryParameters: queryParams).toString();

                                return Padding(
                                  padding: EdgeInsets.only(
                                      bottom: isTablet ? 20 : 10),
                                  child: GestureDetector(
                                    onTap: () {
                                      print("ARABIC : ${item.themeNameAr}");
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  WebViewScreen(
                                                    url: appUrl,
                                                    text: isRTL ? item.themeNameAr : item.themeName,
                                                    //  AppLocalizations.of(context)!
                                                    //     .catalogue,
                                                  )));
                                      print("Web View Open : $appUrl");
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.all(isTablet ? 24 : 16),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          width: 0.7,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? Colors.white.withOpacity(0.10)
                                              : Colors.black.withOpacity(0.10),
                                        ),
                                        color: Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? Color(0XFF303031)
                                            : AppColors.white,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          GestureDetector(
                                            // onTap: () => launchUrl(Uri.parse(item.url)),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: Image.network(
                                                "${ApiConstants.GETIMAGE}/${item.imageId}",
                                                height: isTablet ? 140 : 106,
                                                width: isTablet ? 180 : 140,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: isTablet ? 24 : 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                GestureDetector(
                                                  // onTap: () => launchUrl(Uri.parse(item.url)),
                                                  child: Text(
                                                    context
                                                                .read<
                                                                    HomeBloc>()
                                                                .textDirection ==
                                                            'rtl'
                                                        ? item.themeNameAr
                                                        : item.themeName,
                                                    style: TextStyle(
                                                      fontSize:
                                                          isTablet ? 20 : 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontFamily: "Omnes",
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                    height: isTablet ? 14 : 10),
                                                Text(
                                                  context
                                                              .read<HomeBloc>()
                                                              .textDirection ==
                                                          'rtl'
                                                      ? item.themeDescAr
                                                          .replaceAll(
                                                              '\r\n', '')
                                                      : item.themeDesc
                                                          .replaceAll(
                                                              '\r\n', ''),
                                                  style: TextStyle(
                                                    fontSize:
                                                        isTablet ? 18 : 12,
                                                    fontFamily: "Omnes",
                                                    color: Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? Colors.white
                                                            .withOpacity(0.8)
                                                        : Colors.black
                                                            .withOpacity(0.6),
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                                                SizedBox(
                                                    height: isTablet ? 20 : 16),
                                                InkWell(
                                                  // onTap: () => launchUrl(Uri.parse(item.url)),
                                                  child: Row(
                                                    children: [
                                                      Text(
                                                        AppLocalizations.of(
                                                                context)!
                                                            .explore,
                                                        style: TextStyle(
                                                          fontSize: isTablet
                                                              ? 16
                                                              : 14,
                                                          color:
                                                              Color(0xFF1199A8),
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontFamily: "Omnes",
                                                        ),
                                                      ),
                                                      SizedBox(width: 4),
                                                      Icon(
                                                        Icons.arrow_forward,
                                                        size:
                                                            isTablet ? 22 : 20,
                                                        color:
                                                            Color(0xFF1199A8),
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
                                );
                              },
                            ),
                          ),
                          SizedBox(
                            height: size.height * 0.076,
                          )
                        ],
                      ),
          ),
        ),
      ),
    );
  }
}
