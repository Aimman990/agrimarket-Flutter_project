import 'package:flutter/material.dart';
import 'package:agrimarket/views/constants/colors.dart';
import 'package:agrimarket/views/constants/sizes.dart';

class AppThemes {
  static final darkTheme = ThemeData.dark().copyWith(
    primaryColor: Color.fromRGBO(52, 229, 188, 1),
    iconTheme: const IconThemeData(
      color: TColors.light,
      size: TSizes.xl,
    ),
    appBarTheme: const AppBarTheme(
      titleTextStyle: TextStyle(
        color: TColors.light,
        fontSize: TSizes.fontSizeXl,
        fontWeight: FontWeight.w500,
      ),
      backgroundColor: TColors.secondry,
      iconTheme: IconThemeData(color: TColors.light),
    ),
    colorScheme: ColorScheme.dark().copyWith(
      secondary: Color.fromARGB(221, 49, 75, 75),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color.fromARGB(255, 0, 123, 255),
        foregroundColor: TColors.light,
      ),
    ),
  );

  static final lightTheme = ThemeData.light().copyWith(
    primaryColor: Color.fromARGB(221, 49, 75, 75),
    iconTheme: IconThemeData(color: TColors.dark, size: TSizes.xl),
    menuTheme: const MenuBarThemeData(
      style: MenuStyle(
        backgroundColor: MaterialStatePropertyAll(Colors.amber),
      ),
    ),
    appBarTheme: const AppBarTheme(
      titleTextStyle: TextStyle(
        color: TColors.light,
        fontSize: TSizes.fontSizeXl,
        fontWeight: FontWeight.w500,
      ),
      backgroundColor: TColors.primary,
      iconTheme: IconThemeData(color: TColors.dark),
    ),
    colorScheme: ColorScheme.light().copyWith(
      secondary: Color.fromRGBO(52, 229, 188, 1),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: TColors.light,
        foregroundColor: TColors.dark,
      ),
    ),
  );
}
