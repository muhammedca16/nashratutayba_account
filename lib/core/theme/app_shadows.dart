import 'package:flutter/material.dart';

class AppShadows {
  AppShadows._();

  static final soft = [
    BoxShadow(
      color: Colors.black.withValues(alpha: .04),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

  static final medium = [
    BoxShadow(
      color: Colors.black.withValues(alpha: .07),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];
}
