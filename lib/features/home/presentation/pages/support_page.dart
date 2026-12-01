import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common/common.dart';
import '../../../../l10n/app_localizations.dart';

class ContactUsPage extends StatelessWidget {
  static const String routeName = '/contactUsPage';
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return contactUs(size, context);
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
    path: 'customerhappiness@ead.gov.ae', // Replace with the recipient's email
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

Widget contactUs(Size size, BuildContext context) {
  final size = MediaQuery.sizeOf(context);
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
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? Color(0XFF121213)
                    : AppColors.white,
                appBar: AppBar(
                  centerTitle: true,
                  // backgroundColor: Colors.red,
                  title: Text(
                    AppLocalizations.of(context)!.support,
                    style: TextStyle(
                        fontSize: isTablet ? 25 : 18,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : AppColors.black,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                body: Container(
                  padding: EdgeInsets.all(size.width * 0.04),
                  height: size.height,
                  width: size.width,
                  decoration: BoxDecoration(),
                  child: Column(
                    children: [
                      Container(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Color(0XFF303031)
                            : AppColors.white,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: ListTile(
                            onTap: () {
                              _makePhoneCall(phoneNumber);
                            },
                            contentPadding: EdgeInsets.zero,
                            leading: Image.asset(AppImages.call,
                                height: isTablet ? 30 : 20,
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? AppColors.white
                                    : AppColors.black),
                            title: Text(
                              AppLocalizations.of(context)!.viaCall,
                              style: TextStyle(
                                fontSize: isTablet ? 20 : 16,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'omnes',
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? AppColors.white
                                    : AppColors.black,
                              ),
                            ),
                            subtitle: Text(
                              phoneNumber,
                              style: TextStyle(
                                fontSize: isTablet ? 18 : 14,
                                // color: Colors.grey[700],
                                fontFamily: 'omnes',
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? AppColors.white
                                    : AppColors.black,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right,
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.white
                                  : AppColors.black,
                              size: isTablet ? 25 : 16,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Color(0XFF303031)
                            : AppColors.white,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: ListTile(
                            onTap: _openGmail,
                            contentPadding: EdgeInsets.zero,
                            leading: Image.asset(
                              AppImages.email,
                              height: isTablet ? 30 : 20,
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.white
                                  : AppColors.black,
                            ),
                            title: Text(
                              AppLocalizations.of(context)!.viaEmail,
                              style: TextStyle(
                                fontSize: isTablet ? 20 : 16,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'omnes',
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? AppColors.white
                                    : AppColors.black,
                              ),
                            ),
                            subtitle: Text(
                              "customerhappiness@ead.gov.ae",
                              style: TextStyle(
                                fontSize: isTablet ? 18 : 14,
                                // color: Colors.grey[700],
                                fontFamily: 'omnes',
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? AppColors.white
                                    : AppColors.black,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right,
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.white
                                  : AppColors.black,
                              size: isTablet ? 26 : 16,
                            ),
                          ),
                        ),
                      )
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
