import 'package:flutter/material.dart';
import 'app_colors.dart';

InputDecoration inputDecoration({required String label}) {
  return InputDecoration(
    labelText: label,

    filled: true,
    fillColor: AppColors.greyShade100,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: AppColors.blue, width: 2),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: AppColors.greyShade300),
    ),
  );
}
