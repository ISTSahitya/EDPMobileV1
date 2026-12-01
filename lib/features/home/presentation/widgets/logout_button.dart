import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/common/login_helper.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/features/home/presentation/pages/home_page.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class LogOutButton extends StatelessWidget {
  const LogOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    bool isTablet = size.width >= 768;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 25),
      child: InkWell(
          onTap: () async {
            bool? shouldLogout = await showDialog<bool>(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext context) {
                return AlertDialog(
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                          ? AppColors.greyHintColor
                          : AppColors.white,
                  title: Text(
                    AppLocalizations.of(context)!.logout,
                    style: TextStyle(
                        fontFamily: "Omnes", fontSize: isTablet ? 24 : 18),
                  ),
                  content: Text(
                    AppLocalizations.of(context)!.logoutAlert,
                    style: TextStyle(fontSize: isTablet ? 22 : 16),
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                      child: Text(
                        AppLocalizations.of(context)!.no,
                        style: TextStyle(
                            fontFamily: "Omnes", fontSize: isTablet ? 22 : 16),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(true);
                      },
                      child: Text(
                        AppLocalizations.of(context)!.yes,
                        style: TextStyle(
                            fontFamily: "Omnes", fontSize: isTablet ? 22 : 16),
                      ),
                    ),
                  ],
                );
              },
            );

            if (shouldLogout == true) {
              try {
                await LoginHelper.clearLoginData();
                // await SigninProvider().stopTokenRefreshTimer;
                // SnackBarUtils.showSuccessSnackBar(context, "You have been logged out successfully.");
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppLocalizations.of(context)!.logoutMessage),
                    duration: Duration(seconds: 2),
                  ),
                );

                // Wait for the SnackBar to finish showing before navigating
                await Future.delayed(Duration(seconds: 2));

                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => HomePage()),
                  (Route<dynamic> route) => false,
                );
              } catch (e) {
                // SnackBarUtils.showSuccessSnackBar(context, "Error logging out: $e");
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error logging out: $e'),
                  ),
                );
              }
            }
          },
          child: CustomButton(
            width: 200,
            height: isTablet ? 70 : 50,
            buttonName: AppLocalizations.of(context)!.logout,
          )),
    );
  }
}
