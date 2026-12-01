import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_divider.dart';
import 'package:edpapp/core/utils/custom_text.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/localization.dart';
import '../../../../common/common.dart';
import '../../../../l10n/app_localizations.dart';

class ChooseLanguagePage extends StatelessWidget {
  static const String routeName = '/chooseLanguagePage';
  const ChooseLanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return chooseLanguage(size, context);
  }
}

Widget chooseLanguage(Size size, BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  bool isTablet = size.width >= 768;
  return BlocProvider(
    create: (context) => HomeBloc()..add(GetDirectionEvent()),
    child: BlocListener<HomeBloc, HomeState>(
      listener: (context, state) async {},
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return PopScope(
            canPop: false,
            child: Directionality(
              textDirection: context.read<HomeBloc>().textDirection == 'rtl'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient:
                            Theme.of(context).brightness == Brightness.light
                                ? AppColors.lightThemeBackground
                                : null),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient:
                                Theme.of(context).brightness == Brightness.light
                                    ? AppColors.lightThemeBackground
                                    : null),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                MyText(
                                  text: AppLocalizations.of(context)!
                                      .selectLanguage,
                                  textStyle: AppTextStyle.semiStyle(
                                    size: isTablet
                                        ? 24
                                        : AppConstants().headerSize,
                                  ),
                                ),
                                SizedBox(
                                  width: size.width * 0.05,
                                ),
                                InkWell(
                                    onTap: () {
                                      print(context
                                          .read<HomeBloc>()
                                          .textDirection);
                                      Navigator.pop(
                                          context,
                                          context
                                              .read<HomeBloc>()
                                              .textDirection);
                                    },
                                    child: Icon(
                                      Icons.clear,
                                      size: size.width * 0.05,
                                      color: Theme.of(context).primaryColorDark,
                                    )),
                              ],
                            ),
                            SizedBox(height: size.width * 0.02),
                            CustomDivider(),
                            SizedBox(height: size.width * 0.03),
                            SizedBox(
                              height: size.height * 0.85,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  LanguageSelector(),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    )),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class LanguageSelector extends StatefulWidget {
  const LanguageSelector({super.key});

  @override
  _LanguageSelectorState createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector> {
  String? _temporarySelectedLanguage;

  @override
  void initState() {
    super.initState();
    _temporarySelectedLanguage = context.read<HomeBloc>().selectedLanguage;
  }

  void _saveLanguage() {
    if (_temporarySelectedLanguage != null) {
      // Update selected language in HomeBloc
      context.read<HomeBloc>().selectedLanguage = _temporarySelectedLanguage!;

      // Update text direction based on selected language
      if (_temporarySelectedLanguage == 'ar') {
        context.read<HomeBloc>().textDirection = 'rtl';
      } else {
        context.read<HomeBloc>().textDirection = 'ltr';
      }

      // Trigger localization updates
      context.read<LocalizationBloc>().add(
            LocalizationInitialEvent(
              isDark: Theme.of(context).brightness == Brightness.dark,
              locale: Locale(_temporarySelectedLanguage!),
            ),
          );

      // Notify HomeBloc of updates
      context.read<HomeBloc>().add(UpdateEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    bool isTablet = size.width >= 768;
    return Column(
      mainAxisSize: MainAxisSize.min, // Adjusts bottom sheet size to content
      children: [
        RadioListTile(
          value: 'en',
          groupValue: context.read<HomeBloc>().selectedLanguage,
          contentPadding: EdgeInsets.zero,
          dense: true,
          activeColor: Theme.of(context).primaryColor,
          controlAffinity: ListTileControlAffinity.trailing,
          onChanged: (value) {
            context.read<HomeBloc>().selectedLanguage = value.toString();
            setState(() {
              _temporarySelectedLanguage = value.toString();
            });
          },
          title: MyText(
            text: 'English',
            maxLines: 1,
            textStyle: AppTextStyle.semiStyle(
              size: isTablet ? 20 : AppConstants().headerSize,
            ),
          ),
        ),
        RadioListTile(
          value: 'ar',
          groupValue: context.read<HomeBloc>().selectedLanguage,
          contentPadding: EdgeInsets.zero,
          dense: true,
          activeColor: Theme.of(context).primaryColor,
          controlAffinity: ListTileControlAffinity.trailing,
          onChanged: (value) {
            context.read<HomeBloc>().selectedLanguage = value.toString();
            setState(() {
              _temporarySelectedLanguage = value.toString();
            });
          },
          title: MyText(
            text: 'عربي',
            maxLines: 2,
            textStyle: AppTextStyle.semiStyle(
              size: isTablet ? 20 : AppConstants().headerSize,
            ),
          ),
        ),
        SizedBox(height: 16),
        CustomButton(
            width: isTablet ? 500 : 330,
            height: isTablet ? 60 : 50,
            buttonName: 'Save',
            gradient: AppColors.buttonGradientColor,
            onTap: () {
              _saveLanguage();
              Navigator.pop(context, context.read<HomeBloc>().textDirection);
            }
            // : null,
            ),
      ],
    );
  }
}
