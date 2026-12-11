import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'player_service.dart';

/// إدارة التحميلات: تنزيل السور إلى ذاكرة الجهاز للاستماع دون إنترنت.
class DownloadService extends ChangeNotifier {
  DownloadService._();
  static final DownloadService instance = DownloadService._();

  Directory? _dir;
  final Map<int, File> files = {};
  final Map<int, double> progress = {};
  final Set<int> _active = {};

  Future<void> init() async {
    final base = await getApplicationDocumentsDirectory();
    _dir = Directory('${base.path}/downloads');
    if (!await _dir!.exists()) {
      await _dir!.create(recursive: true);
    }
    await _refresh();
  }

  Future<void> _refresh() async {
    files.clear();
    try {
      await for (final entity in _dir!.list()) {
        if (entity is File && entity.path.endsWith('.mp3')) {
          final fileName = entity.uri.pathSegments.last;
          final n = int.tryParse(fileName.replaceAll('.mp3', ''));
          if (n != null && n >= 1 && n <= 114) {
            files[n] = entity;
          }
        }
      }
    } catch (_) {}
    notifyListeners();
  }

  bool isDownloaded(int number) => files.containsKey(number);
  bool isDownloading(int number) => _active.contains(number);
  double progressOf(int number) => progress[number] ?? 0;

  /// تنزيل سورة (الصوت المرتل r1) — يعرض تقدّم النزول للآية/السورة
  Future<void> download(int number) async {
    if (files.containsKey(number) || _active.contains(number)) return;
    _active.add(number);
    progress[number] = 0;
    notifyListeners();

    final url = PlayerService.audioUrl(number, RecitationStyle.murattal);
    final fileName = '${number.toString().padLeft(3, '0')}.mp3';
    final tmp = File('${_dir!.path}/$fileName.tmp');
    final dest = File('${_dir!.path}/$fileName');

    http.Client? client;
    try {
      client = http.Client();
      final request = http.Request('GET', Uri.parse(url));
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final total = response.contentLength ?? 0;
      var received = 0;
      final sink = tmp.openWrite();
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) {
          progress[number] = (received / total).clamp(0.0, 1.0);
          notifyListeners();
        }
      }
      await sink.close();

      if (await dest.exists()) await dest.delete();
      await tmp.rename(dest.path);
      files[number] = dest;
    } catch (e) {
      debugPrint('فشل تحميل السورة $number: $e');
      try {
        if (await tmp.exists()) await tmp.delete();
      } catch (_) {}
    } finally {
      client?.close();
      _active.remove(number);
      progress.remove(number);
      notifyListeners();
    }
  }

  Future<void> delete(int number) async {
    final file = files.remove(number);
    if (file != null && await file.exists()) {
      await file.delete();
    }
    notifyListeners();
  }

  String sizeLabel(int number) {
    final file = files[number];
    if (file == null) return '';
    try {
      final mb = file.lengthSync() / (1024 * 1024);
      return '${mb.toStringAsFixed(1)} م.ب';
    } catch (_) {
      return '';
    }
  }
}
