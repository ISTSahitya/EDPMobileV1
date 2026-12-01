import 'package:edpapp/application/application_provider/application_provider.dart';
import 'package:edpapp/common/api_constants.dart';
import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/common/local_data.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_loader.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:edpapp/features/home/presentation/pages/explore_catalogue.dart';
import 'package:edpapp/features/home/presentation/pages/book_marks_page.dart';
import 'package:edpapp/features/home/presentation/pages/catalogue.dart';
import 'package:edpapp/features/home/presentation/pages/profile_menu.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';


class CarouselWidget extends StatefulWidget {
  final int userId;
  final String token;
  final String title;
  final String description;

  const CarouselWidget({super.key, 
    required this.title,
    required this.description, required this.userId, required this.token,
  });

  @override
  _CarouselWidgetState createState() => _CarouselWidgetState();
}

class _CarouselWidgetState extends State<CarouselWidget> {
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    loadLanguage();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final applicationProvider = Provider.of<ApplicationProvider>(context, listen: false);
      applicationProvider.fetchThemes(widget.userId);
    });
  }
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

Future<void> _loadUserId() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  setState(() {
    userId = prefs.getInt('userId'); // Load userId from SharedPreferences
    token = prefs.getString('user_access_token');
    adToken = prefs.getString('adToken');
  });
}
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    bool isMobile = size.width < 768;
    bool isTablet = size.width >= 768 && size.width < 1024;    
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    // Get the ApplicationProvider
    final applicationProvider = Provider.of<ApplicationProvider>(context);

    // Fetch the applications or themes dynamically
    final carouselItems = applicationProvider.themes.take(3);
