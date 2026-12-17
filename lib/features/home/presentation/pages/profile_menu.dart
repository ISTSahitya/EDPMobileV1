import 'package:edpapp/common/api_constants.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_loader.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:edpapp/features/home/presentation/widgets/change_password.dart';
import 'package:edpapp/features/home/presentation/widgets/logout_button.dart';
import 'package:edpapp/signIn/view/signIn_screen.dart';
import 'package:edpapp/user_profile/user_provider/user_provider.dart';
import 'package:edpapp/user_profile/view/user_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../app/localization.dart';
import '../../../../common/common.dart';
import '../../../../l10n/app_localizations.dart';
import '../pages/choose_language_page.dart';
import 'support_page.dart';

class ProfileMenu extends StatefulWidget {
  static const String routeName = '/homePage';

  const ProfileMenu({super.key});

  @override
  State<ProfileMenu> createState() => _ProfileMenuState();
}

class _ProfileMenuState extends State<ProfileMenu> {
  @override
  Future<void> _openGmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path:
          'customerhappiness@ead.gov.ae', // Replace with the recipient's email
      query: Uri.encodeQueryComponent('subject=Hello&body=How are you?'),
    );

    try {
      // Use `launchUrl` with a custom configuration
      if (await launchUrl(emailUri, mode: LaunchMode.externalApplication)) {
        print('Launched email app.');
      } else {
        throw 'Could not launch email app';
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> _rateUsOnPlayStore() async {
    final Uri playStoreUri =
        Uri.parse('https://play.google.com/store/apps?hl=en_IN');

    try {
      if (await launchUrl(playStoreUri, mode: LaunchMode.externalApplication)) {
        print('Redirected to Play Store.');
      } else {
        throw 'Could not open Play Store link';
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    loadPreferences();
    setState(() {
      _loadSavedValues();
      Future.delayed(Duration.zero, () {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        userProvider.fetchUserProfile(userId!);
      });
    });
  }

  int? userId;
  String? userEmail;
  String? firstName;
  String? lastName;
  String? phone;


// String? _selectedLanguage;
//   bool? _isDarkTheme;

//   Future<void> loadPreferencess() async {
//     String language = await AppSharedPreference.getSelectedLanguageCode();
//     bool theme = await AppSharedPreference.getDarkThemeStatus();

//     setState(() {
//       _selectedLanguage = language;
//       _isDarkTheme = theme;
//     });
//   }

  Future<String> generatePrivacyPolicyUrl() async {
  String lang = await AppSharedPreference.getSelectedLanguageCode();
  bool isDark = await AppSharedPreference.getDarkThemeStatus();
  return '${ApiConstants.PRIVACY_POLICY}/?language=$lang&lang=$lang&theme=${isDark ? 'dark' : 'light'}';
}

ValueNotifier<String?> selectedLanguageNotifier = ValueNotifier<String?>(null);
ValueNotifier<bool?> isDarkThemeNotifier = ValueNotifier<bool?>(null);

Future<void> loadPreferences() async {
  String language = await AppSharedPreference.getSelectedLanguageCode();
  bool theme = await AppSharedPreference.getDarkThemeStatus();

  selectedLanguageNotifier.value = language;
  isDarkThemeNotifier.value = theme;
}

// Call this function when you change preferences
Future<void> updateLanguageAndTheme(String newLang, bool isDark) async {
  await AppSharedPreference.setSelectedLanguageCode(newLang);
  await AppSharedPreference.setDarkThemeStatus(isDark);

  // Immediately update notifiers
  selectedLanguageNotifier.value = newLang;
  isDarkThemeNotifier.value = isDark;
}
Future<String> generateDynamicUrl(String baseUrl) async {
  String lang = await AppSharedPreference.getSelectedLanguageCode();
  bool isDark = await AppSharedPreference.getDarkThemeStatus();
  String theme = isDark ? 'dark' : 'light';
  return '$baseUrl/?language=$lang&lang=$lang&theme=$theme';
}

  Future<void> _loadSavedValues() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getInt('userId');
      firstName = prefs.getString('user_first_name');
      lastName = prefs.getString('user_last_name');
      userEmail = prefs.getString('user_email');
      phone = prefs.getString('user_phone_number');
    });
  }

  void _showShareSheet(BuildContext context) {
    const String appLink = "https://play.google.com/store/apps?hl=en_IN";
    final size = MediaQuery.sizeOf(context);
    bool isTablet = size.width >= 768;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.share,
                  size: isTablet ? 32 : 16,
                ),
                title: Text(AppLocalizations.of(context)!.share,
                    style: TextStyle(
                      fontSize: isTablet ? 22 : 16,
                    )),
                onTap: () {
                  Navigator.pop(context);
                  Share.share("Check out this app: $appLink");
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.copy,
                  size: isTablet ? 32 : 16,
                ),
                title: Text(
                  AppLocalizations.of(context)!.copyLink,
                  style: TextStyle(
                    fontSize: isTablet ? 22 : 16,
                  ),
                ),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: appLink));
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text(AppLocalizations.of(context)!.copyLinkCopied),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<UserProvider>(context);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final size = MediaQuery.sizeOf(context);
    bool isTablet = size.width >= 768;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    String getFormattedName(String textDirection, String name) {
      if (textDirection == 'rtl') {
        return name.split('').reversed.join(); // Reverse the name
      }
      return name;
    }


    return BlocBuilder<HomeBloc, HomeState>(
      builder: (_, state) {
        return Directionality(
          textDirection: context.read<HomeBloc>().textDirection == 'rtl'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Container(
            // padding: EdgeInsets.all(size.width * 0.04),
            height: size.height,
            width: size.width,
            // color: Colors.white,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.black
                  : AppColors.white,
            ),
            child: Scaffold(
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.black
                  : AppColors.white,
              appBar: userId == null
                  ? AppBar(
                      automaticallyImplyLeading: false,
                      centerTitle: true,
                      backgroundColor:
                          Theme.of(context).brightness == Brightness.dark
                              ? Colors.black
                              : AppColors.white,
                      title: Text(
                        AppLocalizations.of(context)!.profile,
                        style: TextStyle(
                            fontSize: isTablet ? 24 : 18,
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : AppColors.black,
                            fontWeight: FontWeight.bold),
                      ),
                    )
                  : null,
              body: SafeArea(
                child: authProvider.isLoading
                    ? Center(
                        child: Loader(),
                      )
                    : Column(
                        children: [
                          if (userId != null)
                            SizedBox(
                              height: 50,
                            ),
                          if (userId != null)
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                if (userId != null)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    child: Container(
                                      width: isTablet ? 600 : 350,
                                      height: isTablet ? 250 : 150,
                                      margin: EdgeInsets.only(
                                          top: isTablet ? 65 : 40),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.centerRight,
                                          end: Alignment.centerLeft,
                                          colors: [
                                            Color(0XFF036068),
                                            Color(0XFF596451),
                                            Color(0XFF1199A8),
                                            Color(0XFF74C27C),
                                            Color(0XFF1199A8),
                                          ],
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(26.0),
                                      ),
                                    ),
                                  ),

                                // Correctly Centered CircleAvatar
                                isTablet
                                    ? isPortrait ? Positioned(
                                        top: 20, // Adjust position dynamically
                                        child: CircleAvatar(
                                          radius: size.aspectRatio * 100,
                                          backgroundColor:
                                              Theme.of(context).brightness ==
                                                      Brightness.dark
                                                  ? Color(0xff303031)
                                                  : Theme.of(context)
                                                      .scaffoldBackgroundColor,
                                          child: Image.asset(
                                            "assets/images/user.png",
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.dark
                                                    ? Colors.white
                                                    : Colors.grey[700],
                                            height:
                                                60, // Adjust size dynamically
                                          ),
                                        ),
                                      ) :
                                      Positioned(
                                        top: 5, // Adjust position dynamically
                                        child: CircleAvatar(
                                          radius: size.aspectRatio * 45,
                                          backgroundColor:
                                              Theme.of(context).brightness ==
                                                      Brightness.dark
                                                  ? Color(0xff303031)
                                                  : Theme.of(context)
                                                      .scaffoldBackgroundColor,
                                          child: Image.asset(
                                            "assets/images/user.png",
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.dark
                                                    ? Colors.white
                                                    : Colors.grey[700],
                                            height:
                                                60, // Adjust size dynamically
                                          ),
                                        ),
                                      )
                                    : Positioned(
                                        bottom: size.height *
                                            0.12, // Adjust position dynamically
                                        child: CircleAvatar(
                                          radius: size.aspectRatio * 90,
                                          backgroundColor:
                                              Theme.of(context).brightness ==
                                                      Brightness.dark
                                                  ? Color(0xff303031)
                                                  : Theme.of(context)
                                                      .scaffoldBackgroundColor,
                                          child: Image.asset(
                                            "assets/images/user.png",
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.dark
                                                    ? Colors.white
                                                    : Colors.grey[700],
                                            height: size.aspectRatio *
                                                80, // Adjust size dynamically
                                          ),
                                        ),
                                      ),

                                // Name, Phone, and Email Section
                                Positioned(
                                  bottom: isTablet ? 40 : size.height * 0.02,
                                  left: size.width * 0.1,
                                  right: size.width * 0.1,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      // Name Row
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                // _getFormattedName(
                                                //     context.read<HomeBloc>().textDirection,
                                                userProvider
                                                    .firstNameController.text,
                                                // ),
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontFamily: "Omnes",
                                                  fontSize: isTablet
                                                      ? 25
                                                      : size.width * 0.045,
                                                ),
                                              ),
                                              SizedBox(
                                                  width: size.width * 0.01),
                                              Text(
                                                // _getFormattedName(
                                                //     context.read<HomeBloc>().textDirection,
                                                userProvider
                                                    .lastNameController.text,
                                                // ),
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontFamily: "Omnes",
                                                  fontSize: isTablet
                                                      ? 25
                                                      : size.width * 0.045,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // Phone Number Row
                                      if (userProvider
                                          .phoneController.text.isNotEmpty) ...[
                                        SizedBox(height: 8.0),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Image.asset(
                                                "assets/images/phone.png",
                                                color: Colors.white,
                                                height: isTablet ? 25 : 15,
                                              ),
                                              SizedBox(
                                                  width: isTablet ? 10 : 5),
                                              Text(
                                                userProvider
                                                    .phoneController.text,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontFamily: "Omnes",
                                                  fontSize: isTablet
                                                      ? 22
                                                      : size.width * 0.04,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],

                                      // Email Row
                                      SizedBox(height: isTablet ? 8 : 4.0),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Image.asset(
                                              "assets/images/mail.png",
                                              color: Colors.white,
                                              height: isTablet ? 25 : 15,
                                            ),
                                            SizedBox(width: isTablet ? 10 : 5),
                                            Text(
                                              userProvider.emailController.text,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontFamily: "Omnes",
                                                fontSize: isTablet
                                                    ? 22
                                                    : size.width * 0.04,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          SizedBox(
                            height: 20,
                          ),
                          // List of profile options
                          Expanded(
                            child: ListView(
                              children: [
                                if (userId != null)
                                  _buildProfileOption(
                                    context: context,
                                    icon: Icons.person,
                                    title:
                                        AppLocalizations.of(context)!.profile,
                                    onTap: () {
                                      if (userId != null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                UserProfileScreen(
                                                    userId: userId!),
                                          ),
                                        );
                                      } else {
                                        // Handle the case where userId is null (e.g., show a message or redirect)
                                        print(
                                            'User ID not found in SharedPreferences.');
                                      }
                                      // Navigator.push(context, MaterialPageRoute(builder: (context)=>UserProfileScreen(userId: userId!,)));
                                    },
                                    image: Image.asset(
                                      "assets/images/profileE.png",
                                      height: 20,
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.white
                                          : AppColors.black,
                                    ),
                                  ),
                                if (userId != null)
                                  _buildProfileOption(
                                    context: context,
                                    icon: Icons.lock,
                                    image: Image.asset(
                                      "assets/images/password.png",
                                      height: 20,
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.white
                                          : AppColors.black,
                                    ),
                                    title:
                                        AppLocalizations.of(context)!.changePassword,
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  ChangePasswordWidget(
                                                    size: size,
                                                    currentContext: context,
                                                    userEmail: userProvider
                                                        .emailController.text,
                                                  )));
                                    },
                                  ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.black
                                        : AppColors.white,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(isTablet ? 8.0 : 0),
                                    child: ListTile(
                                      leading: Image.asset(
                                        AppImages.bright,
                                        height: isTablet ? 22 : 20,
                                        color: Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? AppColors.white
                                            : AppColors.black,
                                      ),
                                      title: Text(
                                        // context.read<HomeBloc>().isDarkTheme
                                        //     ? 
                                            AppLocalizations.of(context)!
                                                .darkMode,
                                            // : AppLocalizations.of(context)!
                                            //     .lightmode,
                                        style: TextStyle(
                                            fontSize: isTablet ? 22 : 15,
                                            fontWeight: FontWeight.w400,
                                            fontFamily:
                                                "Omnes" // Apply fontSize dynamically
                                            ),
                                      ),
                                      trailing: SizedBox(
                                        width: isTablet
                                            ? size.width * 0.045
                                            : size.width * 0.06,
                                        // width: isTablet ? 50 : 20,
                                        child: Transform.scale(
                                          scale: isTablet
                                              ? size.width * 0.0013
                                              : size.width * 0.0023,
                                          // scaleY: size.width * 0.0024,
                                          child: Switch(
                                            value: context
                                                .read<HomeBloc>()
                                                .isDarkTheme,
                                            activeColor: Theme.of(context)
                                                .primaryColorDark,
                                            activeTrackColor: Color(0XFF00754A),
                                            inactiveTrackColor: Colors.grey,
                                            inactiveThumbColor: Colors.white,
                                            trackOutlineColor:
                                                WidgetStateProperty.all(
                                              Theme.of(context).brightness ==
                                                      Brightness.dark
                                                  ? AppColors.black
                                                  : AppColors.white,
                                            ),
                                            // inactiveThumbImage: AssetImage(AppImages.sun1),
                                            // activeThumbImage: AssetImage(AppImages.dark),
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                            onChanged: (value) async {
                                              context
                                                  .read<HomeBloc>()
                                                  .isDarkTheme = value;
                                              final locale =
                                                  await AppSharedPreference
                                                      .getSelectedLanguageCode();
                                              if (!context.mounted) return;
                                              context
                                                  .read<LocalizationBloc>()
                                                  .add(LocalizationInitialEvent(
                                                      isDark: value,
                                                      locale: Locale(locale)));
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                _buildProfileOption(
                                  context: context,
                                  icon: Icons.language,
                                  image: Image.asset(
                                    "assets/images/language.png",
                                    height: 20,
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? AppColors.white
                                        : AppColors.black,
                                  ),
                                  title: AppLocalizations.of(context)!.language,
                                  trailingText: AppLocalizations.of(context)!
                                      .languageName,
                                  onTap: () {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled:
                                          true, // Allows for a full-screen bottom sheet if needed
                                      builder: (BuildContext context) {
                                        return Container(
                                            height: 300,
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(20)),
                                            child: ChooseLanguagePage());
                                      },
                                    ).then((value) {
                                      if (value != null) {
                                        if (!context.mounted) return;
                                        context.read<HomeBloc>().textDirection =
                                            value.toString();
                                        context
                                            .read<HomeBloc>()
                                            .add(UpdateEvent());
                                      }
                                    });
                                  },
                                ),
                                _buildProfileOption(
                                  context: context,
                                  icon: Icons.feedback,
                                  image: Image.asset(
                                    "assets/images/feedback.png",
                                    height: 20,
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? AppColors.white
                                        : AppColors.black,
                                  ),
                                  title: AppLocalizations.of(context)!
                                      .sendFeedback,
                                  onTap: _openGmail,
                                ),
                                _buildProfileOption(
                                  context: context,
                                  icon: Icons.star_rate,
                                  image: Image.asset(
                                    "assets/images/star.png",
                                    height: 20,
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? AppColors.white
                                        : AppColors.black,
                                  ),
                                  title: AppLocalizations.of(context)!.rateUs,
                                  onTap: _rateUsOnPlayStore,
                                ),
                                _buildProfileOption(
                                    context: context,
                                    icon: Icons.article,
                                    image: Image.asset(
                                      AppImages.shareMenu,
                                      height: 20,
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.white
                                          : AppColors.black,
                                    ),
                                    title: AppLocalizations.of(context)!.share,
                                    // onTap: () => _showShareSheet(context),
                                    onTap: () {
                                      //  final box = Rect.fromLTWH(0, 0, 100, 100);
                                      final RenderBox? box = context
                                          .findRenderObject() as RenderBox?;
                                      final Size screenSize =
                                          MediaQuery.of(context).size;

                                      final Rect centerRect = Rect.fromCenter(
                                        center: Offset(screenSize.width / 2,
                                            screenSize.height / 2),
                                        width: 100,
                                        height: 100,
                                      );
                                      Share.share(
                                        "Check out this app: https://play.google.com/store/apps?hl=en_IN",
                                        sharePositionOrigin: centerRect,
                                      );
                                    }
                                    //     onTap: () {
                                    //       context
                                    //     .read<HomeBloc>()
                                    //     .add(ItemTappedEvent("aboutUs"));
                                    // context.read<HomeBloc>().highlightedItem == null
                                    //     ? Navigator.pushNamed(
                                    //         context, AboutUsPage.routeName)
                                    //     : null;
                                    //     },
                                    ),
                                _buildProfileOption(
                                  context: context,
                                  icon: Icons.support_agent,
                                  image: Image.asset(
                                    "assets/images/support.png",
                                    height: 20,
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? AppColors.white
                                        : AppColors.black,
                                  ),
                                  title: AppLocalizations.of(context)!.support,
                                  onTap: () {
                                    context
                                        .read<HomeBloc>()
                                        .add(ItemTappedEvent("contactUs"));
                                    context.read<HomeBloc>().highlightedItem ==
                                            null
                                        ? Navigator.pushNamed(
                                            context, ContactUsPage.routeName)
                                        : null;
                                    // Navigator.push(context, MaterialPageRoute(builder: (context)=>SupportScreen()));
                                  },
                                ),
                                // _buildProfileOption(
                                //   context: context,
                                //   icon: Icons.privacy_tip,
                                //   link: '${ApiConstants.PRIVACY_POLICY}/?language=$_selectedLanguage&lang=$_selectedLanguage&theme=${_isDarkTheme == true ? 'dark' : 'light'}',
                                //   image: Image.asset(
                                //     "assets/images/privacy.png",
                                //     height: 20,
                                //     color: Theme.of(context).brightness ==
                                //             Brightness.dark
                                //         ? AppColors.white
                                //         : AppColors.black,
                                //   ),
                                //   title: AppLocalizations.of(context)!
                                //       .privacyPolicy,
                                //   onTap: () async {
                                //     String selectedLanguage =
                                //         await AppSharedPreference
                                //             .getSelectedLanguageCode();
                                //              bool theme = await AppSharedPreference.getDarkThemeStatus();
                                //     Navigator.push(
                                //       context,
                                //       MaterialPageRoute(
                                //         builder: (context) => WebViewScreen(
                                //           url:
                                //               '${ApiConstants.PRIVACY_POLICY}/?language=$_selectedLanguage&lang=$_selectedLanguage&theme=${_isDarkTheme == true ? 'dark' : 'light'}',
                                //           text: AppLocalizations.of(context)!
                                //               .privacyPolicy,
                                //         ),
                                //       ),
                                //     );
                                //     },
                                // ),
                                FutureBuilder<String>(
  future: generatePrivacyPolicyUrl(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return SizedBox(); // or a loading indicator
    }

    return _buildProfileOption(
      context: context,
      icon: Icons.privacy_tip,
      link: snapshot.data!, // ✅ dynamic link from SharedPreferences
      image: Image.asset(
        "assets/images/privacy.png",
        height: 20,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.white
            : AppColors.black,
      ),
      title: AppLocalizations.of(context)!.privacyPolicy,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewScreen(
              url: snapshot.data!, // ✅ use the same dynamic link
              text: AppLocalizations.of(context)!.privacyPolicy,
            ),
          ),
        );
      },
    );
  },
),
// TERMS
FutureBuilder<String>(
  future: generateDynamicUrl(ApiConstants.TERMS),
  builder: (context, snapshot) {
    if (!snapshot.hasData) return SizedBox(); // or loader

    return _buildProfileOption(
      context: context,
      icon: Icons.rule,
      link: snapshot.data!, // ✅ dynamic link
      image: Image.asset(
        "assets/images/terms.png",
        height: 20,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.white
            : AppColors.black,
      ),
      title: AppLocalizations.of(context)!.terms,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewScreen(
              url: snapshot.data!, // ✅ latest URL
              text: AppLocalizations.of(context)!.terms,
            ),
          ),
        );
      },
    );
  },
),
// COPYRIGHTS
FutureBuilder<String>(
  future: generateDynamicUrl(ApiConstants.COPYRIGHTS),
  builder: (context, snapshot) {
    if (!snapshot.hasData) return SizedBox(); // or loader

    return _buildProfileOption(
      context: context,
      icon: Icons.copyright,
      link: snapshot.data!, // ✅ dynamic link
      image: Image.asset(
        "assets/images/terms.png",
        height: 20,
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.white
            : AppColors.black,
      ),
      title: AppLocalizations.of(context)!.copyrights,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewScreen(
              url: snapshot.data!,
              text: AppLocalizations.of(context)!.copyrights,
            ),
          ),
        );
        print("URL: ${snapshot.data!}");
      },
    );
  },
),

                                // _buildProfileOption(
                                //   context: context,
                                //   icon: Icons.rule,
                                //   link: '${ApiConstants.TERMS}/?language=$_selectedLanguage&lang=$_selectedLanguage&theme=${_isDarkTheme == true ? 'dark' : 'light'}',
                                //   image: Image.asset(
                                //     "assets/images/terms.png",
                                //     height: 20,
                                //     color: Theme.of(context).brightness ==
                                //             Brightness.dark
                                //         ? AppColors.white
                                //         : AppColors.black,
                                //   ),
                                //   title: AppLocalizations.of(context)!.terms,
                                //   onTap: () async {
                                //     String selectedLanguage =
                                //         await AppSharedPreference
                                //             .getSelectedLanguageCode();
                                //              bool theme = await AppSharedPreference.getDarkThemeStatus();
                                //     Navigator.push(
                                //       context,
                                //       MaterialPageRoute(
                                //         builder: (context) => WebViewScreen(
                                //           url:
                                //               '${ApiConstants.TERMS}/?language=$_selectedLanguage&lang=$_selectedLanguage&theme=${_isDarkTheme == true ? 'dark' : 'light'}',
                                //           text: AppLocalizations.of(context)!
                                //               .terms,
                                //         ),
                                //       ),
                                //     );},
                                // ),
                                // _buildProfileOption(
                                //   context: context,
                                //   icon: Icons.copyright,
                                //   link: '${ApiConstants.COPYRIGHTS}/?language=$_selectedLanguage&lang=$_selectedLanguage&theme=${_isDarkTheme == true ? 'dark' : 'light'}',
                                //   image: Image.asset(
                                //     "assets/images/terms.png",
                                //     height: 20,
                                //     color: Theme.of(context).brightness ==
                                //             Brightness.dark
                                //         ? AppColors.white
                                //         : AppColors.black,
                                //   ),
                                //   title:
                                //       AppLocalizations.of(context)!.copyrights,
                                //   onTap: () async {
                                //     //         context
                                //     //     .read<HomeBloc>()
                                //     //     .add(ItemTappedEvent("copyrights"));
                                //     // context.read<HomeBloc>().highlightedItem == null
                                //     //     ? Navigator.pushNamed(
                                //     //         context, CopyRightsPage.routeName)
                                //     //     : null;
                                //     String selectedLanguage =
                                //         await AppSharedPreference
                                //             .getSelectedLanguageCode();
                                //             bool theme = await AppSharedPreference.getDarkThemeStatus();
                                //     Navigator.push(
                                //       context,
                                //       MaterialPageRoute(
                                //         builder: (context) => WebViewScreen(
                                //           url:
                                //               '${ApiConstants.COPYRIGHTS}/?language=$_selectedLanguage&lang=$_selectedLanguage&theme=${_isDarkTheme == true ? 'dark' : 'light'}',
                                //           text: AppLocalizations.of(context)!
                                //               .copyrights,
                                //         ),
                                //       ),
                                //     );
                                //     print("URLLL : ${ApiConstants.COPYRIGHTS}/?language=$selectedLanguage&lang=$selectedLanguage&theme=${theme == true ? 'dark' : 'light'}");
                                //     },
                                // ),
                                userId != null
                                    ? LogOutButton()
                                    : Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 30, horizontal: 25),
                                        child: InkWell(
                                            onTap: () {
                                              //                             Navigator.push(
                                              //                   context,
                                              //                   MaterialPageRoute(
                                              // builder: (context) =>
                                              //     WebViewScreen(
                                              //      
                                              //       text: AppLocalizations.of(context)!.signIn,),
                                              //                   ),
                                              //                 );
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          LoginScreen()));
                                            },
                                            child: CustomButton(
                                              width: 200,
                                              height: isTablet ? 70 : 50,
                                              buttonName:
                                                  AppLocalizations.of(context)!
                                                      .login,
                                            )),
                                      ),
                                      SizedBox(
                                    height:isPortrait ? 0 : 90,
                                  ),
                                if (userId != null)
                                  SizedBox(
                                    height: 80,
                                  ),
                                  if(ApiConstants.showText == true)
                                  SizedBox(height: 60,)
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
    );
  }

  Widget _buildProfileOption({
    required BuildContext context,
    required IconData icon,
    required Widget image,
    required String title,
     String? link,
    String? trailingText,
    required VoidCallback onTap,
  }) {
    Size size = MediaQuery.of(context).size;
    bool isTablet = size.width >= 768;
    return Padding(
      padding: EdgeInsets.all(isTablet ? 8.0 : 0),
      child: Container(
        decoration: BoxDecoration(),
        child: ListTile(
          splashColor: Colors.transparent,
          contentPadding: EdgeInsets.symmetric(horizontal: 15),
          // selectedTileColor: Colors.red,
          leading: image,
          title: Text(
            title,
            style: TextStyle(
                fontSize: isTablet ? 22 : 15,
                fontWeight: FontWeight.w400,
                fontFamily: "Omnes"),
          ),
          subtitle: ApiConstants.showText == true ? SelectableText(
  link ?? '',
  style: TextStyle(
    fontSize: isTablet ? 16 : 14,
    fontFamily: "Omnes",
    color: Color(0xFF1199A8),
    fontWeight: FontWeight.bold,
  ),
) : null,
          trailing: trailingText != null
              ? Text(
                  trailingText,
                  style: TextStyle(fontSize: isTablet ? 19 : 16),
                )
              : Icon(
                  Icons.arrow_forward_ios,
                  size: isTablet ? 22 : 16.0,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  final String url;
  final String text;

  const WebViewScreen({super.key, required this.url, required this.text});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late WebViewController controller;
  bool isLoading = true; // To manage loading state

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('EDPFlutterApp')
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              isLoading = true; // Show loader when page starts loading
            });
          },
          onPageFinished: (url) {
            setState(() {
              isLoading = false; // Hide loader when page finishes loading
            });
          },
          onWebResourceError: (error) {
            setState(() {
              isLoading = false; // Hide loader on error
            });
          },
        //   onNavigationRequest: (NavigationRequest request) {
        //   if (request.url.endsWith('.pdf')) {
        //     launchUrl(
        //       Uri.parse(request.url),
        //       mode: LaunchMode.externalApplication,
        //     );
        //     return NavigationDecision.prevent;
        //   }
        //   return NavigationDecision.navigate;
        // },
        onNavigationRequest: (NavigationRequest request) {
  final url = request.url;

  // Handle file downloads externally
  if (url.endsWith('.pdf') || url.endsWith('.docx') || url.endsWith('.zip')) {
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    return NavigationDecision.prevent;
  }

  return NavigationDecision.navigate;
},

        ),
      )
      ..loadRequest(Uri.parse(
        widget.url.startsWith('http')
            ? widget.url
            : 'https://edp.ead.ae/edpweb${widget.url}',
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.text,
          style: TextStyle(
            fontSize: 18,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (isLoading)
            Center(
              child: Container(
                color: Colors.white.withOpacity(0.7),
                child: Loader(),
              ),
            ),
        ],
      ),
    );
  }
}


