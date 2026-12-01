class ApiConstants {
//BASE
  // static const String API_BASE_URL = 'https://devedp.ead.ae/EDPWebAPI/api';
    static const String API_BASE_URL = 'https://edp.ead.ae/EDPWebAPI/api';
//ONE
  static const String USER_REGISTER = '$API_BASE_URL/User/registerUser';
//TWO
  static const String USER_LOGIN = '$API_BASE_URL/Auth/db-login';
//THREE
  static const String CHANGE_PASSWORD = '$API_BASE_URL/Auth/change-password';
//FOUR
  static const String FORGOT_PASSWORD = '$API_BASE_URL/Auth/forgot-password';
//FIVE
  static const String GET_APPLICATION_THEMES = '$API_BASE_URL/domainConfig/ApplicationThemes';
//SIX
  static const String USER_PROFILE = '$API_BASE_URL/User';

//SITE URL

  static const String GETIMAGE = '$API_BASE_URL/DomainConfig/GetImage';

  // static const String SITE_URL = 'https://devedp.ead.ae';
  static const String SITE_URL = 'https://edp.ead.ae';
  
  static const String PRIVACY_POLICY = '$SITE_URL/edpweb/PrivacyPolicyNativeApp';

  static const String TERMS = '$SITE_URL/edpweb/TermsConditionNativeApp';

  static const String COPYRIGHTS = '$SITE_URL/edpweb/CopyrightsNativeApp';
  // static const String COPYRIGHTS = 'https://edp.ead.ae/edpweb/CopyrightsNativeApp';


//----------------------------------- MICROSOFT LOGIN CREDENTIALS -----------------------------------//

  static const String ADLOGIN = '$API_BASE_URL/auth/ad-login';
//MAIN

  static const String clientId = 'YOUR_CLIENT_ID';
  static const String tenantId = 'YOUR_TENANT_ID';
  static const String redirectUri = 'https://edp.ead.ae/edpweb';
  static const String clientSecret = 'YOUR_CLIENT_SECRET';
  static const String scretId = 'YOUR_SECRET_ID';

//web app
  // static const String clientId = 'YOUR_WEB_CLIENT_ID';
  // static const String tenantId = 'YOUR_WEB_TENANT_ID';
  // static const String redirectUri = 'https://devedp.ead.ae/edpweb';
  // static const String clientSecret = 'YOUR_WEB_CLIENT_SECRET';
  // static const String scretId = 'YOUR_WEB_SECRET_ID';


//IST account
  // static const String clientId = 'YOUR_IST_CLIENT_ID';
  // static const String tenantId = 'YOUR_IST_TENANT_ID';
  // static const String redirectUri = 'https://devedp.ead.ae/edpweb';
  // // static const String redirectUri = 'https://edp.ead.ae/edpweb';
  // static const String clientSecret = 'YOUR_IST_CLIENT_SECRET';
  // static const String scretId = 'YOUR_IST_SECRET_ID';

  
  static const String scopes = 'openid profile email';


  static const bool showText = false;

  // static const List<String> scopes = ['openid', 'profile', 'email', 'offline_access','User.Read'];

}
