import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../data/zawamil.dart';
import 'catalog_service.dart';
import 'io/io_helper.dart' as io;

/// تحديث تلقائي: يقرأ قائمة الزوامل الجديدة (سطور بسيطة يضيفها المالك)
/// ويحمّل الملفات الصوتية لتعمل بعد ذلك بدون إنترنت.
/// ويقرأ سطر الإعلان (إعلان | النص | الصورة) ويعرضه في أول الشاشة للجميع.
class SyncService {
  SyncService._();

  /// مشغّل التحديث الآن (للواجهة)
  static final ValueNotifier<bool> busy = ValueNotifier(false);

  /// آخر رسالة حالة للواجهة
  static final ValueNotifier<String> status = ValueNotifier('لم يُحدَّث بعد');

  /// إعلان المالك المعروض في أول الشاشة (null = لا إعلان)
  static final ValueNotifier<Map<String, String>?> ownerAd = ValueNotifier(null);

  static DateTime? _lastAttempt;
  static String _lastSync = 'لم يُحدَّث بعد';

  static const _idsKey = 'synced_ids';
  static const _adKey = 'owner_ad';

  /// استعادة آخر إعلان محفوظ — لتظهر الرسالة حتى بدون إنترنت.
  static Future<void> restoreAd() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_adKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        ownerAd.value =
            decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
  }

  /// محاولة صامتة — عند فتح التطبيق، عند العودة إليه، ودوريًا وهو مفتوح.
  /// لا تُعيد المحاولة قبل مرور3 دقائق.
  static Future<void> autoSync() async {
    if (busy.value) return;
    if (_lastAttempt != null &&
        DateTime.now().difference(_lastAttempt!) <
            const Duration(minutes: 3)) {
      return;
    }
    await sync(manual: false);
  }

  /// التحديث اليدوي من الواجهة (يعطي نتيجة دائماً).
  static Future<int> sync({bool manual = true}) async {
    if (busy.value) return 0;
    busy.value = true;
    if (manual) status.value = 'جارٍ التحقق من الجديد…';
    var added = 0;
    var invalid = 0;
    try {
      final resp = await http
          .get(Uri.parse(AppConfig.feedUrl))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) {
        if (manual) status.value = 'تعذّر الاتصال — حاول لاحقاً';
        return 0;
      }
      _lastAttempt = DateTime.now();
      final seen = await _loadSeen();

      // سطور بسيطة: العنوان | التصنيف | الرابط  (تُتجاهل الأسطر الفارغة و #)
      // سطر الإعلان: إعلان | النص | رابط الصورة
      final text = utf8.decode(resp.bodyBytes);
      Map<String, String>? pendingAd;
      var removedCount = 0;
      for (final raw in text.split('\n')) {
        final line = raw.trim();
        if (line.isEmpty || line.startsWith('#')) continue;
        final parts = line.split('|');
        if (parts.isNotEmpty && parts[0].trim() == 'حذف') {
          // أمر مالك: حذف إضافة من كل الأجهزة (سطر ثابت في القائمة).
          if (parts.length > 1) {
            final ok = await CatalogService.instance
                .removeByTitle(parts[1].trim());
            if (ok) removedCount++;
          }
          continue;
        }
        if (parts.isNotEmpty && parts[0].trim() == 'إعلان') {
          pendingAd = {
            't': parts.length > 1 ? parts[1].trim() : '',
            'i': parts.length > 2 ? _toDownloadUrl(parts[2].trim()) : '',
          };
          continue;
        }
        if (parts.length < 3) {
          // سطر بلا تنسيق (مثل عنوان فقط بدون رابط) — يُحسب لتحذير المالك.
          invalid++;
          continue;
        }
        final title = parts[0].trim();
        final cat = _validCat(parts[1].trim());
        final url = _toDownloadUrl(parts[2].trim());
        if (title.isEmpty || !url.startsWith('http')) {
          invalid++;
          continue;
        }
        if (seen.contains(title)) continue;
        if (CatalogService.instance.isDuplicate(title)) {
          seen.add(title);
          continue;
        }

        var asset = url;
        if (!kIsWeb) {
          // الجوال: نحمّل الملف ليصبح متاحاً بدون إنترنت.
          if (manual) status.value = 'جارٍ تحميل «$title»…';
          final bytes = await _fetchBytes(url);
          if (bytes == null) continue;
          final path = await io.saveBytes(
              'remote', '${DateTime.now().millisecondsSinceEpoch}.mp3', bytes);
          if (path.isEmpty) continue;
          asset = path;
        }

        await CatalogService.instance.add(Zamil(
          CatalogService.instance.reserveN(),
          title,
          cat,
          _today(),
          asset,
        ));
        seen.add(title);
        added++;
      }
      await _saveSeen(seen);
      await _applyAd(pendingAd);
      _lastSync = added > 0 ? 'الآن — وصل $added جديد' : 'الآن — لا جديد';
      if (invalid > 0) {
        _lastSync +=
            ' — ⚠ $invalid سطر بدون تنسيق (العنوان | التصنيف | الرابط)';
      }
      if (removedCount > 0) {
        _lastSync += ' — تم حذف $removedCount من القائمة ✓';
      }
      status.value = _lastSync;
    } catch (_) {
      if (manual) status.value = 'تعذّر التحقق — تحقق من الإنترنت';
    } finally {
      busy.value = false;
    }
    return added;
  }

  static String get lastSync => _lastSync;

  /// تحديث الإعلان من سطر المالك (أو إزالته إن حُذف السطر).
  static Future<void> _applyAd(Map<String, String>? ad) async {
    try {
      final p = await SharedPreferences.getInstance();
      final has = ad != null &&
          ((ad['t'] ?? '').isNotEmpty || (ad['i'] ?? '').isNotEmpty);
      if (!has) {
        if (ownerAd.value != null) {
          ownerAd.value = null;
          await p.remove(_adKey);
        }
        return;
      }
      ownerAd.value = ad;
      await p.setString(_adKey, jsonEncode(ad));
    } catch (_) {}
  }

  /// يقبل رابط درايف العادي أو رابط التحميل المباشر.
  static String _toDownloadUrl(String url) {
    final m = RegExp(r'drive\.google\.com/file/d/([-\w]+)').firstMatch(url);
    if (m != null) {
      return 'https://drive.usercontent.google.com/download?id=${m.group(1)}&export=download';
    }
    return url;
  }

  static Future<List<int>?> _fetchBytes(String url) async {
    try {
      final resp = await http.get(Uri.parse(url)).timeout(
            const Duration(minutes: 3),
          );
      if (resp.statusCode != 200) return null;
      return resp.bodyBytes;
    } catch (_) {
      return null;
    }
  }

  static Future<Set<String>> _loadSeen() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_idsKey);
      if (raw == null || raw.isEmpty) return <String>{};
      return (jsonDecode(raw) as List).map((e) => e.toString()).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  static Future<void> _saveSeen(Set<String> ids) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_idsKey, jsonEncode(ids.toList()));
    } catch (_) {}
  }

  static String _validCat(String c) {
    const allowed = {'جديد', 'قديم', 'حماس', 'ديني', 'مولد'};
    return allowed.contains(c) ? c : 'جديد';
  }

  static String _today() {
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }
}
