import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/player_service.dart';
import '../theme/app_theme.dart';

/// فقاعات إيقاعية تنبض بتناغم مع الصوت —
/// صعود هادئ، نبض بسرعة96 نبضة/دقيقة، وحلقات تتمدد مع كل نبضة.
class SoundBubbles extends StatefulWidget {
  const SoundBubbles({super.key});

  @override
  State<SoundBubbles> createState() => _SoundBubblesState();
}

class _SoundBubblesState extends State<SoundBubbles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );

  @override
  void initState() {
    super.initState();
    _c.repeat();
    PlayerService.instance.addListener(_sync);
  }

  void _sync() {
    final playing = PlayerService.instance.isPlaying;
    if (playing && !_c.isAnimating) _c.repeat();
    if (!playing && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    PlayerService.instance.removeListener(_sync);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PlayerService.instance,
      builder: (context, _) {
        final active = PlayerService.instance.isPlaying;
        return RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(
              size: Size.infinite,
              painter: _BubblesPainter(
                t: _c.value * 60,
                active: active,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BubblesPainter extends CustomPainter {
  final double t;
  final bool active;

  _BubblesPainter({required this.t, required this.active});

  //12 فقاعة بخصائص ثابتة مشتقة من فهرسها (بدون عشوائي لتفادي الوميض)
  static const _n = 12;

  double _x(int i) => ((i * 0.6180339887) % 1) * 0.84 + 0.08;
  double _speed(int i) => 0.040 + (i % 5) * 0.013;
  double _r(int i) => 5.0 + (i % 4) * 3.8 + (i.isEven ? 1.5 : 0);
  double _phase(int i) => (i * 0.37) % 1;

  Color _color(int i) => switch (i % 5) {
        0 || 1 => AppColors.green, // ذهبي
        2 => AppColors.greenDark, // ذهبي فاتح
        3 => AppColors.terracotta, // نحاسي
        _ => AppColors.title, // كريمي
      };

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    // توهّج خفيف من الأسفل
    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, 0.9),
        radius: 0.9,
        colors: [
          AppColors.green.withOpacity(active ? 0.10 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glow);

    final energy = active ? 1.0 : 0.30;
    final beat = t * 1.6; //96 نبضة/دقيقة
    final scale = (math.min(w, h) / 150).clamp(0.65, 1.6).toDouble();

    for (var i = 0; i < _n; i++) {
      final speed = _speed(i);
      final phase = _phase(i);
      final p = (t * speed + phase) % 1;
      final x = _x(i) * w + math.sin(t * 0.7 + phase * 6.28) * w * 0.02;
      final y = h * 1.08 - p * h * 1.18;
      final grow = 0.62 + 0.55 * p;
      final pulse = 1 + 0.15 * math.sin(2 * math.pi * beat + phase * 6.28);
      final r = _r(i) * grow * pulse * scale;
      final fade = math.sin(math.pi * p).clamp(0.0, 1.0).toDouble();
      final alpha = fade * 0.85 * energy;

      if (alpha < 0.02) continue;

      final color = _color(i);
      final fill = Paint()..color = color.withOpacity(alpha * 0.20);
      canvas.drawCircle(Offset(x, y), r, fill);

      final ring = Paint()
        ..color = color.withOpacity(alpha * 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      canvas.drawCircle(Offset(x, y), r, ring);

      final shine = Paint()
        ..color = Colors.white.withOpacity(alpha * 0.35);
      canvas.drawCircle(
        Offset(x - r * 0.32, y - r * 0.34),
        r * 0.24,
        shine,
      );
    }

    // حلقة النبض: مع كل نبضة تتمدد حلقة ذهبية حول فقاعة متتابعة
    if (active) {
      final beatIdx = beat.floor();
      final frac = beat - beatIdx;
      final i = beatIdx % _n;
      final speed = _speed(i);
      final phase = _phase(i);
      final p = (t * speed + phase) % 1;
      final x = _x(i) * w + math.sin(t * 0.7 + phase * 6.28) * w * 0.02;
      final y = h * 1.08 - p * h * 1.18;
      final grow = 0.62 + 0.55 * p;
      final pulse = 1 + 0.15 * math.sin(2 * math.pi * beat + phase * 6.28);
      final r = _r(i) * grow * pulse * scale;
      final rr = r * (1 + frac * 1.7);
      final a = (1 - frac) * 0.45;
      final ringPaint = Paint()
        ..color = AppColors.greenDark.withOpacity(a)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      canvas.drawCircle(Offset(x, y), rr, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BubblesPainter old) =>
      old.t != t || old.active != active;
}
