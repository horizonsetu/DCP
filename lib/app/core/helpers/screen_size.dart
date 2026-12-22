import 'dart:math';
import 'package:flutter/material.dart';

class Screen {
  static bool isLandscape(BuildContext context) =>
      MediaQuery.of(context).orientation == Orientation.landscape;
  //PIXELS
  static Size size(BuildContext context) => MediaQuery.of(context).size;
  static double width(BuildContext context) => size(context).width;
  static double height(BuildContext context) => size(context).height;
  static double diagonal(BuildContext context) {
    Size s = size(context);
    return sqrt((s.width * s.width) + (s.height * s.height));
  }

  //INCHES
  static Size inches(BuildContext context) {
    Size pxSize = size(context);
    return Size(pxSize.width / 96, pxSize.width / 96);
  }

  static double widthInches(BuildContext context) => inches(context).width;
  static double heightInches(BuildContext context) => inches(context).height;
  static double diagonalInches(BuildContext context) => diagonal(context) / 96;
}

/*
bool isLandscape = Screen.isLandscape(context)
bool isLargePhone = Screen.diagonal(context) > 720;
bool isTablet = Screen.diagonalInches(context) >= 7;
bool isNarrow = Screen.widthInches(context) < 3.5;
*/
