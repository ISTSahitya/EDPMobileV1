import 'dart:async';
import 'package:edpapp/application/application_provider/application_provider.dart';
import 'package:edpapp/application/view/widget/carousel-1.dart';
import 'package:edpapp/application/view/widget/carousel-2.dart';
import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/common/app_images.dart';
import 'package:edpapp/common/video_service.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_text.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:edpapp/features/enviroportal/presentation/pages/enviroportal_map_screen.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:edpapp/user_profile/user_repository/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

class BaseMapPage extends StatefulWidget {
  final int userId;
  final String token;
  const BaseMapPage({super.key, required this.userId, required this.token});

  @override
  State<BaseMapPage> createState() => _BaseMapPageState();
}

class _BaseMapPageState extends State<BaseMapPage> {
  VideoPlayerController get _controller =>
      VideoService.instance.controller ??
      VideoPlayerController.asset("assets/video/EDP_video.mp4");

  @override
  void initState() {
    super.initState();
    if (VideoService.instance.controller == null) {
      VideoService.instance.initialize().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  final String phoneNumber = "800555";

  void _makePhoneCall(String number) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      throw 'Could not launch $phoneUri';
    }
  }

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

  @override
  Widget build(BuildContext context) {
    final applicationProvider = Provider.of<ApplicationProvider>(context);
    Size size = MediaQuery.of(context).size;
    bool isMobile = size.width < 768;
    bool isTablet = size.width >= 768 && size.width < 1024;
      final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    return BlocProvider.value(
      value: BlocProvider.of<HomeBloc>(context),
      child: Container(
          height: size.height,
          width: size.width,
          color: Theme.of(context).brightness == Brightness.dark
              ? Color(0XFF121213)
              : Theme.of(context).scaffoldBackgroundColor,
          padding: EdgeInsets.only(
              top: size.width * 0.05 + MediaQuery.of(context).padding.top,
              // right: size.width * 0.025,
              // left: size.width * 0.025,
              bottom: size.width * 0.05),
          child: isMobile
              ?
              //     applicationProvider.applications.isEmpty && applicationProvider.themes.isEmpty
              //             ? Center(child: Loader())
              // :
              Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SizedBox(width: size.width * 0.02),
                          Image.asset(
                            AppImages.loginPopupIcon,
                            width: isPortrait
            ?    size.width * 0.105 : size.width * 0.105,
                          ),
                          SizedBox(width: size.width * 0.02),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MyText(
                                text: 'هيئة البيئة - أبوظبي',
                                textStyle: TextStyle(
                                    fontSize: 12,
                                    color: Color(0XFF00754A),
                                    fontFamily: "Omnes"),
                              ),
                              MyText(
                                text: 'Environment Agency - ABU DHABI',
                                textStyle: TextStyle(
                                    fontSize: 12,
                                    color: Color(0XFF00754A),
                                    fontFamily: "Omnes"),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                SizedBox(
                                  height: 500,
                                  child: _controller.value.isInitialized
                                      ? FittedBox(
                                          fit: BoxFit.cover,
                                          child: SizedBox(
                                            width: _controller.value.size.width,
                                            height:
                                                _controller.value.size.height,
                                            child: VideoPlayer(_controller),
                                          ),
                                        )
                                      : Container(
                                          height: 500, // Placeholder height
                                          color: Theme.of(context).brightness == Brightness.dark
                                              ? Color(0XFF121213)
                                              : Color(0XFFEDF6F4), // Placeholder background
                                          child: Center(
                                              child:
                                                  CircularProgressIndicator()), // Loading indicator
                                        ),
                                ),
                                Positioned(
                                  bottom: size.width * 0.05,
                                  left: size.width * 0.20,
                                  right: size.width * 0.20,
                                  child: Align(
                                    alignment: Alignment.center,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        RichText(
                                          textAlign: TextAlign.center,
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    "${AppLocalizations.of(context)!.unlock} ", // First sentence in bold
                                                style: const TextStyle(
                                                  fontFamily: "Omnes",
                                                  fontWeight: FontWeight.normal,
                                                  fontSize:
                                                      18, // Adjust the font size as needed
                                                  color: Colors.white,
                                                ),
                                              ),
                                              TextSpan(
                                                text: AppLocalizations.of(
                                                        context)!
                                                    .env, // Remaining text in regular style
                                                style: const TextStyle(
                                                  fontFamily: "Omnes",
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    "\n${AppLocalizations.of(context)!.fora} ", // Remaining text in regular style
                                                style: const TextStyle(
                                                  fontFamily: "Omnes",
                                                  fontWeight: FontWeight.normal,
                                                  fontSize: 18,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              TextSpan(
                                                text: AppLocalizations.of(
                                                        context)!
                                                    .future, // Remaining text in regular style
                                                style: const TextStyle(
                                                  fontFamily: "Omnes",
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                  color: Colors.white,
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          AppLocalizations.of(context)!.your,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: size.width * 0.030,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                            fontFamily: "Omnes",
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            CarouselWidget_1(
                              title: AppLocalizations.of(context)!.exploreApp,
                              description:
                                  AppLocalizations.of(context)!.exploreDesc,
                              userId: widget.userId,
                              token: widget.token,
                            ),
                            SizedBox(height: 20),
                            CarouselWidget(
                              title:
                                  AppLocalizations.of(context)!.cataloguesEnv,
                              description:
                                  AppLocalizations.of(context)!.catalogueDes,
                              userId: widget.userId,
                              token: widget.token,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Container(
                                height: size.height * 0.24,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Color(0xff303031)
                                        : AppColors.secondary),
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Column(
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)!.contact,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: "Omnes",
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Text(
                                          AppLocalizations.of(context)!
                                              .contactDesc,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.dark
                                                    ? Colors.grey
                                                    : Colors.grey[700],
                                            fontFamily: "Omnes",
                                          ),
                                        ),
                                      ),
                                      Spacer(),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // Email Us Button
                                          OutlinedButton.icon(
                                            onPressed: _openGmail,
                                            icon: Icon(
                                              Icons.email_outlined,
                                              color: Colors.teal,
                                            ),
                                            label: Text(
                                              AppLocalizations.of(context)!
                                                  .emailUs,
                                              style: TextStyle(
                                                color: Colors.teal,
                                                fontFamily: "Omnes",
                                              ),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              fixedSize: Size(
                                                size.width * 0.3,
                                                size.width * 0.12,
                                              ),
                                              side: BorderSide(
                                                  color: Colors
                                                      .teal), // Border color
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10), // Rounded corners
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 16, vertical: 12),
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          // Call Us Button
                                          CustomButton(
                                              onTap: () {
                                                _makePhoneCall(phoneNumber);
                                              },
                                              height: size.width * 0.12,
                                              width: size.width * 0.3,
                                              buttonName:
                                                  AppLocalizations.of(context)!
                                                      .callUs),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            _MapEntryCard(),
                            SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: isPortrait ? size.width * 0.08 : size.width * 0.06,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(width: size.width * 0.02),
                            Image.asset(
                              AppImages.loginPopupIcon,
                              width: isPortrait ?  size.width * 0.105 : size.width * 0.07,
                            ),
                            SizedBox(width: size.width * 0.02),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                MyText(
                                  text: 'هيئة البيئة - أبوظبي',
                                  textStyle: TextStyle(
                                      fontSize: isPortrait ? size.width * 0.025 : size.width * 0.018 ,
                                      color: Color(0XFF00754A),
                                      fontFamily: "Omnes"),
                                ),
                                MyText(
                                  text: 'Environment Agency - ABU DHABI',
                                  textStyle: TextStyle(
                                      fontSize: isPortrait ? size.width * 0.025 : size.width * 0.018 ,
                                      color: Color(0XFF00754A),
                                      fontFamily: "Omnes"),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.02),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Stack(
                              children: [
                                SizedBox(
                                  height: _controller.value.isInitialized
                                      ? 700
                                      : 200,
                                  child: _controller.value.isInitialized
                                      ? FittedBox(
                                          fit: BoxFit.cover,
                                          child: SizedBox(
                                            width: _controller.value.size.width,
                                            height:
                                                _controller.value.size.height,
                                            child: VideoPlayer(_controller),
                                          ),
                                        )
                                      : Container(),
                                ),
                                Positioned(
                                  bottom: size.width * 0.05,
                                  top: isPortrait ? size.height * 0.05 : size.height * 0.05,
                                  left: size.width * 0.20,
                                  right: size.width * 0.20,
                                  child: Align(
                                    alignment: Alignment.center,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        RichText(
                                          textAlign: TextAlign.center,
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    "${AppLocalizations.of(context)!.unlock} ", // First sentence in bold
                                                style: TextStyle(
                                                  fontFamily: "Omnes",
                                                  fontWeight: FontWeight.normal,
                                                  fontSize: isPortrait ? size.width *
                                                      0.030 : size.width * 0.02, // Adjust the font size as needed
                                                  color: Colors.white,
                                                ),
                                              ),
                                              TextSpan(
                                                text: AppLocalizations.of(
                                                        context)!
                                                    .env, // Remaining text in regular style
                                                style: TextStyle(
                                                  fontFamily: "Omnes",
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: isPortrait ? size.width *
                                                      0.030 : size.width * 0.02,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    "\n${AppLocalizations.of(context)!.fora} ", // Remaining text in regular style
                                                style: TextStyle(
                                                  fontFamily: "Omnes",
                                                  fontWeight: FontWeight.normal,
                                                  fontSize: isPortrait ? size.width *
                                                      0.030 : size.width * 0.02,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              TextSpan(
                                                text: AppLocalizations.of(
                                                        context)!
                                                    .future, // Remaining text in regular style
                                                style: TextStyle(
                                                  fontFamily: "Omnes",
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: isPortrait ? size.width *
                                                      0.030 : size.width * 0.02,
                                                  color: Colors.white,
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                         SizedBox(height:isPortrait ? 10 : 8),
                                        Text(
                                          AppLocalizations.of(context)!.your,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: isPortrait ? size.width *
                                                      0.030 : size.width * 0.02,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                            fontFamily: "Omnes",
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            CarouselWidget_1(
                              title: AppLocalizations.of(context)!.exploreApp,
                              description:
                                  AppLocalizations.of(context)!.exploreDesc,
                              userId: widget.userId,
                              token: widget.token,
                            ),
                            SizedBox(height: 20),
                            CarouselWidget(
                              title:
                                  AppLocalizations.of(context)!.cataloguesEnv,
                              description:
                                  AppLocalizations.of(context)!.catalogueDes,
                              userId: widget.userId,
                              token: widget.token,
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Container(
                                height:isPortrait ? size.width * 0.27 : size.width * 0.22,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Color(0xff303031)
                                        : AppColors.secondary),
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Column(
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)!.contact,
                                        style: TextStyle(
                                          // fontSize:isPortrait ? size.width * 0.033 : size.width * 0.025,
                                          fontSize:isPortrait ? 18 : 18,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: "Omnes",
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Text(
                                          AppLocalizations.of(context)!
                                              .contactDesc,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            // fontSize:isPortrait ? size.width * 0.030 : size.width * 0.023,
                                          fontSize:isPortrait ? 17 : 17,
                                            color:
                                                Theme.of(context).brightness ==
                                                        Brightness.dark
                                                    ? Colors.grey
                                                    : Colors.grey[700],
                                            fontFamily: "Omnes",
                                          ),
                                        ),
                                      ),
                                      isPortrait ? Spacer() : SizedBox(height: size.height * 0.04,),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // Email Us Button
                                          OutlinedButton.icon(
                                            onPressed: _openGmail,
                                            icon: Icon(
                                              Icons.email_outlined,
                                              size:isPortrait ? size.width * 0.04 : size.width * 0.025,
                                              color: Colors.teal,
                                            ),
                                            label: Text(
                                              AppLocalizations.of(context)!
                                                  .emailUs,
                                              style: TextStyle(
                                                  color: Colors.teal,
                                                  fontFamily: "Omnes",
                                                  // fontSize:isPortrait ? size.width * 0.025 : size.width * 0.02
                                                  fontSize:isPortrait ? 17 : 17
                                                  ),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              fixedSize:isPortrait ? Size(
                                                size.width * 0.3,
                                                size.width * 0.08,
                                              ) :  Size(
                                                size.width * 0.2,
                                                size.width * 0.06,
                                              ),
                                              side: BorderSide(
                                                  color: Colors
                                                      .teal), // Border color
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        10), // Rounded corners
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 16, vertical: 12),
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          // Call Us Button
                                          CustomButton(
                                              onTap: () {
                                                _makePhoneCall(phoneNumber);
                                              },
                                              height:isPortrait ? size.width * 0.08  : size.width * 0.06,
                                              width:isPortrait ? size.width * 0.3 : size.width * 0.22,
                                              // textSize:isPortrait ? size.width * 0.025 : size.width * 0.02,
                                              textSize:isPortrait ? 17 : 17,
                                              buttonName:
                                                  AppLocalizations.of(context)!
                                                      .callUs),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            _MapEntryCard(),
                            SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ],
                )),
    );
  }
}

/// Tappable card that opens the native ArcGIS map screen full-screen.
/// Replaces the old WebView iframe widget.
class _MapEntryCard extends StatelessWidget {
  const _MapEntryCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, EnviroportalMapScreen.routeName),
        child: Container(
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF004975), Color(0xFF0c8355)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Background map icon
              Positioned(
                right: -10,
                bottom: -10,
                child: Icon(
                  Icons.map_outlined,
                  size: 140,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.map, color: Colors.white, size: 28),
                        const SizedBox(width: 10),
                        const Text(
                          'Enviroportal Map',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Omnes',
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Explore environmental layers, search locations,\nand identify features on the map.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontFamily: 'Omnes',
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Text(
                                'Open Map',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Omnes',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.arrow_forward,
                                  color: Colors.white, size: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
