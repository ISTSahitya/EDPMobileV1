import 'package:edpapp/app/app.dart';
import 'package:edpapp/features/enviroportal/presentation/pages/enviroportal_map_screen.dart';
import 'package:edpapp/features/home/presentation/pages/my_info_page.dart';
import 'package:flutter/material.dart';
import '../features/home/presentation/pages/support_page.dart';
import '../features/home/presentation/pages/privacy_policy.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/home/presentation/pages/choose_language_page.dart';
import '../features/home/presentation/pages/print_page.dart';

class AppRoutes {
  static Route<dynamic> onGenerateRoutes(RouteSettings routeSettings) {
    late Route<dynamic> pageRoute;
    Object? arg = routeSettings.arguments;

    switch (routeSettings.name) {
      case SplashScreen.routeName:
        pageRoute = MaterialPageRoute(
          builder: (context) =>  SplashScreen(),
        );
        break;
      case ChooseLanguagePage.routeName:
        pageRoute = MaterialPageRoute(
          builder: (context) => const ChooseLanguagePage(),
        );
        break;
      case HomePage.routeName:
        pageRoute = MaterialPageRoute(
          builder: (context) =>  SplashScreen(),
        );
        break;
      case ContactUsPage.routeName:
        pageRoute = MaterialPageRoute(
          builder: (context) => const ContactUsPage(),
        );
      //   break;
      // case ExploreCataloge.routeName:
      //   pageRoute = MaterialPageRoute(
      //     builder: (context) => const ExploreCataloge(),
      //   );
      //   break;
      // case ExploreApplication.routeName:
      //   pageRoute = MaterialPageRoute(
      //     builder: (context) => const ExploreApplication(),
      //   );
        break;
      case TermsConditions.routeName:
        pageRoute = MaterialPageRoute(
          builder: (context) => TermsConditions(),
        );
        break;
      // case GeneralInformationPage.routeName:
      //   pageRoute = MaterialPageRoute(
      //     builder: (context) => const GeneralInformationPage(),
      //   );
      //   break;
      case PrivacyPolicy.routeName:
        pageRoute = MaterialPageRoute(
          builder: (context) => const PrivacyPolicy(),
        );
        break;
      // case LeaderBoardPage.routeName:
      //   pageRoute = MaterialPageRoute(
      //     builder: (context) => const LeaderBoardPage(),
      //   );
      //   break;
      case CopyRightsPage.routeName:
        pageRoute = MaterialPageRoute(
          builder: (context) => const CopyRightsPage(),
        );
        break;
      case EnviroportalMapScreen.routeName:
        pageRoute = MaterialPageRoute(
          fullscreenDialog: true,
          builder: (context) => const EnviroportalMapScreen(
            title: 'Enviroportal Map',
          ),
        );
        break;
      default:
        pageRoute = MaterialPageRoute(
          builder: (context) => const HomePage(),
        );
    }
    return pageRoute;
  }

  // static Route<dynamic> onUnknownRoute(RouteSettings routeSettings) {
  //   return MaterialPageRoute(builder: (context) => const ErrorPage());
  // }
}