/*
class WebViewScreen extends StatefulWidget {
  final String url;
  final String text;

  const WebViewScreen({super.key, required this.url, required this.text});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late WebViewController controller;
  bool isLoading = true; // To manage loading state

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('EDPFlutterApp')
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              isLoading = true; // Show loader when page starts loading
            });
          },
          onPageFinished: (url) {
            setState(() {
              isLoading = false; // Hide loader when page finishes loading
            });
          },
          onWebResourceError: (error) {
            setState(() {
              isLoading = false; // Hide loader on error
            });
          },
        //   onNavigationRequest: (NavigationRequest request) {
        //   if (request.url.endsWith('.pdf')) {
        //     launchUrl(
        //       Uri.parse(request.url),
        //       mode: LaunchMode.externalApplication,
        //     );
        //     return NavigationDecision.prevent;
        //   }
        //   return NavigationDecision.navigate;
        // },
       onNavigationRequest: (NavigationRequest request) {
  final url = request.url;

  if (url.endsWith('.pdf') || url.endsWith('.docx') || url.contains('download')) {
    downloadFileToDownloads(context,url);
    return NavigationDecision.prevent;
  }

  return NavigationDecision.navigate;
},
        ),
      )
      ..loadRequest(Uri.parse(
        widget.url.startsWith('http')
            ? widget.url
            : 'https://edp.ead.ae/edpweb${widget.url}',
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.text,
          style: TextStyle(
            fontSize: 18,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (isLoading)
            Center(
              child: Container(
                color: Colors.white.withOpacity(0.7),
                child: Loader(),
              ),
            ),
        ],
      ),
    );
  }
  void showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false, // Prevent closing the dialog by tapping outside
    builder: (BuildContext context) {
      return AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(color: AppColors.primary,),
            SizedBox(width: 20),
            Expanded(child: Text("Downloading...")),
          ],
        ),
      );
    },
  );
}

Future<String> getAvailableFilePath(String downloadsPath, String fileName) async {
  String baseName = fileName;
  String extension = '';

  if (fileName.contains('.')) {
    extension = fileName.substring(fileName.lastIndexOf('.') + 1);
    baseName = fileName.substring(0, fileName.lastIndexOf('.'));
  }

  String fullPath = '$downloadsPath/$baseName.$extension';
  int count = 1;

  while (await File(fullPath).exists()) {
    fullPath = '$downloadsPath/$baseName($count).$extension';
    count++;
  }

  return fullPath;
}

Future<void> downloadFileToDownloads(BuildContext context, String url) async {
  final status = await Permission.storage.request();
  if (!status.isGranted) {
     await Permission.manageExternalStorage.request();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Storage permission denied')),
    );
    return;
  }

  final downloadsPath = '/storage/emulated/0/Download';
  final fileName = Uri.decodeFull(url.split('/').last); // decode %20 to spaces, etc.
  final fullPath = await getAvailableFilePath(downloadsPath, fileName);

  showLoadingDialog(context); // your custom loading dialog with CircularProgressIndicator

  try {
    await Dio().download(url, fullPath);
    Navigator.of(context, rootNavigator: true).pop(); // Close loading dialog

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Download complete: $fileName')),
    );
  } catch (e) {
    Navigator.of(context, rootNavigator: true).pop(); // Close loading dialog

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Download failed: $e')),
    );
  }
}

  
// Future<void> downloadFileToDownloads(BuildContext context, String url) async {
//   final status = await Permission.storage.request();
//   if (!status.isGranted) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Storage permission denied')),
//     );
//     return;
//   }

//   final downloadsPath = '/storage/emulated/0/Download'; // Android only
//   final fileName = url.split('/').last;
//   final fullPath = '$downloadsPath/$fileName';

//   try {
//     await Dio().download(url, fullPath);

//     // ✅ Show success SnackBar
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Download complete: $fileName')),
//     );
//   } catch (e) {
//     // ❌ Show error SnackBar
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Download failed')),
//     );
//   }
// }
}

*/