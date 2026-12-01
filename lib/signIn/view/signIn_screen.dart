import 'package:edpapp/common/app_images.dart';
import 'package:edpapp/core/utils/custom_background.dart';
import 'package:edpapp/features/home/presentation/widgets/signin_widgets.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
        final size = MediaQuery.sizeOf(context);
            bool isTablet = size.width >= 768;
    return Scaffold(
      body: SizedBox(
        height: size.height,
        width: size.width,
        child: Container(
             height: 369,
             decoration: BoxDecoration(
               image: DecorationImage(
                alignment: Alignment.topCenter,
                 image: AssetImage(AppImages.signinBackground),
                 fit: BoxFit.fitWidth,
               ),
             ),
             child:  Stack(
         children: [
           // Top background image
          
           // // Logo
           Positioned(
             bottom: 0,
             left: 0,
             right: 0,
             child: Container(
               child: CustomBackground(
                height: isTablet ? size.height * 0.65 : size.height * 0.65,
                 child: SingleChildScrollView(child: SignInWidget(size: size, currentContext: context))),
             ),
           ),
         ],
                      ),
           ),
      ),
    );
  }
}