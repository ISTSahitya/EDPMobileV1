import 'package:edpapp/core/utils/custom_background.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_textfield.dart';
import 'package:edpapp/features/auth/presentation/widgets/custom_dropdown.dart';
import 'package:edpapp/features/home/presentation/widgets/signin_widgets.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:edpapp/signIn/view/signIn_screen.dart';
import 'package:edpapp/signup/signUp_provider/signUp_provider.dart';
import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../../../../common/common.dart';
import '../../../../core/utils/custom_text.dart';
import '../../application/home_bloc.dart';

class SignUpWidget extends StatefulWidget {
  final Size size;
  final BuildContext currentContext;
  const SignUpWidget({
    super.key,
    required this.size,
    required this.currentContext,
  });

  @override
  State<SignUpWidget> createState() => _SignUpWidgetState();
}

class _SignUpWidgetState extends State<SignUpWidget> {
  final _formKey = GlobalKey<FormState>();
  @override
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _jobTitleController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();

  final bool _isPasswordHidden = true;
  @override
  void dispose() {
    // Dispose controllers when the widget is removed
    _usernameController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _jobTitleController.dispose();
    _organizationController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _phoneController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _submitForm(BuildContext context) async {
    if (_formKey.currentState?.validate() ?? false) {
      final signUpProvider =
          Provider.of<SignUpProvider>(context, listen: false);

      final success = await signUpProvider.signUp(
        userName: _usernameController.text,
        password: _passwordController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        email: _emailController.text,
        jobTitle: _jobTitleController.text,
        organization: _organizationController.text,
        address: _addressController.text,
        city: _cityController.text,
        state: _stateController.text,
        phone: _phoneController.text,
        postalCode: _postalCodeController.text,
      );

      if (success) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              signUpProvider.responseMessage ??
                  AppLocalizations.of(context)!.signUpSuccess,
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate to login screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
        );
      } else {
        // Show error message for unsuccessful sign-up
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              signUpProvider.responseMessage ??
                  AppLocalizations.of(context)!.signUpfailed,
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    bool isTablet = size.width >= 768;
     final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    return BlocBuilder<HomeBloc, HomeState>(builder: (context, state) {
      bool isFormValid =
          context.read<HomeBloc>().formKeySignup.currentState?.validate() ??
              false;
      return Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Color(0XFF121213)
            : Colors.white,
        body: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 50), // Spacing for the header
                  Text(
                    AppLocalizations.of(context)!.signUp,
                    style: TextStyle(
                      fontSize: isTablet ? 30 : 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Omnes",
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.pleaseCreateAccount,
                    style: TextStyle(
                      fontSize: isTablet ? 20 : 14,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Color(0XFFFFFFFF).withOpacity(0.6)
                          : Colors.grey[700],
                      fontFamily: "Omnes",
                    ),
                  ),
                  SizedBox(height: 20),
                  CustomTextField(
                    controller: _usernameController,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(
                          left: size.width * 0.04, top: size.width * 0.034),
                      child: MyText(
                        text: '*',
                        textStyle: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                            fontSize: 20),
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterUsername,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return AppLocalizations.of(context)!.enterUsername;
                      } else {
                        return null;
                      }
                    },
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  CustomTextField(
                    controller: _passwordController,
                    obscureText: !context.read<HomeBloc>().showPassword,
                    suffixIcon: InkWell(
                      onTap: () {
                        context
                            .read<HomeBloc>()
                            .add(TogglePasswordVisibilityEvent());
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Icon(
                          context.read<HomeBloc>().showPassword
                              ? Icons.visibility
                              : Icons.visibility_off_rounded,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterPassword,
                    //  context.read<HomeBloc>().textDirection == 'rtl' ? "أدخل كلمة المرور" : "Enter Password",
                    validator: (value) {
                      if (value!.isEmpty) {
                        return AppLocalizations.of(context)!.enterPassword;
                      } else if (value.length < 8) {
                        return AppLocalizations.of(context)!.passwordMustSix;
                        // return AppLocalizations.of(context)!
                        //     .pleaseEnterMinimumCharacter
                        //     .toString()
                        //     .replaceAll('*', '8');
                      } else if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]')
                          .hasMatch(value)) {
                        return AppLocalizations.of(context)!.passwordSpl;
                      } else {
                        return null;
                      }
                    },
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  //    textfieldContainer(
                  // size,
                  CustomTextField(
                    controller: _firstNameController,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(
                          left: size.width * 0.04, top: size.width * 0.034),
                      child: MyText(
                        text: '*',
                        textStyle: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                            fontSize: 20),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterFirstName,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return AppLocalizations.of(context)!.enterFirstName;
                      } else {
                        return null;
                      }
                    },
                  ),
                  //   context,
                  // ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),

                  CustomTextField(
                    controller: _lastNameController,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(
                          left: size.width * 0.04, top: size.width * 0.034),
                      child: MyText(
                        text: '*',
                        textStyle: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                            fontSize: 20),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterLastName,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return AppLocalizations.of(context)!.enterLastName;
                      } else {
                        return null;
                      }
                    },
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  CustomTextField(
                    keyboardType: TextInputType.emailAddress,
                    controller: _emailController,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(
                          left: size.width * 0.04, top: size.width * 0.034),
                      child: MyText(
                        text: '*',
                        textStyle: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                            fontSize: 20),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterYourEmail,
                    // context.read<HomeBloc>().textDirection == 'rtl' ? "أدخل عنوان البريد الإلكتروني" : "Enter Email Address",
                    validator: (value) {
                      if (value!.isNotEmpty &&
                          !AppValidation.emailValidate(value)) {
                        return AppLocalizations.of(context)!.enterYourEmail;
                        // context.read<HomeBloc>().textDirection == 'rtl' ? "أدخل عنوان البريد الإلكتروني" : "Enter Email Address";
                      } else if (value.isEmpty) {
                        return AppLocalizations.of(context)!.enterYourEmail;
                      } else {
                        return null;
                      }
                    },
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  CustomTextField(
                    controller: _jobTitleController,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(
                          left: size.width * 0.04, top: size.width * 0.034),
                      child: MyText(
                        text: '*',
                        textStyle: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                            fontSize: 20),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterJobTitle,
                    // context.read<HomeBloc>().textDirection == 'rtl'? "أدخل المسمى الوظيفي" : "Enter Job Title",
                    // AppLocalizations.of(context)!.organization,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return AppLocalizations.of(context)!.enterJobTitle;
                        // context.read<HomeBloc>().textDirection == 'rtl'? "أدخل المسمى الوظيفي" : "Enter Job Title";
                      } else {
                        return null;
                      }
                    },
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  CustomTextField(
                    controller: _organizationController,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(
                          left: size.width * 0.04, top: size.width * 0.034),
                      child: MyText(
                        text: '*',
                        textStyle: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                            fontSize: 20),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterOrganization,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return AppLocalizations.of(context)!.enterOrganization;
                      } else {
                        return null;
                      }
                    },
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  CustomTextField(
                    controller: _addressController,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterAddress,
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  CustomTextField(
                    controller: _cityController,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterCity,
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  CustomTextField(
                    controller: _stateController,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterState,
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  CustomTextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.number,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterPhoneNumber,
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  CustomTextField(
                    controller: _postalCodeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Colors.transparent,
                      ),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Color(0XFF303031)
                        : Color(0xFFF4F4F4),
                    hintText: AppLocalizations.of(context)!.enterPincode,
                  ),
                  SizedBox(
                    height: size.width * 0.04,
                  ),
                  Center(
                    child: Consumer<SignUpProvider>(
                        builder: (context, signUpProvider, child) {
                      return signUpProvider.isLoading
                          ? CircularProgressIndicator()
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
                              buttonName: AppLocalizations.of(context)!.signUp,
                              textSize: isTablet ? 22 : 16,
                              gradient: isFormValid
                                  ? AppColors.buttonGradientColor
                                  : AppColors.disabledGradientButton,
                              onTap: () => _submitForm(context),
                            );
                    }),
                  ),

                  SizedBox(height: 20),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "${AppLocalizations.of(context)!.alreadyHaveAccount} ",
                          //  context.read<HomeBloc>().textDirection == 'rtl' ? "هل لديك حساب بالفعل؟" : 'Already have an account? ',
                          style: TextStyle(
                            fontSize: isTablet ? 20 : 16,
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? Color(0XFFF4F4F4)
                                    : Color(0XFF303031),
                            fontFamily: "Omnes",
                            // decoration: TextDecoration.underline,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => LoginScreen()));
                          },
                          child: Text(
                            AppLocalizations.of(context)!.signIn,
                            style: TextStyle(
                                fontSize: isTablet ? 20 : 16,
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Color(0XFF1199A8)
                                    : Color(0XFF196167),
                                fontWeight: FontWeight.bold
                                // decoration: TextDecoration.underline,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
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
