/// عمليات الملفات — تتبدّل تلقائياً بين الجوال والويب.
/// الجوال: dart:io حقيقي. الويب: بدائل آمنة (لا dart:io على الويب).
export 'io_helper_web.dart' if (dart.library.io) 'io_helper_io.dart';
