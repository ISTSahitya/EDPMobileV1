import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/common/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/home_bloc.dart';

class TermsConditions extends StatelessWidget {
  static const String routeName = '/terms';

  const TermsConditions({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider(
      create: (context) => HomeBloc()..add(GetDirectionEvent()),
      child: BlocListener<HomeBloc, HomeState>(
        listener: (context, state) {},
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            return PopScope(
              canPop: true,
              child: Directionality(
                textDirection: context.read<HomeBloc>().textDirection == 'rtl'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Scaffold(
                  appBar: AppBar(
                    centerTitle: true,
                    // backgroundColor: Colors.red,
                    title: Text(
                      AppLocalizations.of(context)!.terms,
                      style: TextStyle(
                          fontSize: 18,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : AppColors.black,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  body: Container(
                    padding: EdgeInsets.fromLTRB(size.width * 0.04,
                        size.width * 0.04, size.width * 0.04, 5),
                    height: size.height,
                    width: size.width,
                    decoration: BoxDecoration(
                      gradient: Theme.of(context).brightness == Brightness.light
                          ? AppColors.lightThemeBackground
                          : null,
                      image: Theme.of(context).brightness == Brightness.light
                          ? DecorationImage(
                              image: AssetImage(AppImages.backgroundProfile),
                              fit: BoxFit.fill)
                          : null,
                    ),
                    child: SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? Colors.white
                                  : Colors.grey[900],
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Colors.grey[300]!
                                    : Colors.grey[700]!,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Terms & Conditions:",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "By accessing this website, User will be deemed to have accepted all the terms and conditions mentioned below. These terms are governed by and interpreted in line with EAD rules and regulations and at all times in compliance with the applicable laws of the UAE. The Terms & Conditions relating to use of this website are divided into a number of sections: 'Terms of Use,' 'Privacy Policy,' 'Cookies,' and 'Copyright.' Together, these sections form the 'Terms & Conditions.' The Terms & Conditions, as amended unilaterally by the Environment Agency – Abu Dhabi from time to time, set out the basis on which you may use this website.",
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: Colors.grey[700],
                              ),
                            ),
                            SizedBox(height: 16),
                            Text(
                              "1. In using this website, you are deemed to have read and agreed to the following Terms & Conditions:",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "The following terminology applies to these Terms & Conditions: 'User,' 'You' and 'Your' refers to you, the person accessing this website and accepting the EAD's Terms & Conditions. 'EAD,' 'Ourselves,' 'We,' and 'Us,' refers to the Environment Agency – Abu Dhabi ('EAD'). All terms refer to accessing this website granted to the User by Us in the most appropriate manner, in accordance with and subject to prevailing laws of the United Arab Emirates and the Emirate of Abu Dhabi. Any use of the above terminology or other words in the singular, plural, capitalization and/or he/she or they, are taken as interchangeable and therefore as referring to the same.",
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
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
}
