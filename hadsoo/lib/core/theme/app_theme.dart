import 'package:flutter/material.dart';

import 'app_colors.dart';

ThemeData buildAppTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'Vazirmatn',
  scaffoldBackgroundColor: AppColors.skyBase,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.coral,
    brightness: Brightness.dark,
  ),
);
