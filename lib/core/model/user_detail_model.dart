UserDetails? userData;

class UserDetails {
  int? id;
  String? username;
  String? firstName;
  String? password;
  String? email;
  String? phoneNumber;
  String? organization;
  String? country;
  String? role;
  bool? useractive;
  String? imageUrl;
  UserDetails({
    this.id,
    this.username,
    this.firstName,
    this.password,
    this.email,
    this.phoneNumber,
    this.organization,
    this.country,
    this.role,
    this.useractive,
    this.imageUrl,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) => UserDetails(
      id: json['id'],
      username: json['username'],
      firstName: json['firstName'],
      password: json['password'],
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      organization: json['organization'],
      country: json['country'],
      role: json['role'],
      useractive: json["useractive"],
      imageUrl: json["imageUrl"]);

  Map<String, dynamic> toJson() => {
        "id": id,
        "username": username,
        "firstName": firstName,
        "password": password,
        "email": email,
        "phoneNumber": phoneNumber,
        "organization": organization,
        "country": country,
        "role": role,
        "useractive": useractive,
        "imageUrl": imageUrl
      };
}
