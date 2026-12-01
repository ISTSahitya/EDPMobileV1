import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @land1.
  ///
  /// In en, this message translates to:
  /// **'Promote Transparency\n with Open Access'**
  String get land1;

  /// No description provided for @land1Desc.
  ///
  /// In en, this message translates to:
  /// **'Gain open access to public data for\n greater transparency and informed\n decision-making.'**
  String get land1Desc;

  /// No description provided for @land2.
  ///
  /// In en, this message translates to:
  /// **'Real-time Data\nInsights'**
  String get land2;

  /// No description provided for @land2Desc.
  ///
  /// In en, this message translates to:
  /// **'Receive live updates and real-time\n analytics from sensors for instant\n insights.'**
  String get land2Desc;

  /// No description provided for @land3.
  ///
  /// In en, this message translates to:
  /// **'Data-Driven\nForecasting'**
  String get land3;

  /// No description provided for @land3Desc.
  ///
  /// In en, this message translates to:
  /// **'Analyze trends and get forecasts for\n smarter planning and risk\n management.'**
  String get land3Desc;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profileUpdate.
  ///
  /// In en, this message translates to:
  /// **'Profile Update Successful!'**
  String get profileUpdate;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @env.
  ///
  /// In en, this message translates to:
  /// **'Environmental Insights'**
  String get env;

  /// No description provided for @fora.
  ///
  /// In en, this message translates to:
  /// **'for a'**
  String get fora;

  /// No description provided for @future.
  ///
  /// In en, this message translates to:
  /// **'Sustainable Future'**
  String get future;

  /// No description provided for @your.
  ///
  /// In en, this message translates to:
  /// **'Your Gateway to Environmental Insights'**
  String get your;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @getStart.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStart;

  /// No description provided for @applicationName.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get applicationName;

  /// No description provided for @exploreApp.
  ///
  /// In en, this message translates to:
  /// **'Explore Our Applications'**
  String get exploreApp;

  /// No description provided for @exploreDesc.
  ///
  /// In en, this message translates to:
  /// **'Access advanced tools to monitor, analyze, and forecast environmental trends in real-time'**
  String get exploreDesc;

  /// No description provided for @cataloguesEnv.
  ///
  /// In en, this message translates to:
  /// **'Catalogues'**
  String get cataloguesEnv;

  /// No description provided for @catalogueDes.
  ///
  /// In en, this message translates to:
  /// **'Browse an extensive collection of datasets and resources to support your environmental research.'**
  String get catalogueDes;

  /// No description provided for @catalogue.
  ///
  /// In en, this message translates to:
  /// **'Catalogue'**
  String get catalogue;

  /// No description provided for @lightmode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightmode;

  /// No description provided for @forgotText.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we’ll send you a link\n to reset your password'**
  String get forgotText;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @exploreAll.
  ///
  /// In en, this message translates to:
  /// **'Explore All'**
  String get exploreAll;

  /// No description provided for @viaCall.
  ///
  /// In en, this message translates to:
  /// **'Via Call'**
  String get viaCall;

  /// No description provided for @viaEmail.
  ///
  /// In en, this message translates to:
  /// **'Via Email'**
  String get viaEmail;

  /// No description provided for @rateUs.
  ///
  /// In en, this message translates to:
  /// **'Rate Us'**
  String get rateUs;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Reach Us Out'**
  String get contact;

  /// No description provided for @contactDesc.
  ///
  /// In en, this message translates to:
  /// **'We are here for you, contact us for inquiries and support'**
  String get contactDesc;

  /// No description provided for @callUs.
  ///
  /// In en, this message translates to:
  /// **'Call Us'**
  String get callUs;

  /// No description provided for @emailUs.
  ///
  /// In en, this message translates to:
  /// **'Email Us'**
  String get emailUs;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Policy'**
  String get privacyPolicy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get terms;

  /// No description provided for @copyrights.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get copyrights;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get sendFeedback;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @contatUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contatUs;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get selectLanguage;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @excellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get excellent;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @poor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get poor;

  /// No description provided for @bad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get bad;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter Your Name'**
  String get enterYourName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter Email Address'**
  String get enterYourEmail;

  /// No description provided for @enterYourEmailId.
  ///
  /// In en, this message translates to:
  /// **'Enter your Email Id'**
  String get enterYourEmailId;

  /// No description provided for @enterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter Address'**
  String get enterAddress;

  /// No description provided for @enterJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Job Title'**
  String get enterJobTitle;

  /// No description provided for @pleaseShareThoughts.
  ///
  /// In en, this message translates to:
  /// **'Please share your thoughts to improve'**
  String get pleaseShareThoughts;

  /// No description provided for @shareYourThoughts.
  ///
  /// In en, this message translates to:
  /// **'Share Your Thoughts Here'**
  String get shareYourThoughts;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @ourVision.
  ///
  /// In en, this message translates to:
  /// **'Our Vision'**
  String get ourVision;

  /// No description provided for @ourMission.
  ///
  /// In en, this message translates to:
  /// **'Our Mission'**
  String get ourMission;

  /// No description provided for @ourValues.
  ///
  /// In en, this message translates to:
  /// **'Our Values'**
  String get ourValues;

  /// No description provided for @aboutHeading.
  ///
  /// In en, this message translates to:
  /// **'Safeguarding Abu Dhabi\'s natural resources for a sustainable future.'**
  String get aboutHeading;

  /// No description provided for @aboutContent.
  ///
  /// In en, this message translates to:
  /// **'EAD regulates and enforces Abu Dhabi\'s environmental laws to protect biodiversity and preserve the quality of life for a sustainable future.\\nStarting as a small group of pioneering ecologists in 1996 working in the harsh desert environment, we have grown – breaking down barriers and pushing the limits of science and conservation.\\nWe are now the largest environmental regulator in the Middle East, continuing the strong legacy of the late Sheikh Zayed bin Sultan Al Nahyan by exemplifying his values of conservation.\\nOur proudest achievements include setting up the Sheikh Zayed Protected Areas Network, recording 100 unknown invertebrate species and leading the region in banning gargour fishing nets – while our mandate is focused on regulation and direction of policy with transparency.\\nBut our work doesn’t stop there. It’s as much about the future as it is about the past.'**
  String get aboutContent;

  /// No description provided for @ourVisionContent.
  ///
  /// In en, this message translates to:
  /// **'A sustainable, well-protected and healthy environment that enhances quality of life.'**
  String get ourVisionContent;

  /// No description provided for @ourMissionContent.
  ///
  /// In en, this message translates to:
  /// **'To protect the environment and promote sustainability, through innovative environmental management, and impact-oriented policies and regulations, in collaboration with our partners and the broader community.'**
  String get ourMissionContent;

  /// No description provided for @ourValuesContent.
  ///
  /// In en, this message translates to:
  /// **'Partnership & Teamwork\\nInitiative with Innovation\\nExcellence\\nResults-Oriented\\nResilience\\nOwnership & Accountability'**
  String get ourValuesContent;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @openingHours.
  ///
  /// In en, this message translates to:
  /// **'Opening Hours'**
  String get openingHours;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @abuDhabi.
  ///
  /// In en, this message translates to:
  /// **'Abu Dhabi'**
  String get abuDhabi;

  /// No description provided for @officeAddress.
  ///
  /// In en, this message translates to:
  /// **'Headquarters Al Mamoura building (A), Building (62) Al Mamoura St, Al Nahyan, Abu Dhabi, United Arab Emirate, Postal Code:22221, P.O Box: 45553'**
  String get officeAddress;

  /// No description provided for @officeOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'7:30 AM to 3:30 PM | Monday-Friday'**
  String get officeOpeningHours;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @pleaseSignInToAccount.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to your account'**
  String get pleaseSignInToAccount;

  /// No description provided for @enterUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter Username'**
  String get enterUsername;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter Password'**
  String get enterPassword;

  /// No description provided for @entervalidpassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid password'**
  String get entervalidpassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @pleaseEnterYourCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password.'**
  String get pleaseEnterYourCurrentPassword;

  /// No description provided for @passwordMustSix.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters long, include a special character'**
  String get passwordMustSix;

  /// No description provided for @passwordSpl.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one special character'**
  String get passwordSpl;

  /// No description provided for @passwordNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordNotMatch;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get pleaseConfirmPassword;

  /// No description provided for @cannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'can not be Empty'**
  String get cannotBeEmpty;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @job.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get job;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLink;

  /// No description provided for @copyLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'App link copied to clipboard!'**
  String get copyLinkCopied;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @forgotPassword1.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword1;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signInSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sign-in successful!'**
  String get signInSuccess;

  /// No description provided for @signUpSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sign-up successful!'**
  String get signUpSuccess;

  /// No description provided for @signUpfailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-up failed. Please try again.'**
  String get signUpfailed;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already Have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @passwordChangeSuccess.
  ///
  /// In en, this message translates to:
  /// **'New Password Changed\nSuccessfully'**
  String get passwordChangeSuccess;

  /// No description provided for @passwordIncorect.
  ///
  /// In en, this message translates to:
  /// **'Current Password is Incorrect'**
  String get passwordIncorect;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @forgotPasswordContent.
  ///
  /// In en, this message translates to:
  /// **'Password Reset E-mail\n has been Sent'**
  String get forgotPasswordContent;

  /// No description provided for @forgotPasswordContent1.
  ///
  /// In en, this message translates to:
  /// **'A password reset email has been sent\n to your email address'**
  String get forgotPasswordContent1;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @pleaseEnterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Please Enter a New Password'**
  String get pleaseEnterNewPassword;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter New Password'**
  String get enterNewPassword;

  /// No description provided for @enterConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter Confirm Password'**
  String get enterConfirmPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @pleaseCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Please create your account'**
  String get pleaseCreateAccount;

  /// No description provided for @enterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter First Name'**
  String get enterFirstName;

  /// No description provided for @enterLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter Last Name'**
  String get enterLastName;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @enterRole.
  ///
  /// In en, this message translates to:
  /// **'Enter Role'**
  String get enterRole;

  /// No description provided for @number.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get number;

  /// No description provided for @organization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organization;

  /// No description provided for @enterOrganization.
  ///
  /// In en, this message translates to:
  /// **'Enter Organization'**
  String get enterOrganization;

  /// No description provided for @selectItem.
  ///
  /// In en, this message translates to:
  /// **'Select item'**
  String get selectItem;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get update;

  /// No description provided for @updateProfile.
  ///
  /// In en, this message translates to:
  /// **'Update Profile'**
  String get updateProfile;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @myInfo.
  ///
  /// In en, this message translates to:
  /// **'My Info'**
  String get myInfo;

  /// No description provided for @editInfo.
  ///
  /// In en, this message translates to:
  /// **'Edit Info'**
  String get editInfo;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'Login Required'**
  String get loginRequired;

  /// No description provided for @toAccessEditingFeature.
  ///
  /// In en, this message translates to:
  /// **'to access editing features'**
  String get toAccessEditingFeature;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create new account'**
  String get createNewAccount;

  /// No description provided for @searchHere.
  ///
  /// In en, this message translates to:
  /// **'Search here'**
  String get searchHere;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @classN.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classN;

  /// No description provided for @sno.
  ///
  /// In en, this message translates to:
  /// **'S No'**
  String get sno;

  /// No description provided for @generalInformation.
  ///
  /// In en, this message translates to:
  /// **'General Information'**
  String get generalInformation;

  /// No description provided for @baseMap.
  ///
  /// In en, this message translates to:
  /// **'Basemap'**
  String get baseMap;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please Enter Valid Email Address'**
  String get pleaseEnterValidEmail;

  /// No description provided for @pleaseEnterValidEmailID.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Email Id'**
  String get pleaseEnterValidEmailID;

  /// No description provided for @pleaseEnterValidUserName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid username'**
  String get pleaseEnterValidUserName;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please Enter Email Address'**
  String get pleaseEnterEmail;

  /// No description provided for @pleaseEnterMinimumCharacter.
  ///
  /// In en, this message translates to:
  /// **'Please enter minimum * characters'**
  String get pleaseEnterMinimumCharacter;

  /// No description provided for @pleaseEnterUserName.
  ///
  /// In en, this message translates to:
  /// **'Please enter user name'**
  String get pleaseEnterUserName;

  /// No description provided for @pleaseEnterValidMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Please Enter Valid Mobile Number'**
  String get pleaseEnterValidMobileNumber;

  /// No description provided for @enterMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Mobile Number'**
  String get enterMobileNumber;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutMessage.
  ///
  /// In en, this message translates to:
  /// **'You have been logged out successfully.'**
  String get logoutMessage;

  /// No description provided for @logoutAlert.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutAlert;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @leaderBoard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderBoard;

  /// No description provided for @contribution.
  ///
  /// In en, this message translates to:
  /// **'Contribution'**
  String get contribution;

  /// No description provided for @titleContent.
  ///
  /// In en, this message translates to:
  /// **'Environment Agency - ABU DHABI'**
  String get titleContent;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @print.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get print;

  /// No description provided for @printContent.
  ///
  /// In en, this message translates to:
  /// **'Sending a document to a printer'**
  String get printContent;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportContent.
  ///
  /// In en, this message translates to:
  /// **'Sending a document to a Export'**
  String get exportContent;

  /// No description provided for @layerList.
  ///
  /// In en, this message translates to:
  /// **'Layer List'**
  String get layerList;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @layout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layout;

  /// No description provided for @format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @pngMap.
  ///
  /// In en, this message translates to:
  /// **'PNG Map'**
  String get pngMap;

  /// No description provided for @pngMapContent.
  ///
  /// In en, this message translates to:
  /// **'Sending PNG Format'**
  String get pngMapContent;

  /// No description provided for @jpegMap.
  ///
  /// In en, this message translates to:
  /// **'JPEG Map'**
  String get jpegMap;

  /// No description provided for @jpegMapContent.
  ///
  /// In en, this message translates to:
  /// **'Sending JPEG Format'**
  String get jpegMapContent;

  /// No description provided for @manageBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Manage Bookmarks'**
  String get manageBookmarks;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audio;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @droppedPin.
  ///
  /// In en, this message translates to:
  /// **'Dropped Pin'**
  String get droppedPin;

  /// No description provided for @classD.
  ///
  /// In en, this message translates to:
  /// **'ClassD'**
  String get classD;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @poems.
  ///
  /// In en, this message translates to:
  /// **'Poems'**
  String get poems;

  /// No description provided for @stories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get stories;

  /// No description provided for @classification.
  ///
  /// In en, this message translates to:
  /// **'Classification'**
  String get classification;

  /// No description provided for @municipilaty.
  ///
  /// In en, this message translates to:
  /// **'Municipilaty'**
  String get municipilaty;

  /// No description provided for @emirates.
  ///
  /// In en, this message translates to:
  /// **'Emirates'**
  String get emirates;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @enterCity.
  ///
  /// In en, this message translates to:
  /// **'Enter City'**
  String get enterCity;

  /// No description provided for @enterState.
  ///
  /// In en, this message translates to:
  /// **'Enter State'**
  String get enterState;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Phone Number'**
  String get enterPhoneNumber;

  /// No description provided for @enterPincode.
  ///
  /// In en, this message translates to:
  /// **'Enter Pincode'**
  String get enterPincode;

  /// No description provided for @descimalDegrees.
  ///
  /// In en, this message translates to:
  /// **'Decimal Degrees'**
  String get descimalDegrees;

  /// No description provided for @degreesMinSeconds.
  ///
  /// In en, this message translates to:
  /// **'Degrees Minutes Seconds'**
  String get degreesMinSeconds;

  /// No description provided for @coordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinates;

  /// No description provided for @pointY.
  ///
  /// In en, this message translates to:
  /// **'Point_y'**
  String get pointY;

  /// No description provided for @pointX.
  ///
  /// In en, this message translates to:
  /// **'Point_x'**
  String get pointX;

  /// No description provided for @uploadMedia.
  ///
  /// In en, this message translates to:
  /// **'Upload Media'**
  String get uploadMedia;

  /// No description provided for @uploadFromMedia.
  ///
  /// In en, this message translates to:
  /// **'Upload From Media'**
  String get uploadFromMedia;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @poiName.
  ///
  /// In en, this message translates to:
  /// **'POI Name'**
  String get poiName;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @measurement.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get measurement;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @uploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload a file'**
  String get uploadFile;

  /// No description provided for @wantToShareContent.
  ///
  /// In en, this message translates to:
  /// **'Want to share photos, videos, and audio\\nfor this location?\\nplease click the upload button.'**
  String get wantToShareContent;

  /// No description provided for @feedbackSuccesText.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your Feedback!'**
  String get feedbackSuccesText;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back To Home'**
  String get backToHome;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @uploadMediaText.
  ///
  /// In en, this message translates to:
  /// **'Upload Video/Photo/Audio'**
  String get uploadMediaText;

  /// No description provided for @arabicText.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabicText;

  /// No description provided for @englishText.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishText;

  /// No description provided for @editText.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editText;

  /// No description provided for @editorText.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get editorText;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
