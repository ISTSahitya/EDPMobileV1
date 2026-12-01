import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/common/app_images.dart';
import 'package:edpapp/common/app_text_styles.dart';
import 'package:edpapp/common/app_validators.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_loader.dart';
import 'package:edpapp/core/utils/custom_text.dart';
import 'package:edpapp/core/utils/custom_textfield.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:edpapp/features/home/presentation/widgets/signin_widgets.dart';
import 'package:edpapp/forget_password/repository/forget_password_repository.dart';
import 'package:edpapp/forget_password/provider/forget_password_provider.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:edpapp/signIn/view/signIn_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
bool isButtonEnabled = false;
  @override
    @override
  void initState() {
    super.initState();
    emailController.addListener(_updateButtonState);
  }

  void _updateButtonState() {
    setState(() {
      isButtonEnabled = emailController.text.isNotEmpty;
    });
  }

  @override
  void dispose() {
    emailController.removeListener(_updateButtonState);
    emailController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
        final size = MediaQuery.sizeOf(context);
             bool isTablet = size.width >= 768;
    return Scaffold(
      backgroundColor: Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? Color(0XFF121213)
                                            : Color(0xFFFDFEFE),
      appBar: AppBar(
            centerTitle: true,
            backgroundColor: Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? Color(0XFF121213)
                                            : Color(0xFFFDFEFE),
            title:Text(AppLocalizations.of(context)!.forgotPassword1,
              // context.read<HomeBloc>().textDirection == 'rtl' ? 'هل نسيت كلمة السر' : 'Forgot Password',
              style: TextStyle(fontSize: 18,color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      :  AppColors.black,fontWeight: FontWeight.bold),),
          ),
      body: Consumer<ForgotPassProvider>(
        builder: (context, userProvider, _) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  height: size.height * 0.03,
                ),
                // TextField(
                //   controller: emailController,
                //   decoration: InputDecoration(
                //     labelText: 'Email',
                //     border: OutlineInputBorder(),
                //   ),
                //   keyboardType: TextInputType.emailAddress,
                // ),
                Image.asset(AppImages.forgot,
                height: size.height * 0.1,
                width: size.width * 0.5,
                ),
                 SizedBox(
                  height: size.height * 0.02,
                ),
                 MyText(
          text: AppLocalizations.of(context)!.forgotText,
          textAlign: TextAlign.center,
          textStyle: TextStyle(
            fontFamily: 'omnes',
            color: Theme.of(context).brightness == Brightness.dark
                      ? Color(0XFFE8EBED)
                      :  Color(0XFF000000).withOpacity(0.8),
          )),
               SizedBox(
                  height: size.height * 0.02,
                ),
                CustomTextField(
                  
          keyboardType: TextInputType.emailAddress,
          controller: emailController,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: Colors.transparent,
            ),
          ),
          filled: true,
          fillColor:Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? Color(0XFF303031)
                                            : Color(0xFFF4F4F4) ,
          hintText: AppLocalizations.of(context)!.enterYourEmailId,
          validator: (value) {
            if (value!.isNotEmpty && !AppValidation.emailValidate(value)) {
              return AppLocalizations.of(context)!.pleaseEnterValidEmailID;
            } else if (value.isEmpty) {
              return AppLocalizations.of(context)!.pleaseEnterEmail;
            } else {
              return null;
            }
          },
        ),
         SizedBox(
                  height: size.height * 0.03,
                ),
                 userProvider.isLoading
                      ? Loader()
                      :
                      InkWell(
                  onTap: () async {
                          final email = emailController.text.trim();
                          if (email.isNotEmpty) {
                            await userProvider.forgotPassword(email);

                            if (userProvider.status == "success") {
                              _showSuccessDialog(context);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text('Error: ${userProvider.forgetPasswordResponseMessage}',style: TextStyle(fontFamily: 'omnes',fontWeight: FontWeight.bold),)),
                              );
                            }
                          } else {
                            isButtonEnabled ? 
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: ${userProvider.forgetPasswordResponseMessage}')),
                              ):ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(AppLocalizations.of(context)!.pleaseEnterValidEmail)
                                  // context.read<HomeBloc>().textDirection == 'rtl' ? "الرجاء إدخال بريد إلكتروني صالح" : "Please enter a valid email")
                                  ),
                              );
                          }
                        },
                  child: CustomButton(
                   width: double.infinity,
                   height: 50,
                   buttonName: AppLocalizations.of(context)!.submit,
                   textSize: 14,
                   buttonColor: isButtonEnabled ? null : Theme.of(context).focusColor,
                    ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               SizedBox(
                  height: size.height * 0.02,
                ),
              Image.asset(AppImages.forgotMail,
                height: size.height * 0.1,
                width: size.width * 0.4,
                ),
                 SizedBox(
                  height: size.height * 0.02,
                ),
             
              Text(
                AppLocalizations.of(context)!.forgotPasswordContent,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(
                  height: size.height * 0.02,
                ),
              Text(
                AppLocalizations.of(context)!.forgotPasswordContent1,
                style: TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
             SizedBox(
                  height: size.height * 0.02,
                ),
               InkWell(
                onTap: () {
                                            Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) =>LoginScreen()),
                    (Route<dynamic> route) => false,);
                  // Navigator.of(context).pop(); // Close the dialog
                },
                 child: CustomButton(
                     width: 200,
                     height: 40,
                     buttonName:context.read<HomeBloc>().textDirection == 'rtl' ? "نعم" : "OK",
                     textSize: 14,
                    //  AppLocalizations.of(context)!.submit,
                     buttonColor:Theme.of(context).primaryColor,
                      ),  
               ),
            ],
          ),
        );
      },
    );
  }
}
