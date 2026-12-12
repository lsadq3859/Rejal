import 'package:flutter/material.dart';

/// ألوان «تدوير القرآن» — ستايل محراب ليلي:
/// خلفية كحلية عميقة، بطاقات زرقاء داكنة، ولمسات ذهبية.
class AppColors {
  static const background = Color(0xFF0E1B2C);
  static const card = Color(0xFF16263A);
  static const cardSoft = Color(0xFF1B2E45);
  static const green = Color(0xFFC9A227); // ذهبي — اللون الأساسي
  static const greenDark = Color(0xFFE3C766); // ذهبي فاتح للنصوص والأيقونات
  static const terracotta = Color(0xFFD0855A); // نحاسي لعناصر التشغيل
  static const title = Color(0xFFF2EAD8); // نص أساسي فاتح
  static const subtitle = Color(0xFF9FB0C4); // نص ثانوي
  static const pillBorder = Color(0xFF2C4058);
  static const handle = Color(0xFF3A4F68);
  static const heroStart = Color(0xFF152B44);
  static const heroEnd = Color(0xFF0B1626);

  static const softShadow = BoxShadow(
    color: Color.fromRGBO(0, 0, 0, 0.35),
    blurRadius: 18,
    offset: Offset(0, 8),
  );
  static const cardShadow = BoxShadow(
    color: Color.fromRGBO(0, 0, 0, 0.28),
    blurRadius: 14,
    offset: Offset(0, 6),
  );
}

class AppText {
  static const heroTitle = TextStyle(
    fontSize: 23,
    fontWeight: FontWeight.w700,
    color: AppColors.title,
    height: 1.35,
    fontFamily: 'ArefRuqaa',
  );
  static const screenTitle = TextStyle(
    fontSize: 27,
    fontWeight: FontWeight.w700,
    color: AppColors.title,
    height: 1.25,
    fontFamily: 'ArefRuqaa',
  );
  static const section = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w700,
    color: AppColors.title,
    fontFamily: 'ArefRuqaa',
  );
  static const rowTitle = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    color: AppColors.title,
    fontFamily: 'Tajawal',
  );
  static const cardTitle = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    color: AppColors.title,
    height: 1.3,
    fontFamily: 'Tajawal',
  );
  static const sub = TextStyle(
    fontSize: 13.5,
    color: AppColors.subtitle,
    height: 1.45,
    fontFamily: 'Tajawal',
  );
  static const small = TextStyle(
    fontSize: 12.5,
    color: AppColors.subtitle,
    fontFamily: 'Tajawal',
  );
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.dark);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.green,
      secondary: AppColors.terracotta,
      surface: AppColors.card,
      onSurface: AppColors.title,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.title,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: AppColors.title,
        fontFamily: 'ArefRuqaa',
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.cardSoft,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontFamily: 'Tajawal',
      ),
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
      color: AppColors.title.withOpacity(0.08),
      thickness: 1,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.title,
        fontFamily: 'Tajawal',
      ),
      contentTextStyle: TextStyle(
        fontSize: 14,
        color: AppColors.subtitle,
        fontFamily: 'Tajawal',
        height: 1.5,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.green,
      selectionColor: AppColors.green.withOpacity(0.35),
      selectionHandleColor: AppColors.greenDark,
    ),
  );
}
