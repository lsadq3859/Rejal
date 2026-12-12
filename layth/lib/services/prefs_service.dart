import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// تخزين محلي: لغة التطبيق وآخر موضع استماع.
class PrefsService {
  static late SharedPreferences _p;

  /// لغة التطبيق الحالية
  static final ValueNotifier<String> language = ValueNotifier('العربية');

  static Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    language.value = _p.getString('lang') ?? 'العربية';
  }

  // ---------- آخر استماع ----------
  static int get lastTrack => _p.getInt('last_track') ?? 1;
  static int get lastPosMs => _p.getInt('last_pos') ?? 0;

  static Future<void> saveLast(int track, int posMs) async {
    await _p.setInt('last_track', track);
    await _p.setInt('last_pos', posMs);
  }

  // ---------- اللغة ----------
  static Future<void> setLanguage(String value) async {
    language.value = value;
    await _p.setString('lang', value);
  }
}
