import 'package:flutter/material.dart';

Widget buildLocalFileImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  required Widget Function() fallback,
}) {
  return fallback();
}
