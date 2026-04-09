import 'package:flutter/material.dart';

class CustomShadow {
  static const dropShadow = BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 4,
      spreadRadius: 0,
      color: Color(0x40000000));

  static const dropTopShadowSmall = BoxShadow(
      offset: Offset(0, -2),
      blurRadius: 4,
      spreadRadius: 0,
      color: Color(0x10000000));
}
