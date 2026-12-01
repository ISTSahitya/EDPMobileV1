import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/features/home/presentation/pages/home_page.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:edpapp/signIn/view/signIn_screen.dart';
import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  static const String routeName = '/Onboarding';
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  List<Map<String, String>> getOnboardingData(BuildContext context) {
    return [
      {
        "title": AppLocalizations.of(context)!.land1,
        "description": AppLocalizations.of(context)!.land1Desc,
        "imageUrl": "assets/images/no1.png",
      },
      {
        "title": AppLocalizations.of(context)!.land2,
        "description": AppLocalizations.of(context)!.land2Desc,
        "imageUrl": "assets/images/no2.png",
      },
      {
        "title": AppLocalizations.of(context)!.land3,
        "description": AppLocalizations.of(context)!.land3Desc,
        "imageUrl": "assets/images/no3.png",
      },
    ];
  }

  void _onNextPressed(BuildContext context) {
    final onboardingData = getOnboardingData(context);
    if (_currentPage < onboardingData.length - 1) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToHome();
    }
  }

  void _onSkipPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HomePage()),
    );
  }

  void _navigateToHome() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final onboardingData = getOnboardingData(context);
    bool isTablet = size.width > 600; // Check if it's a tablet
 final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    return Scaffold(
      appBar:isTablet ?AppBar(
        automaticallyImplyLeading: false,
      ) : isPortrait ? AppBar(
        automaticallyImplyLeading: false,
      ) : null ,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.black
          : AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: onboardingData.length,
                    itemBuilder: (context, index) {
                      final data = onboardingData[index];
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isPortrait ? isTablet ? 40.0 : 16.0 : isTablet ? 20.0 : 16.0, // Adjust padding
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(height: size.height * 0.01),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: isTablet ? 40 : 20),
                              child: Text(
                                data["title"]!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isPortrait ? isTablet
                                      ? size.width * 0.04
                                      : size.width * 0.052 : isTablet
                                      ? size.width * 0.02
                                      : size.width * 0.052,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(height:isPortrait ? size.height * 0.03 : size.height * 0.01),
                            ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.black.withOpacity(0.98)
                                    : Colors.white.withOpacity(0.98),
                                BlendMode.dstATop,
                              ),
                              child: Image.asset(
                                data["imageUrl"]!,
                                height:isPortrait ? isTablet
                                    ? size.height * 0.5
                                    : size.height * 0.4 : isTablet
                                    ? size.height * 0.3
                                    : size.height * 0.4, // Adjust image size
                                fit: BoxFit.contain,
                              ),
                            ),
                            // SizedBox(height: size.height * 0.02),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal:isPortrait ? isTablet ? 50 : 30 : isTablet ? 20 : 30),
                              child: Text(
                                data["description"]!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize:isPortrait ? isTablet
                                      ? size.width * 0.03
                                      : size.width * 0.042 : isTablet
                                      ? size.width * 0.02
                                      : size.width * 0.042,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Color(0XFFE8EBED)
                                      : Colors.grey[700],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  Positioned(
                    bottom: size.height * 0,
                    // top: ,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            onboardingData.length,
                            (index) => AnimatedContainer(
                              duration: Duration(milliseconds: 300),
                              margin: EdgeInsets.symmetric(horizontal: 3),
                              height: isTablet ? 10 : 8,
                              width: _currentPage == index
                                  ? (isTablet ? 30 : 24)
                                  : (isTablet ? 10 : 8),
                              decoration: BoxDecoration(
                                color: _currentPage == index
                                    ? Color(0XFF196162)
                                    : Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.white
                                        : Color(0XFFAAB9C5),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: size.height * 0.03),
                        Column(
                          children: [
                            CustomButton(
                              width: isPortrait ? isTablet
                                  ? size.width * 0.6
                                  : size.width * 0.9 : isTablet
                                  ? size.width * 0.5
                                  : size.width * 0.9, // Adjust button width
                              height: isPortrait ? isTablet
                                  ? size.height * 0.07
                                  : size.height * 0.06 : isTablet
                                  ? size.height * 0.08
                                  : size.height * 0.06,
                              buttonName:
                                  _currentPage == onboardingData.length - 1
                                      ? AppLocalizations.of(context)!.getStart
                                      : AppLocalizations.of(context)!.next,
                              textSize:isPortrait ? isTablet
                                  ? size.height * 0.02
                                  : size.height * 0.017 :
                                   isTablet
                                  ? size.height * 0.03
                                  : size.height * 0.017,
                              gradient: AppColors.buttonGradientColor,
                              onTap: () {
                                _onNextPressed(context);
                              },
                            ),
                            SizedBox(height: size.height * 0.03),
                            _currentPage == onboardingData.length - 1
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "${AppLocalizations.of(context)!.alreadyHaveAccount} ",
                                        style: TextStyle(
                                          fontSize:isPortrait ?  isTablet
                                              ? size.height * 0.018
                                              : size.height * 0.017 :
                                               isTablet
                                              ? size.height * 0.025
                                              : size.height * 0.017,
                                          color: Colors.grey[700],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      LoginScreen()));
                                        },
                                        child: Text(
                                          AppLocalizations.of(context)!.signIn,
                                          style: TextStyle(
                                              fontSize:isPortrait ? size.height * 0.016 :  size.height * 0.025,
                                              color: Color(0xff196162),
                                              fontWeight: FontWeight.bold),
                                        ),
                                      )
                                    ],
                                  )
                                : InkWell(
                                    onTap: _onSkipPressed,
                                    child: Text(
                                      AppLocalizations.of(context)!.skip,
                                      style: TextStyle(
                                        fontSize:isPortrait ? size.height * 0.017 : size.height * 0.025 ,
                                        color: Color(0XFF196162),
                                      ),
                                    ),
                                  ),
                            SizedBox(
                              height: 20,
                            )
                          ],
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
    );
  }
}
