import 'dart:async';
import 'package:edpapp/application/application_provider/application_provider.dart';
import 'package:edpapp/application/view/widget/carousel-1.dart';
import 'package:edpapp/application/view/widget/carousel-2.dart';
import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/common/app_images.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_text.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:edpapp/features/home/presentation/widgets/iframe_widget.dart';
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
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    //UserRepository().getUserProfile(widget.userId);
    _controller = VideoPlayerController.asset(
      "assets/video/EDP_video.mp4",
      // 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    )..initialize().then((_) {
        // Once the video is initialized, autoplay and loop it
        _controller
          ..setVolume(0.0)
          ..setLooping(true)
          ..play();
        setState(() {});
      });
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

  final String iframeHtml = '''
    <iframe
      width="100%"
      height="400"
      src="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3153.086579795315!2d-122.08408928468198!3d37.42206577982527!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x808fb5d94b7d3e2f%3A0x7ec8476cd5d3b29e!2sGoogleplex!5e0!3m2!1sen!2sus!4v1684175581617!5m2!1sen!2sus"
      frameborder="0"
      style="border:0;"
      allowfullscreen
      aria-hidden="false"
      tabindex="0">
    </iframe>
  ''';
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
                                          color: Colors
                                              .black, // Placeholder background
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
                            WebViewIframeExample(),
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
                            WebViewIframeExample(),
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
