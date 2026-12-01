import 'package:edpapp/common/app_colors.dart';
import 'package:flutter/material.dart';

class CustomBackground extends StatelessWidget {
  final Widget? child;
  final double? borderRadius;
  final double? height;
  const CustomBackground(
      {super.key, this.child, this.borderRadius, this.height});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Container(
      width: size.width,
      height: height,
      padding: EdgeInsets.all(size.width * 0.04),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? AppColors.black
                                            : AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(borderRadius ?? 20),
          topRight: Radius.circular(borderRadius ?? 20),
        ),
        // image: Theme.of(context).brightness == Brightness.light
        //     ? DecorationImage(
        //         image: AssetImage("assets/images/custom_background.jpeg"),
        //         fit: BoxFit.fill)
        //     : null,
      ),
      child: child,
    );
  }
}
