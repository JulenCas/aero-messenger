import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

abstract final class AeroColors {
  static const sky = Color(0xff1598ef),
      blue = Color(0xff0878df),
      green = Color(0xff55c900),
      orange = Color(0xffff9800),
      red = Color(0xffe52521),
      mist = Color(0xffeef8ff),
      ink = Color(0xff102538);
}

abstract final class AeroSpacing {
  static const xs = 4.0, sm = 8.0, md = 16.0, lg = 24.0, xl = 32.0;
}

abstract final class AeroRadii {
  static const small = 12.0, medium = 20.0, large = 30.0;
}

abstract final class AeroGradients {
  static const sky = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xff75d2ff), Color(0xff0878df)]);
  static const gloss =
      LinearGradient(colors: [Color(0xffffffff), Color(0xddeaf7ff)]);
}

abstract final class AeroShadows {
  static const soft = [
    BoxShadow(color: Color(0x26006fba), blurRadius: 12, offset: Offset(0, 5))
  ];
}

abstract final class AeroTypography {
  static const title = TextStyle(fontSize: 30, fontWeight: FontWeight.w700);
}

abstract final class AeroTheme {
  static ThemeData get light => _make(Brightness.light);
  static ThemeData get dark => _make(Brightness.dark);
  static ThemeData _make(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
        seedColor: AeroColors.blue, brightness: brightness);
    return ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        brightness: brightness,
        scaffoldBackgroundColor:
            dark ? const Color(0xff071b2a) : AeroColors.mist,
        inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: dark
                ? const Color(0xff12334a)
                : Colors.white.withValues(alpha: .78),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AeroRadii.medium),
                borderSide: const BorderSide(color: Color(0xff8dccf5))),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AeroRadii.medium),
                borderSide: const BorderSide(color: Color(0xff8dccf5))),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 16)),
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder()
        }));
  }
}
