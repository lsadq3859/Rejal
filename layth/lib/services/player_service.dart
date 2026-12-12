import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../data/zawamil.dart';
import 'prefs_service.dart';

/// مشغّل الزوامل — كل الملفات داخل التطبيق وتعمل بدون إنترنت.
class PlayerService extends ChangeNotifier {
  PlayerService._() {
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        next(); // انتقل تلقائيًا للزامل التالي
      }
      notifyListeners();
    });
    _player.playerStateStream.listen((_) => notifyListeners());
    _player.positionStream.listen(_onPosition);
  }

  static final PlayerService instance = PlayerService._();

  final AudioPlayer _player = AudioPlayer();
  List<Zamil> _queue = zawamilList;
  int? _index;
  DateTime _startedAt = DateTime.now();
  Duration _lastSaved = Duration.zero;

  Zamil? get current => _index == null ? null : _queue[_index!];
  int? get trackNo => current?.n;
  bool get isPlaying => _player.playing;
  Duration get position => _player.position;
  Duration get duration => _player.duration ?? Duration.zero;
  bool get isReady =>
      _player.processingState != ProcessingState.idle && _index != null;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  /// تشغيل زامل بالرقم التسلسلي من القائمة الكاملة
  Future<void> playAt(int n, {Duration startAt = Duration.zero}) async {
    final i = zawamilList.indexWhere((z) => z.n == n);
    if (i >= 0) await playList(zawamilList, i, startAt: startAt);
  }

  /// تشغيل عنصر من قائمة (القائمة المصفّاة حاليًا)
  Future<void> playList(
    List<Zamil> list,
    int index, {
    Duration startAt = Duration.zero,
  }) async {
    if (list.isEmpty || index < 0 || index >= list.length) return;
    _queue = list;
    _index = index;
    _startedAt = DateTime.now();
    _lastSaved = Duration.zero;
    notifyListeners();
    try {
      await _player.setAudioSource(
        AudioSource.asset(list[index].asset, tag: list[index].n),
        initialPosition: startAt,
      );
      notifyListeners(); // تحديث الاسم بعد جهوزية الصوت الجديد
      await _player.play();
      await PrefsService.saveLast(list[index].n, startAt.inMilliseconds);
    } catch (e) {
      debugPrint('تعذّر تشغيل ${list[index].title}: $e');
      notifyListeners();
    }
  }

  Future<void> toggle() async {
    if (_index == null) {
      await playAt(
        PrefsService.lastTrack,
        startAt: Duration(milliseconds: PrefsService.lastPosMs),
      );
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
    if (_index == null || _index! >= _queue.length - 1) return;
    await playList(_queue, _index! + 1);
  }

  Future<void> previous() async {
    if (_index == null || _index! <= 0) return;
    await playList(_queue, _index! - 1);
  }

  void _onPosition(Duration pos) {
    if (_index == null) return;
    if (pos - _lastSaved > const Duration(seconds: 5)) {
      _lastSaved = pos;
      PrefsService.saveLast(_queue[_index!].n, pos.inMilliseconds);
    }
  }

  Future<void> _savePosition() async {
    if (_index == null) return;
    await PrefsService.saveLast(_queue[_index!].n, _player.position.inMilliseconds);
  }
}