final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Theme.of(context).brightness == Brightness.dark
              ? Color(0xff303031)
              : Color(0XFFF6F7F8),
        ),
        child: isMobile
            ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Padding(
              padding: const EdgeInsets.only(left: 20, top: 20,right: 20,bottom: 10),
              child: Text(
                widget.title,
                style: TextStyle(
                  fontSize: size.width * 0.045,
                  fontWeight: FontWeight.w700,
                  fontFamily: "Omnes",
                ),
              ),
            ),
            // Description
            Padding(
              padding: const EdgeInsets.only(left: 20,right: 20),
              child: Text(
                widget.description,
                style:TextStyle(fontSize: size.width * 0.035,color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withOpacity(0.7)
              : Colors.grey[700],
                fontFamily: "Omnes",),
              ),
            ),
            SizedBox(height: size.height * 0.025),

            // Carousel
            // applicationProvider.isLoading
            //     ? Center(child: Loader()) // Loading indicator
            //     : carouselItems.isEmpty
            //         ? Center(child: Text('No items available')) // Empty state
                     SizedBox(
                        height: size.width * 0.921, // Set height directly here
                        child: CarouselSlider(
                          options: CarouselOptions(
                            // height: 350.0,
                            initialPage: 1,
                            autoPlay: true,
                            enlargeCenterPage: true,
                            aspectRatio: 10 / 9,
                            autoPlayCurve: Curves.fastOutSlowIn,
                            enableInfiniteScroll: true,
                            autoPlayAnimationDuration: Duration(milliseconds: 600),
                            viewportFraction: 0.68,
                            onPageChanged: (index, reason) {
                              setState(() {
                                currentIndex = index;
                              });
                            },
                          ),
                          items: carouselItems.map((item) {
                            final title = context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName;
                            final description = context.read<HomeBloc>().textDirection == 'rtl' ? item.themeDescAr : item.themeDesc;
                            final imageUrl = '${ApiConstants.GETIMAGE}/${item.imageId}';
                            // String appUrl = item.url;
                          
                            //     if (item.url == '${ApiConstants.SITE_URL}/edpweb/eadadmin' ||
                            //         item.url == '${ApiConstants.SITE_URL}/edpweb/map') {
                            //       appUrl = '$appUrl?token=$token&adtoken=$adToken';
                            //                                     }
Uri baseUri = Uri.parse(item.url);

// Set default query parameters
Map<String, String> queryParams = {'language': selectedLanguage ?? ''};

// Add token/adtoken only for specific URLs
if ((item.url == '${ApiConstants.SITE_URL}/edpweb/eadadmin' ||
     item.url == '${ApiConstants.SITE_URL}/edpweb/map') &&
    userId != null) {
  queryParams.addAll({
    'token': token ??'',
    'adtoken': adToken ??'',
    'theme' : selectedtheme == true ? 'dark' : 'light',
  });
}

// Build the final URL safely
String appUrl = baseUri.replace(queryParameters: queryParams).toString();
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.black
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: _carouselItem(
                                  title: title,
                                  description: description,
                                  imageUrl: imageUrl,
                                  link: appUrl,
                                  //  imageonTap: () => launchUrl(Uri.parse(appUrl)),
                                  imageonTap: () { 
                                             Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => WebViewScreen(
                                          url:appUrl,
                                          text: isRTL ? item.themeNameAr : item.themeName,
                                          // text:  context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName,
                                        ) ) );
                                        print("Web View Open");
                                        },
                                  // nameonTap: () => launchUrl(Uri.parse(appUrl)),
                                  nameonTap:  () { 
                                             Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => WebViewScreen(
                                          url:appUrl,
                                          text: isRTL ? item.themeNameAr : item.themeName,
                                          // text:  context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName,
                                        ) ) );
                                        print("Web View Open");
                                        },
                                   explore:  InkWell(
                                    // onTap: () => launchUrl(Uri.parse(appUrl)),
                                   onTap: () { 
                                             Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => WebViewScreen(
                                          url:appUrl,
                                          text: isRTL ? item.themeNameAr : item.themeName,
                                          // text:  context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName,
                                        ) ) );
                                        print("Web View Open");
                                        },
                                    child: Column(
                                      children: [
                                        Row(
                                          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              AppLocalizations.of(context)!.explore,
                                              style: TextStyle(
                                                fontSize: size.width * 0.04,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0XFF1199A8),
                                                fontFamily: "Omnes",
                                              ),
                                            ),
                                            // SizedBox(width: 8,),
                                            Padding(
                                              padding: const EdgeInsets.only(top: 5,left: 5),
                                              child: Icon(Icons.arrow_forward, color: Color(0XFF1199A8), size: size.width * 0.04),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

            // Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                carouselItems.length,
                (index) => AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: currentIndex == index ? 20 : 8,
                  decoration: BoxDecoration(
                    color: currentIndex == index ? Colors.teal : Colors.grey,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            // Explore Button
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: CustomButton(
                  width: 330,
                  height: 50,
                  buttonName: AppLocalizations.of(context)!.exploreAll,
                  gradient: AppColors.buttonGradientColor,
                  onTap: () {
                    context
                                .read<HomeBloc>()
                                .add(ItemTappedEvent("aboutUs"));
                            context.read<HomeBloc>().highlightedItem == null
                                ? Navigator.push(context, MaterialPageRoute(builder: (context)=>ExploreCataloge(userId: widget.userId,token: widget.token)))
                                // Navigator.pushNamed(
                                //     context, ExploreCataloge.routeName)
                                : null;
                  //  Navigator.push(context, MaterialPageRoute(builder: (context)=>ExploreCataloge(userId: widget.userId,)));
                  },
                ),
              ),
            ),
            SizedBox(height:isPortrait ? size.width * 0.018 : size.width * 0.018,)
          ],
        ):Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Padding(
              padding: const EdgeInsets.only(left: 20, top: 20,right: 20,bottom: 10),
              child: Text(
                widget.title,
                style: TextStyle(
                  // fontSize: isPortrait ? size.width * 0.03 :size.width * 0.025,
                  fontSize:isPortrait ? 18 :18,
                  fontWeight: FontWeight.w700,
                  fontFamily: "Omnes",
                ),
              ),
            ),
            // Description
            Padding(
              padding: const EdgeInsets.only(left: 20,right: 20),
              child: Text(
                widget.description,
                style:TextStyle(
                  // fontSize:isPortrait ? size.width * 0.025 : size.width * 0.02,
                  fontSize:isPortrait ? 17 : 17,
                  color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withOpacity(0.7)
              : Colors.grey[700],
                fontFamily: "Omnes",),
              ),
            ),
            SizedBox(height:isPortrait ? size.height * 0.01 : size.height * 0.03),

            // Carousel
            // applicationProvider.isLoading
            //     ? Center(child: Loader()) // Loading indicator
            //     : carouselItems.isEmpty
            //         ? Center(child: Text('No items available')) // Empty state
                 isPortrait ? SizedBox(
                        height: size.width * 0.700, // Set height directly here
                        child: CarouselSlider(
                          options: CarouselOptions(
                            // height: 350.0,
                            initialPage: 1,
                            autoPlay: true,
                            enlargeCenterPage: true,
                            aspectRatio: 12 / 9,
                            autoPlayCurve: Curves.fastOutSlowIn,
                            enableInfiniteScroll: true,
                            autoPlayAnimationDuration: Duration(milliseconds: 600),
                            viewportFraction: 0.55,
                            onPageChanged: (index, reason) {
                              setState(() {
                                currentIndex = index;
                              });
                            },
                          ),
                          items: carouselItems.map((item) {
                            final title = context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName;
                            final description = context.read<HomeBloc>().textDirection == 'rtl' ? item.themeDescAr : item.themeDesc;
                            final imageUrl = '${ApiConstants.GETIMAGE}/${item.imageId}';
                            // String appUrl = item.url;
                          
                            //     if (item.url == '${ApiConstants.SITE_URL}/edpweb/eadadmin' ||
                            //         item.url == '${ApiConstants.SITE_URL}/edpweb/map') {
                            //       appUrl = '$appUrl?token=$token&adtoken=$adToken';
                            //   
                            Uri baseUri = Uri.parse(item.url);

// Set default query parameters
Map<String, String> queryParams = {'language': selectedLanguage ?? ''};

// Add token/adtoken only for specific URLs
if ((item.url == '${ApiConstants.SITE_URL}/edpweb/eadadmin' ||
     item.url == '${ApiConstants.SITE_URL}/edpweb/map') &&
    userId != null) {
  queryParams.addAll({
    'token': token ??'',
    'adtoken': adToken ??'',
    'theme' : selectedtheme == true ? 'dark' : 'light',
  });
}

// Build the final URL safely
String appUrl = baseUri.replace(queryParameters: queryParams).toString();
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.black
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: _carouselItem(
                                  title: title,
                                  description: description,
                                  imageUrl: imageUrl,
                                  link: appUrl,
                                  //  imageonTap: () => launchUrl(Uri.parse(appUrl)),
                                  imageonTap: () { 
                                             Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => WebViewScreen(
                                          url:appUrl,
                                          text: isRTL ? item.themeNameAr : item.themeName,
                                          // text:  context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName,
                                        ) ) );
                                        print("Web View Open");
                                        },
                                  // nameonTap: () => launchUrl(Uri.parse(appUrl)),
                                  nameonTap:  () { 
                                             Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => WebViewScreen(
                                          url:appUrl,
                                          text: isRTL ? item.themeNameAr : item.themeName,
                                          // text:  context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName,
                                        ) ) );
                                        print("Web View Open");
                                        },
                                   explore:  InkWell(
                                    // onTap: () => launchUrl(Uri.parse(appUrl)),
                                   onTap: () { 
                                             Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => WebViewScreen(
                                          url:appUrl,
                                          text: isRTL ? item.themeNameAr : item.themeName,
                                          // text:  context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName,
                                        ) ) );
                                        print("Web View Open");
                                        },
                                    child: Row(
                                      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          AppLocalizations.of(context)!.explore,
                                          style: TextStyle(
                                            // fontSize: size.width * 0.028,
                                            fontSize:isPortrait ? 18  : 18,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0XFF1199A8),
                                            fontFamily: "Omnes",
                                          ),
                                        ),
                                        // SizedBox(width: 8,),
                                        Padding(
                                          padding: const EdgeInsets.only(top: 5,left: 5),
                                          child: Icon(Icons.arrow_forward, color: Color(0XFF1199A8), size: size.width * 0.027),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ) :
                      Center(
                        child: SizedBox(
                          height: size.width * 0.4,
                             width: size.width * 1, 
                            child: 
                          //   CarouselSlider(
                          //     options: CarouselOptions(
                          //   initialPage: 0,
                          //   autoPlay: true,
                          //   enlargeCenterPage: true,
                          //   aspectRatio: 16 / 9,          // Wider and flatter
                          //   autoPlayCurve: Curves.fastOutSlowIn,
                          //   enableInfiniteScroll: true,
                          //   autoPlayAnimationDuration: Duration(milliseconds: 600),
                          //   viewportFraction: 0.33,       // Show ~3 cards (main + 2 peeking)
                          //   onPageChanged: (index, reason) {
                          //     setState(() {
                          //       currentIndex = index;
                          //     });
                          //   },
                          // ),
                           CarouselSlider(
  options: CarouselOptions(
    initialPage: 0,
    autoPlay: true,
    enlargeCenterPage: false, // ❌ disable this
    aspectRatio: isPortrait ? 16 / 9 : 20 / 9, // Optional tweak for height
    autoPlayCurve: Curves.fastOutSlowIn,
    enableInfiniteScroll: true,
    autoPlayAnimationDuration: Duration(milliseconds: 600),
    viewportFraction: isPortrait ? 0.33 : 0.3, // Show 3 in portrait, 4 in landscape
    onPageChanged: (index, reason) {
      setState(() {
        currentIndex = index;
      });
    },
  ),
                            items: carouselItems.map((item) {
                              final title = context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName;
                              final description = context.read<HomeBloc>().textDirection == 'rtl' ? item.themeDescAr : item.themeDesc;
                              final imageUrl = '${ApiConstants.GETIMAGE}/${item.imageId}';
                              // String appUrl = item.url;
                            
                              //     if (item.url == '${ApiConstants.SITE_URL}/edpweb/eadadmin' ||
                              //         item.url == '${ApiConstants.SITE_URL}/edpweb/map') {
                              //       appUrl = '$appUrl?token=$token&adtoken=$adToken/&language=$selectedLanguage",';
                              //                                     }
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
    // 'theme' : selectedtheme == true ? 'dark' : 'light',
  });
}

// Build the final URL safely
String appUrl = baseUri.replace(queryParameters: queryParams).toString();
                              return Padding(
                                // padding: const EdgeInsets.only(bottom: 20),
                                 padding: const EdgeInsets.only(bottom: 20,left: 20),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).brightness == Brightness.dark
                                        ? Colors.black
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: _carouselItem(
                                    title: title,
                                    description: description,
                                    imageUrl: imageUrl,
                                    link: appUrl,
                                    
                                    //  imageonTap: () => launchUrl(Uri.parse(appUrl)),
                                    imageonTap: () { 
                                               Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => WebViewScreen(
                                            url:appUrl,
                                            text: isRTL ? item.themeNameAr : item.themeName,
                                            // text:  context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName,
                                          ) ) );
                                          print("Web View Open");
                                          },
                                    // nameonTap: () => launchUrl(Uri.parse(appUrl)),
                                    nameonTap:  () { 
                                               Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => WebViewScreen(
                                            url:appUrl,
                                            text: isRTL ? item.themeNameAr : item.themeName,
                                            // text:  context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName,
                                          ) ) );
                                          print("Web View Open");
                                          },
                                     explore:  InkWell(
                                      // onTap: () => launchUrl(Uri.parse(appUrl)),
                                     onTap: () { 
                                               Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => WebViewScreen(
                                            url:appUrl,
                                            text: isRTL ? item.themeNameAr : item.themeName,
                                            // text:  context.read<HomeBloc>().textDirection == 'rtl' ? item.themeNameAr : item.themeName,
                                          ) ) );
                                          print("Web View Open");
                                          },
                                      child: Row(
                                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            AppLocalizations.of(context)!.explore,
                                            style: TextStyle(
                                              // fontSize: isPortrait ? size.width * 0.034  : size.width * 0.017,
                                              fontSize:isPortrait ? 18  : 18,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0XFF1199A8),
                                              fontFamily: "Omnes",
                                            ),
                                          ),
                                          // SizedBox(width: 8,),
                                          Padding(
                                            padding: const EdgeInsets.only(top: 5,left: 5),
                                            child: Icon(Icons.arrow_forward, color: Color(0XFF1199A8), size:isPortrait ? size.width * 0.04 : size.width * 0.02),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
SizedBox(height:isPortrait ? 0 : 20,),
            // Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                carouselItems.length,
                (index) => AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: currentIndex == index ? 20 : 8,
                  decoration: BoxDecoration(
                    color: currentIndex == index ? Colors.teal : Colors.grey,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            // Explore Button
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: CustomButton(
                   width: isPortrait ? 400 : 500,
                 height:isPortrait ? size.width * 0.08 : size.width * 0.06 ,
                  buttonName: AppLocalizations.of(context)!.exploreAll,
                  textSize: size.width * 0.02,
                  gradient: AppColors.buttonGradientColor,
                  onTap: () {
                    context
                                .read<HomeBloc>()
                                .add(ItemTappedEvent("aboutUs"));
                            context.read<HomeBloc>().highlightedItem == null
                                ? Navigator.push(context, MaterialPageRoute(builder: (context)=>ExploreCataloge(userId: widget.userId, token: widget.token,)))
                                // Navigator.pushNamed(
                                //     context, ExploreCataloge.routeName)
                                : null;
                  //  Navigator.push(context, MaterialPageRoute(builder: (context)=>ExploreCataloge(userId: widget.userId,)));
                  },
                ),
              ),
            ),
            SizedBox(height:isPortrait ? size.width * 0.018 : size.width * 0.018,)
          ],
        ),
      ),
    );
  }
