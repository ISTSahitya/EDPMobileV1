import 'package:edpapp/core/utils/custom_background.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_loader.dart';
import 'package:edpapp/core/utils/custom_text.dart';
import 'package:edpapp/core/utils/custom_textfield.dart';
import 'package:edpapp/features/home/presentation/pages/home_page.dart';
import 'package:edpapp/features/home/presentation/widgets/microsoft_finction.dart';
import 'package:edpapp/features/home/presentation/widgets/signup_widgets.dart';
import 'package:edpapp/forget_password/provider/forget_password_provider.dart';
import 'package:edpapp/forget_password/view/fogot_password_screen.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:edpapp/signIn/signIn_provider/signIn_provider.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../common/common.dart';
import '../../application/home_bloc.dart';

class SignInWidget extends StatefulWidget {
  final Size size;
  final BuildContext currentContext;

  SignInWidget({super.key, required this.size, required this.currentContext});

  @override
  State<SignInWidget> createState() => _SignInWidgetState();
}

class _SignInWidgetState extends State<SignInWidget> {
  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  bool _rememberMe = false;
  bool _isLoading = false;
  bool _isPasswordHidden = true;
  @override
  void initState() {
    super.initState();
    _loadRememberedCredentials();
  }

  Future<void> _loadRememberedCredentials() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _rememberMe = prefs.getBool('rememberMe') ?? false;
      if (_rememberMe) {
        _emailController.text = prefs.getString('email') ?? '';
        _passwordController.text = prefs.getString('password') ?? '';
      }
    });
  }

  Future<void> _saveCredentials() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setBool('rememberMe', true);
      await prefs.setString('email', _emailController.text.trim());
      await prefs.setString('password', _passwordController.text.trim());
    } else {
      await prefs.setBool('rememberMe', false);
      await prefs.remove('email');
      await prefs.remove('password');
    }
  }

  String? accessToken;
  String? lastUrlSegment;

  @override
  Widget build(BuildContext context) {
  return OrientationBuilder(
    builder: (context, orientation) {
    final authProvider = Provider.of<SigninProvider>(context);
    final size = MediaQuery.sizeOf(context);
    bool isTablet = size.width >= 768;
    final isPortrait = orientation == Orientation.portrait;
    return BlocBuilder<HomeBloc, HomeState>(builder: (context, state) {
      final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
      void _validateForm() {
        if (_formKey.currentState!.validate()) {
        } else {}
      }

      return Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: widget.size.height * 0.01,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  AppImages.loginPopupIcon,
                  width: isPortrait ? widget.size.width * 0.110 : widget.size.width * 0.07,
                ),
                SizedBox(width: widget.size.width * 0.02),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('هيئة البيئة - أبوظبي',
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 12,
                          fontFamily: "Omnes",
                        )),
                    Text('Environment Agency - ABU DHABI',
                        style: TextStyle(
                          fontSize: isTablet ? 18 : 12,
                          fontFamily: "Omnes",
                        )),
                  ],
                )
              ],
            ),
            SizedBox(
              height: widget.size.height * 0.02,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MyText(
                  text: AppLocalizations.of(context)!.welcomeBack,
                  textStyle: AppTextStyle.mediumStyle().copyWith(
                      fontSize: isTablet ? 32 : 27,
                      fontWeight: FontWeight.bold),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: 20.0),
                  child: MyText(
                    text: AppLocalizations.of(context)!.pleaseSignInToAccount,
                    textStyle: AppTextStyle.normalStyle().copyWith(
                      fontSize: isTablet ? 20 : 15,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Color(0xFFF4F4F4)
                          : Colors.grey[700],
                    ),
                  ),
                ),

                CustomTextField(
                  controller: _emailController,
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark
                      ? Color(0XFF303031)
                      : Color(0xFFF4F4F4),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Colors.transparent,
                    ),
                  ),
                  hintText: AppLocalizations.of(context)!.enterUsername,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return AppLocalizations.of(context)!
                          .pleaseEnterValidUserName;
                    } else {
                      return null;
                    }
                  },
                ),
                SizedBox(
                  height: widget.size.width * 0.04,
                ),
                // textfieldContainer(
                //   size,
                CustomTextField(
                  controller: _passwordController,
                  obscureText: _isPasswordHidden,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordHidden = !_isPasswordHidden;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: Theme.of(context).brightness == Brightness.dark
                      ? Color(0XFF303031)
                      : Color(0xFFF4F4F4),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Colors.transparent,
                    ),
                  ),
                  hintText: AppLocalizations.of(context)!.enterPassword,
                  // AppLocalizations.of(context)!.password,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return AppLocalizations.of(context)!.entervalidpassword;
                    } else if (value.length < 8) {
                      return AppLocalizations.of(context)!.passwordMustSix;
                    } else {
                      return null;
                    }
                  },
                ),
                //   context,
                // ),
                SizedBox(
                  height: widget.size.width * 0.04,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize
                            .min, // Shrinks the Row to only fit its children
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            child: Transform.scale(
                              scale: isTablet ? 1.3 : 1,
                              child: Checkbox(
                                //                                     shape: RoundedRectangleBorder(
                                //   borderRadius: BorderRadius.circular(2.0),
                                // ),
                                activeColor: Color(0XFF196162),
                                checkColor: Colors.white,
                                side: MaterialStateBorderSide.resolveWith(
                                  (states) => BorderSide(
                                    width: 1.0,
                                    color: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Color(0XFFAAB9C5)
                                        : Colors.grey.shade500,
                                  ),
                                ),
                                // value:
                                //     context.read<HomeBloc>().isChecked,
                                // onChanged: (value) {
                                //   context
                                //       .read<HomeBloc>()
                                //       .add(ToggleRememberMeEvent());
                                // },
                                value: _rememberMe,
                                onChanged: (value) {
                                  setState(() {
                                    _rememberMe = value!;
                                  });
                                },
                              ),
                            ),
                          ),
                          SizedBox(
                            width: widget.size.width * 0.02,
                          ),
                          MyText(
                            text: AppLocalizations.of(context)!.rememberMe,
                            textStyle: AppTextStyle.normalStyle().copyWith(
                                fontSize: isTablet ? 18 : 14,
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Color(0XFFAAB9C5)
                                    : Colors.grey[700],
                                fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      ForgotPasswordScreen()));
                          // context.read<HomeBloc>().add(
                          //       ForgotPasswordScreenEvent(
                          //           pageName: "Email"),
                          //     );
                        },
                        child: MyText(
                          text: AppLocalizations.of(context)!.forgotPassword,
                          textStyle: AppTextStyle.mediumStyle().copyWith(
                            fontSize: isTablet ? 18 : 16,
                            fontWeight: FontWeight.bold,
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? Color(0XFF1199A8)
                                    : Color(0XFF196162),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: isPortrait ? widget.size.width * 0.1 :  widget.size.width * 0.06,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    authProvider.isLoading
                        ? Loader()
                        : CustomButton(
                            width: isPortrait ? isTablet
                                ? widget.size.width * 0.9
                                : widget.size.width * 0.9 : isTablet
                                ? widget.size.width * 0.8
                                : widget.size.width * 0.9,
                            height: isPortrait ? isTablet
                                ? widget.size.width * 0.10
                                : widget.size.width * 0.12 : isTablet
                                ? widget.size.width * 0.07
                                : widget.size.width * 0.12,
                            buttonName: AppLocalizations.of(context)!.signIn,
                            textSize: isPortrait ? isTablet ? 22 : 16 : isTablet ? 22 : 16,
                            gradient:
                                // isFormValid
                                //     ?
                                AppColors.buttonGradientColor,
                            // : AppColors.disabledGradientButton,
                            onTap: () async {
                              _validateForm();
                              final email = _emailController.text.trim();
                              final password = _passwordController.text.trim();

                              if (email.isEmpty || password.isEmpty) {
                                // ScaffoldMessenger.of(context).showSnackBar(
                                //   SnackBar(content: Text("Please fill in both email and password")),
                                // );
                                return;
                              }
                              try {
                                final hashed = BCrypt.hashpw(
                                    password,
                                    BCrypt.gensalt(
                                        prefix: '\$2a', logRounds: 10));

                                final errorMessage =
                                    await authProvider.signIn(email, password);

                                if (errorMessage == null) {
                                  await _saveCredentials();

                                  // Show success snackbar
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            AppLocalizations.of(context)!
                                                .signInSuccess),
                                        backgroundColor: Colors.green),
                                  );

                                  // Navigate to the Home Screen
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(
                                        builder: (context) => HomePage()),
                                    (Route<dynamic> route) => false,
                                  );
                                } else {
                                  // Show only specific error messages in snackbar
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(errorMessage),
                                        backgroundColor: Colors.red),
                                  );
                                }
                              } catch (e) {
                                // This catch block will no longer show exceptions in snackbar
                                print(
                                    "Unexpected error: $e"); // Log error for debugging
                              }
                            }),
                  ],
                ),
                SizedBox(
                  height: widget.size.width * 0.05,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Expanded(
                          child: Divider(thickness: 1, color: Colors.grey)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(AppLocalizations.of(context)!.or),
                      ),
                      Expanded(
                          child: Divider(thickness: 1, color: Colors.grey)),
                    ],
                  ),
                ),
                MicrosoftWidget(),
              ],
            ),
            context.read<HomeBloc>().pageName == "Success"
                ? SizedBox()
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      MyText(
                          text:
                              "${AppLocalizations.of(context)!.dontHaveAccount}",
                          textStyle: TextStyle(
                            color: Colors.grey[700],
                            fontSize: isTablet ? 18 : 14,
                            fontFamily: "Omnes",
                          )
                          // AppTextStyle.mediumStyle(

                          // )
                          ),
                      InkWell(
                        child: MyText(
                            text: " ${AppLocalizations.of(context)!.signUp}",
                            textStyle: TextStyle(
                              fontSize: isTablet ? 18 : 14,
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Color(0XFF1199A8)
                                  : Color(0XFF196162),
                              fontWeight: FontWeight.bold,
                              fontFamily: "Omnes",
                            )
                            //    AppTextStyle.normalStyle()
                            //       .copyWith(decoration: TextDecoration.underline),
                            ),
                        onTap: () {
                          context.read<HomeBloc>().usernameController.clear();
                          context.read<HomeBloc>().passwordController.clear();
                          context.read<HomeBloc>().showPassword = false;
                          context.read<HomeBloc>().isChecked = false;
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => SignUpWidget(
                                      size: widget.size,
                                      currentContext: widget.currentContext)));
                          // Navigator.pop(context);
                          // showModalBottomSheet(
                          //   isDismissible: true,
                          //   isScrollControlled: true,
                          //   context: context,
                          //   builder: (_) {
                          //     return

                          // },
                          // );
                        },
                      )
                    ],
                  ),
          ],
        ),
      );
    });
      },
  );

}

Widget textfieldContainer(Size size, Widget child, BuildContext context,
    {width}) {
  return Container(
    // height: size.width * 0.12,
    width: width,
    decoration: BoxDecoration(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: BorderRadius.circular(10),
    ),
    child: child,
  );
}
}