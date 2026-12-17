import 'package:edpapp/common/api_constants.dart';
import 'package:flutter/material.dart';

/// Displays a network image from the EDP GetImage endpoint.
/// Falls back to the EAD logo asset when imageId is 0/null or the request fails.
class AppImage extends StatelessWidget {
  final int imageId;
  final double height;
  final double width;
  final BoxFit fit;

  const AppImage({
    super.key,
    required this.imageId,
    this.height = 106,
    this.width = 140,
    this.fit = BoxFit.cover,
  });

  Widget _fallback() {
    return Image.asset(
      'assets/images/EAD_logo1.png',
      height: height,
      width: width,
      fit: BoxFit.contain,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (imageId <= 0) return _fallback();

    return Image.network(
      '${ApiConstants.GETIMAGE}/$imageId',
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }
}
