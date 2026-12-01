import 'package:edpapp/change_password/provider/change_password_provider.dart';
import 'package:edpapp/change_password/repository/change_password_repository.dart';
import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/common/app_constants.dart';
import 'package:edpapp/common/app_text_styles.dart';
import 'package:edpapp/core/model/user_detail_model.dart';
import 'package:edpapp/core/utils/custom_background.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_divider.dart';
import 'package:edpapp/core/utils/custom_snack_bar.dart';
import 'package:edpapp/core/utils/custom_text.dart';
import 'package:edpapp/core/utils/custom_textfield.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_localizations.dart';

class ChangePasswordWidget extends StatefulWidget {
  final Size size;
  final BuildContext currentContext;
  final String userEmail;
  const ChangePasswordWidget(
      {super.key,
      required this.size,
      required this.currentContext,
      required this.userEmail});

  @override
  State<ChangePasswordWidget> createState() => _ChangePasswordWidgetState();
}

class _ChangePasswordWidgetState extends State<ChangePasswordWidget> {
  TextEditingController passwordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  bool isButtonEnabled = false;
  bool _isPasswordHidden = true;
  bool _isNewPasswordHidden = true;
  bool _isConPasswordHidden = true;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? passwordError;
  String? newPasswordError;
  String? confirmPasswordError;
  void _validateForm() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isButtonEnabled = true;
      });
    } else {
      setState(() {
        isButtonEnabled = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    // Initialize controllers
    passwordController = TextEditingController(text: userData?.password ?? '');
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();

    // Add listeners for validation
    passwordController.addListener(_validateFields);
    newPasswordController.addListener(_validateFields);
    confirmPasswordController.addListener(_validateFields);
  }

  void _validateFields() {
    setState(() {
      isButtonEnabled = passwordController.text.isNotEmpty &&
          newPasswordController.text.isNotEmpty &&
          confirmPasswordController.text.isNotEmpty;
    });
  }
//  void _validateFields() {
//     setState(() {
//       isButtonEnabled = _validateAll();
//     });
//   }

  bool _validateAll() {
    // Validate individual fields
    return _validatePassword(passwordController.text) == null &&
        _validateNewPassword(newPasswordController.text) == null &&
        _validateConfirmPassword(
                newPasswordController.text, confirmPasswordController.text) ==
            null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) {
      return "Current password cannot be empty.";
    }
    // Add more validation rules as needed
    return null;
  }

  String? _validateNewPassword(String value) {
    if (value.isEmpty) {
      return "New password cannot be empty.";
    }
    if (value.length < 6) {
      return "Password must be at least 6 characters.";
    }
    return null;
  }

  String? _validateConfirmPassword(String newPassword, String confirmPassword) {
    if (confirmPassword.isEmpty) {
      return "Confirm password cannot be empty.";
    }
    if (newPassword != confirmPassword) {
      return "Passwords do not match.";
    }
    return null;
  }

  void _submit() {
    setState(() {
      passwordError = _validatePassword(passwordController.text);
      newPasswordError = _validateNewPassword(newPasswordController.text);
      confirmPasswordError = _validateConfirmPassword(
          newPasswordController.text, confirmPasswordController.text);
    });

    if (isButtonEnabled) {
      // Perform password change logic
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!.passwordChangeSuccess),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2)),
      );
    }
  }

  Future<void> _changePassword(ChangePassProvider authProvider) async {
    if (_formKey.currentState?.validate() ?? false) {
      try {
        await authProvider.changePassword(
          email: widget.userEmail,
          oldPassword: passwordController.text,
          newPassword: newPasswordController.text,
          confirmNewPassword: confirmPasswordController.text,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(AppLocalizations.of(context)!.passwordChangeSuccess),
              duration: Duration(seconds: 2)),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.passwordIncorect),
            duration: Duration(seconds: 2),
            backgroundColor: AppColors.red,
          ), // Show actual API error message
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<ChangePassProvider>(context);
    final size = MediaQuery.sizeOf(context);
    bool isTablet = size.width >= 768;
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            // backgroundColor: Colors.red,
            title: Text(
              AppLocalizations.of(context)!.password,
              style: TextStyle(
                  fontSize: isTablet ? 22 : 18,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : AppColors.black,
                  fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              child: SizedBox(
                height: size.height,
                width: size.width,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: widget.size.width * 0.02,
                      ),
                      Row(
                        children: [],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          AppLocalizations.of(context)!.currentPassword,
                          style: TextStyle(fontSize: isTablet ? 18 : 14),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CustomTextField(
                          controller: passwordController,
                          obscureText: _isPasswordHidden,
                          style: TextStyle(fontSize: isTablet ? 22 : 16),
                          hintTextStyle:
                              TextStyle(fontSize: isTablet ? 17 : 15),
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
                          fillColor:
                              Theme.of(context).brightness == Brightness.dark
                                  ? Color(0xFF303031)
                                  : Color(0xFFF4F4F4),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.transparent,
                            ),
                          ),
                          hintText:
                              AppLocalizations.of(context)!.currentPassword,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!
                                  .currentPassword;
                            }
                            return null;
                          },
                        ),
                      ),
                      // SizedBox(
                      //   height: widget.size.width * 0.04,
                      // ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          AppLocalizations.of(context)!.newPassword,
                          style: TextStyle(fontSize: isTablet ? 18 : 14),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CustomTextField(
                          controller: newPasswordController,
                          obscureText: _isNewPasswordHidden,
                          style: TextStyle(fontSize: isTablet ? 22 : 16),
                          hintTextStyle:
                              TextStyle(fontSize: isTablet ? 17 : 15),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isNewPasswordHidden
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _isNewPasswordHidden = !_isNewPasswordHidden;
                              });
                            },
                          ),
                          filled: true,
                          fillColor:
                              Theme.of(context).brightness == Brightness.dark
                                  ? Color(0xFF303031)
                                  : Color(0xFFF4F4F4),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.transparent,
                            ),
                          ),
                          hintText:
                              AppLocalizations.of(context)!.enterNewPassword,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!
                                  .pleaseEnterNewPassword;
                            } else if (value.length < 8) {
                              return AppLocalizations.of(context)!
                                  .passwordMustSix;
                            } else if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]')
                                .hasMatch(value)) {
                              return AppLocalizations.of(context)!.passwordSpl;
                            }
                            return null;
                          },
                        ),
                      ),
                      // SizedBox(
                      //   height: widget.size.width * 0.04,
                      // ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          AppLocalizations.of(context)!.confirmPassword,
                          style: TextStyle(fontSize: isTablet ? 18 : 14),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: CustomTextField(
                          controller: confirmPasswordController,
                          obscureText: _isConPasswordHidden,
                          style: TextStyle(fontSize: isTablet ? 22 : 16),
                          hintTextStyle:
                              TextStyle(fontSize: isTablet ? 17 : 15),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isConPasswordHidden
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _isConPasswordHidden = !_isConPasswordHidden;
                              });
                            },
                          ),
                          filled: true,
                          fillColor:
                              Theme.of(context).brightness == Brightness.dark
                                  ? Color(0xFF303031)
                                  : Color(0xFFF4F4F4),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.transparent,
                            ),
                          ),
                          hintText: AppLocalizations.of(context)!
                              .enterConfirmPassword,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppLocalizations.of(context)!
                                  .pleaseConfirmPassword;
                            } else if (value != newPasswordController.text) {
                              return AppLocalizations.of(context)!
                                  .passwordNotMatch;
                            }
                            return null;
                          },
                        ),
                      ),
                      // SizedBox(
                      //   height: widget.size.width * 0.06,
                      // ),
                      // Spacer(),

                      // SizedBox(
                      //   height: widget.size.width * 0.08,
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: SizedBox(
            height: 100,
            child: authProvider.isLoading
                ? Center(child: const CircularProgressIndicator())
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: CustomButton(
                        width: double.infinity,
                        height: 50,
                        textSize: isTablet ? 20 : 16,
                        buttonName: AppLocalizations.of(context)!.update,
                        buttonColor: isButtonEnabled
                            ? null
                            : Theme.of(context).focusColor,
                        onTap: isButtonEnabled
                            ? () {
                                print("EMail-------->${widget.userEmail}");
                                _changePassword(authProvider);
                                if (_formKey.currentState!.validate()) {}
                              }
                            : null,
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget changePasswordSuccess(Size size, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset("assets/images/success.png"),
            MyText(
              text: AppLocalizations.of(context)!
                  .passwordChangeSuccess
                  .toString()
                  .replaceAll('\\n', '\n'),
              maxLines: 2,
              textAlign: TextAlign.center,
              textStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
            ),
            SizedBox(
              height: size.width * 0.08,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomButton(
                  width: size.width * 0.9,
                  height: size.width * 0.12,
                  buttonName: AppLocalizations.of(context)!.done,
                  gradient: LinearGradient(colors: [
                    Color(0XFF036068),
                    Color(0XFF596451),
                    Color(0XFF1E7C87),
                    Color(0XFF4C7950),
                    Color(0XFF1199A8),
                  ]),
                  onTap: () {
                    Navigator.of(widget.currentContext).pop();
                  },
                ),
              ],
            ),
            SizedBox(
              height: size.width * 0.04,
            ),
          ],
        ),
      ],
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
