
import 'package:edpapp/user_profile/user_repository/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider with ChangeNotifier {
  final UserRepository userRepository = UserRepository();
  bool isLoading = false;
  Map<String, dynamic> userData = {};

  // Controllers for editing user profile fields
  final TextEditingController idController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController jobTitleController = TextEditingController();
  final TextEditingController organaizingController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  bool isAnyFieldChanged() {
    return usernameController.text != userData['username'] ||firstNameController.text != userData['firstName'] ||
        lastNameController.text != userData['lastName'] ||
        emailController.text != userData['email'] ||
        organaizingController.text != userData['organizing'] ||
        jobTitleController.text != userData['jobTitle'] ||
        addressController.text != userData['address'] ||
        cityController.text != userData['city'] ||
        stateController.text != userData['state'] ||
        pincodeController.text != userData['pincode'] ||
        phoneController.text != userData['phone'];
  }
  Future<void> fetchUserProfile(int userId) async {
    isLoading = true;
    notifyListeners();

    try {
      userData = await userRepository.getUserProfile(userId);
print(userData);
      // Update controllers with fetched data
      idController.text = userData['id']?.toString() ?? '';
      usernameController.text = userData['username']?.toString() ?? '';
      emailController.text = userData['email']?.toString() ?? '';
      passwordController.text = userData['password']?.toString() ?? '';
      firstNameController.text = userData['firstName']?.toString() ?? '';
      lastNameController.text = userData['lastName']?.toString() ?? '';
      jobTitleController.text = userData["jobTitle"]?.toString() ?? '';
      organaizingController.text = userData['organization']?.toString() ?? '';
      addressController.text = userData['address']?.toString() ?? '';
      cityController.text = userData['city']?.toString() ?? '';
      stateController.text = userData['state']?.toString() ?? '';
      pincodeController.text = userData['postalCode']?.toString() ?? '';
      phoneController.text = userData['phone']?.toString() ?? '';
      
    } catch (e) {
      userData = {'error': e.toString()};
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
  Future<void> updateUserProfile(int userId) async {
  isLoading = true;
  notifyListeners();

  Map<String, dynamic> updatedData = {
    'username': usernameController.text,
    'firstName': firstNameController.text,
    'lastName': lastNameController.text,
    'email': emailController.text,
    'jobTitle': jobTitleController.text,
    'organization': organaizingController.text,
    'address': addressController.text,
    'city': cityController.text,
    'state': stateController.text,
    'postalCode': pincodeController.text,
    'phone': phoneController.text,
    'id': userId,
  };

  bool success = await userRepository.updateUserProfile(userId, updatedData);

  if (success) {
    // ✅ Immediately update local state & SharedPreferences
    userData = updatedData;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_first_name', firstNameController.text);
    await prefs.setString('user_last_name', lastNameController.text);
    await prefs.setString('user_email', emailController.text);
    await prefs.setString('user_phone_number', phoneController.text);
    await prefs.setString('jobTitle', jobTitleController.text);
    await prefs.setString('organization', organaizingController.text);
    await prefs.setString('address', addressController.text);
    await prefs.setString('city', cityController.text);
    await prefs.setString('state', stateController.text);
    await prefs.setString('postalCode', pincodeController.text);

    // ✅ Immediately update the controllers
    firstNameController.text = updatedData['firstName'];
    lastNameController.text = updatedData['lastName'];
    emailController.text = updatedData['email'];
    phoneController.text = updatedData['phone'];
    jobTitleController.text = updatedData['jobTitle'];
    organaizingController.text = updatedData['organization'];
    addressController.text = updatedData['address'];
    cityController.text = updatedData['city'];
    stateController.text = updatedData['state'];
    pincodeController.text = updatedData['postalCode'];

    notifyListeners(); // ✅ Immediately notify UI
  }

  isLoading = false;
  notifyListeners();
}

  // Method to update user data from controllers
  void updateUserData() {
    userData = {
      'id': idController.text,
      'username': usernameController.text,
      'email': emailController.text,
      'password': passwordController.text,
      'firstName': firstNameController.text,
      'lastName': lastNameController.text,
      'jobTitle': jobTitleController.text,
      'address': addressController.text,
      'city': cityController.text,
      'state': stateController.text,
      'postalCode': pincodeController.text,
      'phone': phoneController.text,
      // 'lastName': lastNameController.text,
      // 'lastName': lastNameController.text,
    };
    notifyListeners();
  }

  @override
  void dispose() {
    // Dispose controllers to prevent memory leaks
    idController.dispose();
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    jobTitleController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}