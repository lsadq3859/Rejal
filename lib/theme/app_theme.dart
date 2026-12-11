import 'package:flutter/material.dart';

/// ألوان التطبيق مطابقة للتصميم في اللقطات: خلفية بيج دافئة،
/// بطاقات كريمية، أيقونات دائرية بلون أخضر مريمي، وزر ترابي.
class AppColors {
  static const background = Color(0xFFF3EBDB);
  static const card = Color(0xFFFAF6EC);
  static const cardSoft = Color(0xFFFFFCF4);
  static const green = Color(0xFF6E8B7A);
  static const greenDark = Color(0xFF5E7C6C);
  static const terracotta = Color(0xFFC67B54);
  static const title = Color(0xFF3B322A);
  static const subtitle = Color(0xFF8B8175);
  static const pillBorder = Color(0xFFC9D2CA);
  static const handle = Color(0xFFD8CEBD);
  static const heroStart = Color(0xFFF8E4D5);
  static const heroEnd = Color(0xFFF3D9C6);

  static const softShadow = BoxShadow(
    color: Color.fromRGBO(120, 100, 70, 0.10),
    blurRadius: 18,
    offset: Offset(0, 8),
  );
  static const cardShadow = BoxShadow(
    color: Color.fromRGBO(120, 100, 70, 0.08),
    blurRadius: 14,
    offset: Offset(0, 6),
  );
}

class AppText {
  static const heroTitle = TextStyle(
    fontSize: 23,
    fontWeight: FontWeight.w800,
    color: AppColors.title,
    height: 1.35,
  );
  static const screenTitle = TextStyle(
    fontSize: 27,
    fontWeight: FontWeight.w800,
    color: AppColors.title,
    height: 1.25,
  );
  static const section = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w800,
    color: AppColors.title,
  );
  static const rowTitle = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    color: AppColors.title,
  );
  static const cardTitle = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w800,
    color: AppColors.title,
    height: 1.3,
  );
  static const sub = TextStyle(
    fontSize: 13.5,
    color: AppColors.subtitle,
    height: 1.45,
  );
  static const small = TextStyle(
    fontSize: 12.5,
    color: AppColors.subtitle,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.green,
      secondary: AppColors.terracotta,
      surface: AppColors.card,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.title,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: AppColors.title,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.title,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: AppColors.green,
      inactiveTrackColor: AppColors.green.withOpacity(0.25),
      thumbColor: AppColors.greenDark,
      trackHeight: 4,
    ),
    dividerTheme: DividerThemeData(
      color: AppColors.title.withOpacity(0.06),
      thickness: 1,
    ),
  );
}
