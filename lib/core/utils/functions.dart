import 'package:url_launcher/url_launcher.dart';


// launchUrl
openUrl(String url) async {
  if (await launchUrl(Uri.parse(url))) {
    await launchUrl(Uri.parse(url));
  } else {
    throw 'Could not launch $url';
  }
}
