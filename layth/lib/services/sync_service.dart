import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../data/zawamil.dart';
import 'catalog_service.dart';
import 'io/io_helper.dart' as io;

/// تحديث تلقائي: يجلب قائمة الزوامل الجديدة فور توفر الإنترنت
/// ويحمّل الملفات الصوتية لتعمل بعد ذلك بدون إنترنت.
class SyncService {
  SyncService._();

  /// مشغّل التحديث الآن (للواجهة)
  static final ValueNotifier<bool> busy = ValueNotifier(false);

  /// آخر رسالة حالة للواجهة
  static final ValueNotifier<String> status = ValueNotifier('لم يُحدَّث بعد');

  static DateTime? _lastAttempt;
  static String _lastSync = 'لم يُحدَّث بعد';

  static const _idsKey = 'synced_ids';

  /// محاولة صامتة — تُستدعى عند فتح التطبيق وعند العودة إليه مع النت.
  /// لا تُعيد المحاولة قبل مرور15 دقيقة.
  static Future<void> autoSync() async {
    if (busy.value) return;
    if (_lastAttempt != null &&
        DateTime.now().difference(_lastAttempt!) <
            const Duration(minutes: 15)) {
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
    try {
      final resp = await http
          .get(Uri.parse(AppConfig.feedUrl))
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) {
        if (manual) status.value = 'تعذّر الاتصال — حاول لاحقاً';
        return 0;
      }
      _lastAttempt = DateTime.now();
      final feed = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final tracks = (feed['tracks'] as List?) ?? const [];
      final seen = await _loadSeen();

      for (final t in tracks) {
        final m = t as Map<String, dynamic>;
        final id = (m['id'] ?? '').toString();
        final url = (m['url'] ?? '').toString();
        final title = (m['title'] ?? '').toString().trim();
        if (id.isEmpty || url.isEmpty || title.isEmpty) continue;
        if (seen.contains(id)) continue;
        if (CatalogService.instance.containsTitle(title)) {
          seen.add(id);
          continue;
        }

        var asset = url;
        if (!kIsWeb) {
          // الجوال: نحمّل الملف ليصبح متاحاً بدون إنترنت.
          if (manual) status.value = 'جارٍ تحميل «$title»…';
          final bytes = await _fetchBytes(url);
          if (bytes == null) continue;
          final path = await io.saveBytes('remote', '$id.mp3', bytes);
          if (path.isEmpty) continue;
          asset = path;
        }

        final cat = _validCat((m['cat'] ?? 'جديد').toString());
        final date = (m['date'] ?? '').toString().isEmpty
            ? _today()
            : (m['date'] as String);
        await CatalogService.instance.add(Zamil(
          CatalogService.instance.reserveN(),
          title,
          cat,
          date,
          asset,
        ));
        seen.add(id);
        added++;
      }
      await _saveSeen(seen);
      _lastSync = added > 0 ? 'الآن — وصل $added جديد' : 'الآن — لا جديد';
      status.value = _lastSync;
    } catch (_) {
      if (manual) status.value = 'تعذّر التحقق — تحقق من الإنترنت';
    } finally {
      busy.value = false;
    }
    return added;
  }

  static String get lastSync => _lastSync;

  static Future<List<int>?> _fetchBytes(String url) async {
    try {
      final resp = await http.get(Uri.parse(url)).timeout(
            const Duration(minutes: 2),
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
