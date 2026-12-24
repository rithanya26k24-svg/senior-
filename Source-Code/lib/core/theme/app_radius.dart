import 'package:flutter/material.dart';

abstract final class AppRadius {
  static const double small = 12;
  static const double medium = 16;
  static const double large = 24;

  static BorderRadius get smallBorder => BorderRadius.circular(small);
  static BorderRadius get mediumBorder => BorderRadius.circular(medium);
  static BorderRadius get largeBorder => BorderRadius.circular(large);
}
