import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../common/common.dart';

Widget doneImage() {
  return ShaderMask(
    shaderCallback: (bounds) {
      return AppColors.themeGradientColor.createShader(bounds);
    },
    child: Stack(
      alignment: Alignment.center,
      children: [
        // SvgPicture.asset(AppImages.done1),
        // SvgPicture.asset(AppImages.done2)
      ],
    ),
  );
}
