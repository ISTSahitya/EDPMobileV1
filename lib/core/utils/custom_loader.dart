import 'package:flutter/material.dart';


// final navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class CustomLoader {
  static Future loader() async {
    return showDialog<dynamic>(
        context: navigatorKey.currentContext!,
        barrierColor: Colors.white.withOpacity(0.8),
        barrierDismissible: true,
        builder: (BuildContext context) {
          return const AlertDialog(
            elevation: 0.0,
            backgroundColor: Colors.transparent,
            titlePadding: EdgeInsets.zero,
            contentPadding: EdgeInsets.zero,
            content: Loader(),
          );
        });
  }

  static void dismiss() {
    if (navigatorKey.currentContext != null) {
      Navigator.of(navigatorKey.currentContext!, rootNavigator: true).pop();
    }
  }
}

class Loader extends StatefulWidget {
  final Color? color;
  const Loader({super.key, this.color});
  @override
  State<Loader> createState() => _LoaderState();
}

class _LoaderState extends State<Loader> with TickerProviderStateMixin {
  @override
  initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
        child: CircularProgressIndicator(
            color: widget.color ?? Theme.of(context).primaryColor));
  }
}
