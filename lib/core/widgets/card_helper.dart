import 'package:flutter/material.dart';

Widget createCard({
  double? width,
  double? height,
  EdgeInsetsGeometry? margin,
  EdgeInsetsGeometry? padding,
  bool withBorder = true,
  bool withShadow = true,
  double shadowSize = 2,
  double borderRadius = 10,
  Color borderColor = Colors.grey,
  Color shadowColor = Colors.grey,
  Color backgroundColor = Colors.white,
  required Widget view,
}) {
  return Container(
    width: width,
    height: height,
    margin: margin ?? EdgeInsets.all(8),
    padding: padding,
    decoration: BoxDecoration(
      border: withBorder ? Border.all(color: borderColor, width: 0.5) : null,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: withShadow
          ? [
              BoxShadow(
                color: shadowColor,
                blurRadius: 1,
                offset: Offset(shadowSize, shadowSize),
              ),
            ]
          : [],
      color: backgroundColor,
    ),
    child: view,
  );
}
