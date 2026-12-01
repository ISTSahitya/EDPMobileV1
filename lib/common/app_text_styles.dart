import 'package:flutter/material.dart';

class AppTextStyle {
  static TextStyle normalStyle({
    double size = 14,
    // FontWeight weight = FontWeight.normal,
    FontStyle style = FontStyle.normal,
  }) {
    return TextStyle(
      fontFamily: 'Omnes',
      fontSize: size,
      // fontWeight: weight,
      fontStyle: style,
    );
  }

  static TextStyle boldStyle({
    double size = 14,
    // FontWeight weight = FontWeight.bold,
    FontStyle style = FontStyle.normal,
  }) {
    return TextStyle(
      fontFamily: 'Omnes-bold',
      fontSize: size,
      // fontWeight: weight,
      fontStyle: style,
    );
  }

  static TextStyle mediumStyle({
    double size = 14,
    // FontWeight weight = FontWeight.bold,
    FontStyle style = FontStyle.normal,
  }) {
    return TextStyle(
      fontFamily: 'Omnes-medium',
      fontSize: size,
      // fontWeight: weight,
      fontStyle: style,
    );
  }

  static TextStyle semiStyle({
    double size = 14,
    // FontWeight weight = FontWeight.bold,
    FontStyle style = FontStyle.normal,
  }) {
    return TextStyle(
      fontFamily: 'Omnes-semi',
      fontSize: size,
      // fontWeight: weight,
      fontStyle: style,
    );
  }
}