Widget _carouselItem({
    required String title,
    required String description,
    required String imageUrl,
    String? link,
    // required String appUrl,
      required VoidCallback imageonTap,
      required VoidCallback nameonTap,
    required Widget explore,
  }) {
    final size = MediaQuery.of(context).size;
        bool isTablet = size.width >= 768; 
final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    return SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: GestureDetector(
              onTap: imageonTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Image.network(
                  imageUrl,
                  height:isPortrait ? size.width * 0.40 : size.width * 0.2,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: nameonTap,
                  child: Text(
                    title,
                    style: TextStyle(
                      // fontSize: isTablet ? isPortrait ? size.width * 0.03 : size.width * 0.02 : size.width * 0.04,
                      fontSize: isTablet ? isPortrait ? 18 : 18 : size.width * 0.04,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Omnes",
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  description,
                  style: TextStyle(
                    // fontSize: isTablet ?isPortrait ? size.width * 0.025 : size.width * 0.015 : size.width * 0.03,
                    fontSize: isTablet ?isPortrait ? 17 : 17 : size.width * 0.03,
                    color: Color(0XFF7C7C7C),
                    fontFamily: "Omnes",
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: size.height * 0.024),
                if(ApiConstants.showText == true )
                 SelectableText(
  link ??'',
  style: TextStyle(
    fontSize: isTablet ? 16 : 5,
    fontFamily: "Omnes",
    color: Color(0xFF1199A8),
    fontWeight: FontWeight.bold,
  ),
),
                explore,
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     Text(
                //       'Explore',
                //       style: TextStyle(
                //         fontSize: size.width * 0.04,
                //         // isActive ? 13 : 7,
                //         color: Colors.teal,
                //       ),
                //     ),
                //     Icon(Icons.arrow_forward, color: Colors.teal,size: size.width * 0.04,),
                //   ],
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


//  Widget _carouselItem({
//     required String title,
//     required String description,
//     required String imageUrl,
//      String? link,
//       required VoidCallback imageonTap,
//       required VoidCallback nameonTap,
//     required Widget explore,
//   }) {
//     final size = MediaQuery.of(context).size;
//         bool isTablet = size.width >= 768; 
// final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
//     return SingleChildScrollView(
//       physics: NeverScrollableScrollPhysics(),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(14.0),
//             child: GestureDetector(
//               onTap: imageonTap,
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(25),
//                 child: Image.network(
//                   imageUrl,
//                   height:isPortrait ? size.width * 0.40 : size.width * 0.2,
//                   width: double.infinity,
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 GestureDetector(
//                   onTap: nameonTap,
//                   child: Text(
//                     title,
//                     style: TextStyle(
//                       fontSize: isTablet ? isPortrait ? size.width * 0.034 : size.width * 0.025  : size.width * 0.04,
//                       fontWeight: FontWeight.bold,
//                       fontFamily: "Omnes",
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 10),
//                 Text(
//                   description,
//                   style: TextStyle(
//                     fontSize: isTablet ?isPortrait ? size.width * 0.03 : size.width * 0.02 : size.width * 0.03,color: Color(0XFF7C7C7C),
//                     fontFamily: "Omnes",
//                   ),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 SizedBox(height: size.height * 0.024),
//                 if(ApiConstants.showText == true )
//                  SelectableText(
//   link ??'',
//   style: TextStyle(
//     fontSize: isTablet ? 16 : 5,
//     fontFamily: "Omnes",
//     color: Color(0xFF1199A8),
//     fontWeight: FontWeight.bold,
//   ),
// ),
//                 explore,
//                 // Row(
//                 //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 //   children: [
//                 //     Text(
//                 //       'Explore',
//                 //       style: TextStyle(
//                 //         fontSize: size.width * 0.04,
//                 //         // isActive ? 13 : 7,
//                 //         color: Colors.teal,
//                 //       ),
//                 //     ),
//                 //     Icon(Icons.arrow_forward, color: Colors.teal,size: size.width * 0.04,),
//                 //   ],
//                 // ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
