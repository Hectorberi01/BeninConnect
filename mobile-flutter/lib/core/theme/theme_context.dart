import 'package:beninconnect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Accès court à la palette : context.colors.primary
extension ThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
