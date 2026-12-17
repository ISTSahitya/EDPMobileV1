class Application {
  final int id;
  final String appName;
  final String appDesc;
  final String appNameAr;
  final String appDescAr;
  final String imageName;
  final int imageId;
  final String url;
  final int isSecured;
  final int status;

  Application({
    required this.id,
    required this.appName,
    required this.appDesc,
    required this.appNameAr,
    required this.appDescAr,
    required this.imageName,
    required this.imageId,
    required this.url,
    required this.isSecured,
    required this.status,
  });

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id'] ?? 0,
      appName: json['appName'] ?? '',
      appDesc: json['appDesc'] ?? '',
      appNameAr: json['appName_ar'] ?? '',
      appDescAr: json['appDesc_ar'] ?? '',
      imageName: json['imageName'] ?? '',
      imageId: json['linkImageID'] ?? 0,
      url: json['url'] ?? '',
      isSecured: json['isSecured'] ?? 0,
      status: json['status'] ?? 0,
    );
  }
}
class ThemeModel {
  final int id;
  final String themeName;
  final String themeDesc;
  final String themeNameAr;
  final String themeDescAr;
  final String imageName;
  final int imageId;
  final String url;
  final int status;

  ThemeModel({
    required this.id,
    required this.themeName,
    required this.themeDesc,
    required this.themeNameAr,
    required this.themeDescAr,
    required this.imageName,
    required this.imageId,
    required this.url,
    required this.status,
  });

  factory ThemeModel.fromJson(Map<String, dynamic> json) {
    return ThemeModel(
      id: json['id'] ?? 0,
      themeName: json['themeName'] ?? '',
      themeDesc: json['themeDesc'] ?? '',
      themeNameAr: json['themeName_ar'] ?? '',
      themeDescAr: json['themeDesc_ar'] ?? '',
      imageName: json['imageName'] ?? '',
      imageId: json['linkImageId'] ?? 0,
      url: json['url'] ?? '',
      status: json['status'] ?? 0,
    );
  }
}
