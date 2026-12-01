import 'package:edpapp/common/app_colors.dart';
import 'package:edpapp/core/utils/custom_button.dart';
import 'package:edpapp/core/utils/custom_text.dart';
import 'package:edpapp/l10n/app_localizations.dart';
import 'package:edpapp/user_profile/user_provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfileScreen extends StatefulWidget {
  final int userId;

  const UserProfileScreen({super.key, required this.userId});

  @override
  _UserProfileScreenState createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
   final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    _loadUserId();
    Future.delayed(Duration.zero, () {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.fetchUserProfile(widget.userId);
    });
  }

  String? _validateField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName ${AppLocalizations.of(context)!.cannotBeEmpty}';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '${AppLocalizations.of(context)!.email} ${AppLocalizations.of(context)!.cannotBeEmpty}';
    }
    final emailRegex = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}");
    if (!emailRegex.hasMatch(value)) {
      return AppLocalizations.of(context)!.pleaseEnterValidEmail;
    }
    return null;
  }


  int? userId;
  Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getInt('userId'); // This can return null if not found
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
        bool isTablet = size.width >= 768;
    final userProvider = Provider.of<UserProvider>(context);
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.black
          : AppColors.white,
      appBar: AppBar(
        centerTitle: true,
        // backgroundColor: Colors.red,
        title: Text(
          AppLocalizations.of(context)!.profile,
          style: TextStyle(
              fontSize: isTablet ? 22 :   18,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : AppColors.black,
              fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          if (userProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (userProvider.userData.containsKey('error')) {
            return Center(
                child: Text('Error: ${userProvider.userData['error']}'));
          }

          if (userProvider.userData.isEmpty) {
            return Center(child: Text('No user data available.'));
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Form(
                 key: _formKey,
                child: Column(
                  children: [
                    //        userId == null
                    // ? CircularProgressIndicator()
                    // : Text("User ID: ${userId!}"),
                     TextFormField(
                      readOnly: true,
                      controller: userProvider.usernameController,
                      // validator: _validateEmail,
                      decoration: InputDecoration(
                        suffixIcon: Padding(
                        padding: EdgeInsets.only(
                            left: size.width * 0.04, top: size.width * 0.034),
                        child: MyText(
                          text: '*',
                          textStyle: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                              fontSize: 20),
                        ),
                      ),
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterUsername,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                     TextFormField(
                      readOnly: true,
                      controller: userProvider.emailController,
                      validator: _validateEmail,
                      decoration: InputDecoration(
                        suffixIcon: Padding(
                        padding: EdgeInsets.only(
                            left: size.width * 0.04, top: size.width * 0.034),
                        child: MyText(
                          text: '*',
                          textStyle: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                              fontSize: 20),
                        ),
                      ),
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterYourEmail,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    
                    TextFormField(
                      controller: userProvider.firstNameController,
                      validator: (value) => _validateField(value, AppLocalizations.of(context)!.firstName),
                      decoration: InputDecoration(
                        suffixIcon: Padding(
                        padding: EdgeInsets.only(
                            left: size.width * 0.04, top: size.width * 0.034),
                        child: MyText(
                          text: '*',
                          textStyle: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                              fontSize: 20),
                        ),
                      ),
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterFirstName,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    TextFormField(
                      controller: userProvider.lastNameController,
                      validator: (value) => _validateField(value, AppLocalizations.of(context)!.lastName),
                      decoration: InputDecoration(
                        suffixIcon: Padding(
                        padding: EdgeInsets.only(
                            left: size.width * 0.04, top: size.width * 0.034),
                        child: MyText(
                          text: '*',
                          textStyle: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                              fontSize: 20),
                        ),
                      ),
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterLastName,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                   
                    TextFormField(
                      controller: userProvider.jobTitleController,
                      validator: (value) => _validateField(value, AppLocalizations.of(context)!.job),
                      decoration: InputDecoration(
                        suffixIcon: Padding(
                        padding: EdgeInsets.only(
                            left: size.width * 0.04, top: size.width * 0.034),
                        child: MyText(
                          text: '*',
                          textStyle: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                              fontSize: 20),
                        ),
                      ),
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterJobTitle,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    TextFormField(
                      controller: userProvider.organaizingController,
                      validator: (value) => _validateField(value, AppLocalizations.of(context)!.organization),
                      decoration: InputDecoration(
                        suffixIcon: Padding(
                        padding: EdgeInsets.only(
                            left: size.width * 0.04, top: size.width * 0.034),
                        child: MyText(
                          text: '*',
                          textStyle: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                              fontSize: 20),
                        ),
                      ),
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterOrganization,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    TextFormField(
                      controller: userProvider.addressController,
                      decoration: InputDecoration(
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterAddress,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    TextFormField(
                      controller: userProvider.cityController,
                      decoration: InputDecoration(
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterCity,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    TextFormField(
                      controller: userProvider.stateController,
                      decoration: InputDecoration(
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterState,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    TextFormField(
                      controller: userProvider.pincodeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterPincode,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                    SizedBox(
                      height: size.height * 0.02,
                    ),
                    TextFormField(
                      controller: userProvider.phoneController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        filled: true,
                        hintText: AppLocalizations.of(context)!.enterPhoneNumber,
                        fillColor: Theme.of(context).brightness == Brightness.dark
                            ? Color(0xFF303031)
                            : Color(0xFFF4F4F4),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        // labelText: 'User ID'
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomAppBar(
          child: CustomButton(
        width: 200,
        height: 40,
        textSize: isTablet ? 24 : 16,
        buttonName: AppLocalizations.of(context)!.updateProfile,
                onTap: () async {
          if (_formKey.currentState!.validate()) {
            try {
              userProvider.updateUserProfile(widget.userId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(AppLocalizations.of(context)!.profileUpdate),
                    backgroundColor: Colors.green,duration: Duration(seconds: 2)),
              );
              Navigator.pop(context);
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(e.toString()), backgroundColor: Colors.red,duration: Duration(seconds: 2)),
              );
            }
          }
        },
      )),
    );
  }
}
