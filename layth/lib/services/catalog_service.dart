import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/zawamil.dart';
import 'io/io_helper.dart' as io;

/// الكتالوج الموحّد: الزوامل المدمجة (273) + المضاف من الجهاز + القادم من الإنترنت.
class CatalogService {
  CatalogService._();

  static final CatalogService instance = CatalogService._();

  static const _prefsKey = 'extra_tracks';

  /// القائمة الكاملة المعروضة — استمع إليها لتتحدّث الواجهة تلقائياً.
  final ValueNotifier<List<Zamil>> list =
      ValueNotifier(List.unmodifiable(zawamilList));

  List<Zamil> _extras = [];

  List<Zamil> get extras => List.unmodifiable(_extras);

  /// رقم تسلسلي جديد أكبر من كل الأرقام الحالية
  int get _nextN {
    var max = 0;
    for (final z in list.value) {
      if (z.n > max) max = z.n;
    }
    return max + 1;
  }

  /// تحميل الإضافات المحفوظة (يُستبعد أي ملف لم يعد موجوداً).
  Future<void> load() async {
    try {
      final p = SharedPreferences.getInstance();
      final raw = (await p).getString(_prefsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List;
        _extras = decoded.map((e) {
          final m = e as Map<String, dynamic>;
          return Zamil(
            (m['n'] as num).toInt(),
            m['title'] as String,
            m['cat'] as String,
            m['date'] as String,
            m['asset'] as String,
          );
          }).where((z) => !z.asset.startsWith('/') || io.fileExists(z.asset))
          .where((z) => !_dupOfBuiltin(z.title))
          .toList();
      }
    } catch (_) {
      _extras = [];
    }
    _rebuild();
  }

  /// هل الكتالوج يحوي زاملاً بهذا الرقم؟
  bool containsN(int n) => list.value.any((z) => z.n == n);

  /// إضافة عنصر جديد (من الجهاز أو من التحديث البعيد).
  Future<void> add(Zamil z) async {
    _extras.add(z);
    await _save();
    _rebuild();
  }

  /// هل العنوان مضاف مسبقاً؟ (لمنع التكرار)
  bool containsTitle(String title) =>
      list.value.any((z) => z.title == title);

  /// عنوان مكرّر: مطابق تماماً أو مشابه (يمنع إضافة الزامل نفسه بصيغ مختلفة)
  bool isDuplicate(String title) {
    final t = title.trim();
    if (t.isEmpty) return false;
    for (final z in list.value) {
      final b = z.title;
      if (b == t) return true;
      if (t.length >= 8 && b.length >= 8 && (t.contains(b) || b.contains(t))) {
        return true;
      }
    }
    return false;
  }

  Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      final data = _extras
          .map((z) => {
                'n': z.n,
                'title': z.title,
                'cat': z.cat,
                'date': z.date,
                'asset': z.asset,
              })
          .toList();
      await p.setString(_prefsKey, jsonEncode(data));
    } catch (_) {}
  }

  void _rebuild() {
    list.value = List.unmodifiable([...zawamilList, ..._extras]);
  }

  /// حذف إضافة من القائمة بأمر المالك (سطر: حذف | العنوان) — عن بُعد.
  Future<bool> removeByTitle(String title) async {
    final t = title.trim();
    if (t.isEmpty) return false;
    final before = _extras.length;
    _extras.removeWhere((z) =>
        z.title == t ||
        (t.length >= 8 &&
            z.title.length >= 8 &&
            (z.title.contains(t) || t.contains(z.title))));
    if (_extras.length == before) return false;
    await _save();
    _rebuild();
    return true;
  }

  /// الرقم التالي المتاح عند إضافة عنصر جديد
  int reserveN() => _nextN;

  /// حذف أي إضافة مكرّرة لعنوان موجود أصلاً في الأرشيف المدمج
  static bool _dupOfBuiltin(String t) {
    if (t.length < 8) return false;
    return zawamilList.any((b) =>
        (b.title.length >= 8 || t.length >= 8) &&
        (b.title.contains(t) || t.contains(b.title)));
  }
}
