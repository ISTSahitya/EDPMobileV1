import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:edpapp/common/api_constants.dart';
import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/features/home/presentation/pages/home_page.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:dio/dio.dart';

class PkceHelper {
  static String _base64UrlEncode(List<int> bytes) {
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  static String generateCodeVerifier([int length = 128]) {
    final rand = Random.secure();
    final codeVerifier = List<int>.generate(length, (_) => rand.nextInt(256));
    return _base64UrlEncode(codeVerifier);
  }

  static String generateCodeChallenge(String codeVerifier) {
    final challengeBytes = sha256.convert(utf8.encode(codeVerifier)).bytes;
    return _base64UrlEncode(challengeBytes);
  }
}

class MicrosoftWidget extends StatefulWidget {
  @override
  State<MicrosoftWidget> createState() => _MicrosoftWidgetState();
}

class _MicrosoftWidgetState extends State<MicrosoftWidget> {
  
  late String codeVerifier;

  void _startLogin() {
    codeVerifier = PkceHelper.generateCodeVerifier();
    final codeChallenge = PkceHelper.generateCodeChallenge(codeVerifier);

    final authUrl =
        'https://login.microsoftonline.com/${ApiConstants.tenantId}/oauth2/v2.0/authorize'
        '?client_id=${ApiConstants.clientId}'
        '&response_type=code'
        '&redirect_uri=${ApiConstants.redirectUri}'
        '&response_mode=query'
        '&scope=${{ApiConstants.scopes}.join('%20')}'
        '&code_challenge=$codeChallenge'
        '&code_challenge_method=S256'
        '&prompt=select_account';

    final webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (NavigationRequest request) {
          print("Level 1 : ${request.url}");
          if (request.url.contains('code=')) {
            final uri = Uri.parse(request.url);
            final code = uri.queryParameters['code'];
            print("Level 2 : ${request.url}");
            if (code != null) {
              Navigator.pop(context); // close WebView
              _exchangeCodeForToken(code);
            }
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(authUrl));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text("Microsoft Login")),
          body: WebViewWidget(controller: webViewController),
        ),
      ),
    );
  }

  Future<void> sendTokenToBackend(
      String accessToken, BuildContext context) async {
    final dio = Dio();

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(color: Theme.of(context).primaryColor),
            SizedBox(width: 20),
            Expanded(
              child: Text("Signing in, please wait...",
                  style: TextStyle(fontSize: 15, fontFamily: "Omnes")),
            ),
          ],
        ),
      ),
    );

    try {
      // 🟢 Step 1: Microsoft Graph API call
      final response = await dio.get(
        // 'https://graph.microsoft.com/v1.0/users/padmaja.vadde@ispatialtec.com',
        'https://graph.microsoft.com/v1.0/me',
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
          },
        ),
      );

      print("GET RESPONSE : ${response.data}");

      // ✅ Proceed only if statusCode == 200
      if (response.statusCode == 200) {
        final user = response.data;

        // 🧩 Step 2: Build request body
        final requestBody = {
          'Email': user['userPrincipalName'] ?? '',
          'Username': user['userPrincipalName'] ?? '',
          'DisplayName': user['displayName'] ?? '',
          'ADUserId': user['id'],
        };

        // 🟢 Step 3: Send POST to your backend
        final backendResponse = await dio.post(
          ApiConstants.ADLOGIN,
          data: requestBody,
        );

        Navigator.pop(context); // dismiss loading dialog

        if (backendResponse.statusCode == 200) {
          final data = backendResponse.data;
          print("Level sts : ${data}");
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_name', data['username'] ?? '');
          await prefs.setString(
              'user_access_token', data['jwtToken']['token'].toString());
          await prefs.setString(
              'adToken', data['jwtToken']['token'].toString());
          await prefs.setInt('userId', data['userId'] ?? 0);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.signInSuccess),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => HomePage()),
            (Route<dynamic> route) => false,
          );
        } else {
          _showErrorDialog(context, 'Unable to login please try again');
          // _showErrorDialog(context, "Backend login failed with status: ${backendResponse.statusCode}");
        }
      } else {
        Navigator.pop(context); // dismiss loading
        _showErrorDialog(context, 'Unable to login please try again');
        // _showErrorDialog(context, "Graph API failed with status: ${response.statusCode}");
      }
    } catch (e) {
      Navigator.pop(context); // dismiss loading
      print('Error sending token to backend: $e');
      // _showErrorDialog(context, e.toString());
      _showErrorDialog(context, 'Unable to login please try again');
    }
  }

  void _showErrorDialog(BuildContext context, [String? message]) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Login Failed",
            style: TextStyle(fontSize: 17, fontFamily: "Omnes")),
        content: Text(
          message ?? "Network issue.\nPlease try again.",
          style: TextStyle(fontSize: 15, fontFamily: "Omnes"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK",
                style: TextStyle(
                    fontSize: 14,
                    fontFamily: "Omnes",
                    color: AppColors.black,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  ///FIRST RUNNING FUNCTION
  Future<void> _exchangeCodeForToken(String code) async {
    final dio = Dio();
    print("Excange Level 1 : $code");
    final tokenUrl =
        'https://login.microsoftonline.com/${ApiConstants.tenantId}/oauth2/v2.0/token';

    try {
      final response = await dio.post(
        tokenUrl,
        data: {
          'client_id': {ApiConstants.clientId},
          'scope': {ApiConstants.scopes}.join(' '),
          'code': code,
          // 'client_secret': clientSecret,
          'redirect_uri':ApiConstants.redirectUri,
          'grant_type': 'authorization_code',
          'code_verifier': codeVerifier,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );

      final accessToken = response.data['access_token'];
      final idToken = response.data['id_token'];
      final refreshToken = response.data['refresh_token'];

      await sendTokenToBackend(accessToken, context);
      print("RESPONSE=> : ${response.data}");
      print("ACCESS TOKEN : $accessToken");
      print("ID TOKEN : $idToken");
      print("REFRESH TOKEN : $refreshToken");
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Token exchange failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    bool isTablet = size.width >= 768;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context)!
                  .signIn
                  .replaceAll("Sign In", "Sign in with"),
              style:
                  TextStyle(fontSize: isTablet ? 18 : 14, fontFamily: "Omnes"),
            ),
            SizedBox(width: 10),
            InkWell(
              onTap: _startLogin,
              child: Text(
                "Active Directory Login",
                style: TextStyle(
                  fontSize: isTablet ? 18 : 14,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Color(0XFF1199A8)
                      : Color(0XFF196162),
                  fontWeight: FontWeight.bold,
                  fontFamily: "Omnes",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
