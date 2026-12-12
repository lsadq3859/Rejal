import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'prefs_service.dart';

/// أصوات التلاوة المتاحة من خادم mp3quran الرسمي للشيخ محمد صديق المنشاوي.
enum RecitationStyle {
  murattal('مرتل', 'r1'),
  mujawwad('مجود', 'r2'),
  muallam('المصحف المعلم', 'r3'),
  recording1967('تسجيل 1967 م', 'r4');

  const RecitationStyle(this.label, this.dir);
  final String label;
  final String dir;
}

/// المشغّل الصوتي للتطبيق — سورة كاملة في كل مرة من CDN رسمية.
class PlayerService extends ChangeNotifier {
  PlayerService._() {
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        final elapsed = DateTime.now().difference(_startedAt);
        if (_surah != null && elapsed.inSeconds > 5) {
          next(); // انتقل تلقائيًا للسورة التالية
        } else {
          _player.pause();
        }
      }
      notifyListeners();
    });
    _player.playerStateStream.listen((_) => notifyListeners());
    _player.positionStream.listen(_onPosition);
  }

  static final PlayerService instance = PlayerService._();

  final AudioPlayer _player = AudioPlayer();
  int? _surah;
  RecitationStyle _style = RecitationStyle.murattal;
  DateTime _startedAt = DateTime.now();
  Duration _lastSaved = Duration.zero;

  int? get surah => _surah;
  RecitationStyle get style => _style;
  bool get isPlaying => _player.playing;
  Duration get position => _player.position;
  Duration get duration => _player.duration ?? Duration.zero;
  bool get isReady =>
      _player.processingState != ProcessingState.idle && _surah != null;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  static String audioUrl(int number, RecitationStyle style) =>
      'https://cdn.mp3quran.net/audio/muhammad-minshawi/${style.dir}/'
      '${number.toString().padLeft(3, '0')}.mp3';

  /// تشغيل سورة كاملة (مع إمكانية الاستكمال من موضع محفوظ)
  Future<void> playSurah(
    int number, {
    RecitationStyle? style,
    Duration startAt = Duration.zero,
  }) async {
    _style = style ?? _style;
    _surah = number;
    _startedAt = DateTime.now();
    _lastSaved = Duration.zero;
    notifyListeners();
    try {
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(audioUrl(number, _style)),
          tag: number,
        ),
        initialPosition: startAt,
      );
      notifyListeners(); // تحديث الاسم بعد جهوزية الصوت الجديدة
      await _player.play();
      await PrefsService.saveLast(number, startAt.inMilliseconds);
    } catch (e) {
      // فشل الاتصال أو التحميل — يبقى التطبيق يعمل مع رسالة خطأ عند الحاجة
      debugPrint('تعذّر تشغيل السورة $number: $e');
      notifyListeners();
    }
  }

  Future<void> toggle() async {
    if (_surah == null) {
      await playSurah(PrefsService.lastSurah,
          startAt: Duration(milliseconds: PrefsService.lastPosMs));
      return;
    }
    if (_player.playing) {
      await _savePosition();
      await _player.pause();
    } else {
      _startedAt = DateTime.now();
      await _player.play();
    }
    notifyListeners();
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    notifyListeners();
  }

  double get speed => _player.speed;

  Future<void> next() async {
    if (_surah == null || _surah! >= 114) return;
    await playSurah(_surah! + 1);
  }

  Future<void> previous() async {
    if (_surah == null || _surah! <= 1) return;
    await playSurah(_surah! - 1);
  }

  void _onPosition(Duration pos) {
    if (_surah == null) return;
    if (pos - _lastSaved > const Duration(seconds: 5)) {
      _lastSaved = pos;
      PrefsService.saveLast(_surah!, pos.inMilliseconds);
    }
  }

  Future<void> _savePosition() async {
    if (_surah == null) return;
    await PrefsService.saveLast(_surah!, _player.position.inMilliseconds);
  }
}
