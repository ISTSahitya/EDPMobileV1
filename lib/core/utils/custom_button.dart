import 'package:flutter/material.dart';
import '../../../../common/common.dart';

class CustomButton extends StatelessWidget {
  final String buttonName;
  final double? height;
  final double? width;
  final double? borderRadius;
  final Color? buttonColor;
  final Color? textColor;
  final double? textSize;
  final Function()? onTap;
  final Gradient? gradient;
  final Color? borderColor;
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
    this.gradient,
    this.borderColor,
    this.isLoader = false,
    this.isBorder,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return InkWell(
      onTap: (isLoader != null && !isLoader!) ? onTap : null,
      child: Container(
        height: height ?? size.width * 0.11,
        width: width ?? size.width * 0.5,
        decoration: BoxDecoration(
            border: (isBorder != null && isBorder!)
                ? Border.all(color: (borderColor == null) ? Theme.of(context).primaryColor : borderColor!)
                : null,
            gradient: (buttonColor == null) ? LinearGradient(
              // begin: Alignment.bottomLeft,
              // end: Alignment.topRight,
               begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [
              Color(0XFF036068),
              Color(0XFF596451),
              Color(0XFF1199A8),
              Color(0XFF74C27C),
              Color(0XFF1199A8),
              // Color(0XFF74C27C).withOpacity(107.69/ 107.69),
              // Color(0XFF1199A8).withOpacity(147.31 / 147.31),
              // Color.fromARGB(255, 101, 119, 88).withOpacity(47.55 / 47.55),
              // Color(0XFF1199A8).withOpacity(76.37 / 76.37),
              // Color(0XFF036068).withOpacity(14.27 / 14.27),
            ],
            // stops: [
            //   0,0.38,0.56,0.75,1.00
            // ]
            stops: [-0.1427, 0.4755, 0.7637, 1.0769, 1.4731],
            ) : null,
            color: (gradient == null)
                ? buttonColor ?? Theme.of(context).primaryColor
                : null,
            borderRadius: BorderRadius.circular(borderRadius ?? 10)),
        child: Center(
          child: !isLoader!
              ? Text(
                  buttonName,
                  style: AppTextStyle.mediumStyle().copyWith(
                    color: textColor ?? AppColors.white,
                    fontSize: textSize ?? 16,
                    fontWeight: FontWeight.w600
                  ),
                )
              : SizedBox(
                  height: size.width * 0.05,
                  width: size.width * 0.05,
                  child: SizedBox.shrink()),
        ),
      ),
    );
  }
}
