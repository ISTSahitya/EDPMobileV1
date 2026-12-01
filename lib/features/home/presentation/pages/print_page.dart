import 'package:edpapp/common/common.dart';
import 'package:edpapp/features/home/application/home_bloc.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CopyRightsPage extends StatelessWidget {
  static const String routeName = '/copyrights';
  const CopyRightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return printPageBuilder(context, size);
  }

  Widget printPageBuilder(BuildContext context, Size size) {
    return BlocProvider(
      create: (context) => HomeBloc()
        ..add(GetDirectionEvent())
        ..add(ContributionEvent()),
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
                    appBar: AppBar(
                      centerTitle: true,
                      // backgroundColor: Colors.red,
                      title: Text(
                        AppLocalizations.of(context)!.copyrights,
                        style: TextStyle(
                            fontSize: 18,
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : AppColors.black,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    resizeToAvoidBottomInset: true,
                    body: Container(
                      height: size.height,
                      width: size.width,
                      padding: EdgeInsets.fromLTRB(
                          size.width * 0.04, 0, size.width * 0.04, 0),
                      child: SingleChildScrollView(
                        child: Container(
                            height: size.height,
                            width: size.width,
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness ==
                                      Brightness.light
                                  ? Colors.white
                                  : Colors.grey[900],
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(
                                color: Theme.of(context).brightness ==
                                        Brightness.light
                                    ? Colors.grey[300]!
                                    : Colors.grey[700]!,
                              ),
                            ),
                            child: Center(child: Text("Copy Rights"))),
                      ),
                    )),
              ),
            );
          },
        ),
      ),
    );
  }
}
