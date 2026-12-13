import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// حفظ بايتات في مجلد داخل التطبيق — يعيد المسار الكامل.
Future<String> saveBytes(String folder, String name, List<int> bytes) async {
  final base = await getApplicationDocumentsDirectory();
  final dir = Directory('${base.path}/$folder');
  if (!dir.existsSync()) dir.createSync(recursive: true);
  final safe = name.replaceAll(RegExp(r'[^\w\-.\u0600-\u06FF ]'), '_');
  final file = File('${dir.path}/$safe');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

/// هل الملف موجود فعلاً؟ (لتصفية المسارات الباهتة بعد إعادة التثبيت)
bool fileExists(String path) => File(path).existsSync();
