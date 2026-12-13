import 'package:flutter/material.dart';

import '../services/player_service.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import '../widgets/bubbles.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  static const _speeds = [1.0, 1.25, 1.5, 0.75];

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('التشغيل'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              // الغلاف
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.green, width: 2.5),
                  boxShadow: const [AppColors.softShadow],
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/issa.jpg',
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 22),
              ListenableBuilder(
                listenable: player,
                builder: (context, _) {
                  final z = player.current;
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.cardSoft,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.pillBorder),
                        ),
                        child: Text(
                          z?.cat ?? 'زوامل',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.greenDark,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        z?.title ?? 'اختر زاملاً من القائمة',
                        textAlign: TextAlign.center,
                        style: AppText.heroTitle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        z == null
                            ? ''
                            : '${toAr(z.date)} · المنشد عيسى الليث',
                        textAlign: TextAlign.center,
                        style: AppText.sub,
                      ),
                    ],
                  );
                },
              ),
              // فقاعات إيقاعية تنبض مع الصوت
              const Expanded(
                child: Center(
                  child: SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: SoundBubbles(),
                  ),
                ),
              ),
              // المؤشر
              StreamBuilder<Duration>(
                stream: player.positionStream,
                builder: (context, snapshot) {
                  final pos = snapshot.data ?? Duration.zero;
                  final total = player.duration.inMilliseconds;
                  final value = total == 0
                      ? 0.0
                      : (pos.inMilliseconds / total).clamp(0.0, 1.0);
                  return Column(
                    children: [
                      Slider(
                        value: value,
                        onChanged: total == 0
                            ? null
                            : (v) => player.seek(
                                Duration(
                                    milliseconds: (v * total).round()),
                              ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(formatDuration(pos), style: AppText.small),
                          Text(
                            formatDuration(player.duration),
                            style: AppText.small,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              // الأزرار
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RoundBtn(
                    icon: Icons.skip_previous,
                    size: 56,
                    onTap: player.previous,
                  ),
                  const SizedBox(width: 22),
                  ListenableBuilder(
                    listenable: player,
                    builder: (context, _) {
                      final playing = player.isPlaying;
                      return GestureDetector(
                        onTap: player.toggle,
                        child: Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.green.withOpacity(0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            playing ? Icons.pause : Icons.play_arrow,
                            color: const Color(0xFF0E1B2C),
                            size: 42,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 22),
                  _RoundBtn(
                    icon: Icons.skip_next,
                    size: 56,
                    onTap: player.next,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // السرعة
              ListenableBuilder(
                listenable: player,
                builder: (context, _) {
                  final s = player.speed;
                  return GestureDetector(
                    onTap: () {
                      final i = _speeds.indexWhere((x) => (x - s).abs() < 0.01);
                      final nxt = _speeds[(i + 1) % _speeds.length];
                      player.setSpeed(nxt);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.cardSoft,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.pillBorder),
                      ),
                      child: Text(
                        'السرعة ×${_fmt(s)}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.title,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmt(double s) =>
      s == s.roundToDouble() ? '${s.toInt()}' : '$s';
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _RoundBtn({required this.icon, required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.cardSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.title, size: size * 0.5),
      ),
    );
  }
}
