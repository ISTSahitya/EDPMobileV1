import 'package:flutter/material.dart';

import '../../../../common/common.dart';

class CustomButton extends StatelessWidget {
  final String buttonName;
  final String? buttonTwoName;
  final double? height;
  final double? width;
  final double? borderRadius;
  final Color? buttonColor;
  final Color? textColor;
  final double? textSize;
  final Function()? onTap;
  final bool? isLoader;
  final bool? isBorder;
  const CustomButton({
    super.key,
    required this.buttonName,
    this.height,
    this.width,
    this.borderRadius,
    this.buttonColor,
    this.textColor,
    this.textSize,
    this.onTap,
    this.isLoader = false,
    this.buttonTwoName,
    this.isBorder,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return InkWell(
      onTap: (isLoader != null && !isLoader!) ? onTap : null,
      child: Container(
        height: height ?? size.width * 0.1,
        width: width ?? size.width * 0.5,
        decoration: BoxDecoration(
            border: (isBorder != null && isBorder!)
                ? Border.all(color: Theme.of(context).primaryColor)
                : null,
            borderRadius: BorderRadius.circular(borderRadius ?? 5),
            gradient: const LinearGradient(colors: [
              Color(0XFF036068),
              Color(0XFF596451),
              Color(0XFF1E7C87),
              Color(0XFF4C7950),
              Color(0XFF1199A8),
            ])),
        child: Center(
            child:
                //  !isLoader!
                //     ?
                Text(buttonName,
                    style: TextStyle(
                      color: textColor ?? AppColors.white,
                      fontSize: textSize ?? 18,
                    ))
            // : SizedBox(
            //     height: size.width * 0.05,
            //     width: size.width * 0.05,
            //     child: const Loader(
            //       color: AppColors.white,
            //     )),
            ),
      ),
    );
  }
}
