import 'package:flutter/material.dart';

import '../screens/player_screen.dart';
import '../services/player_service.dart';
import '../theme/app_theme.dart';

/// مشغّل صغير يظهر أسفل الشاشة الرئيسية أثناء تشغيل الزامل
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    final track = player.trackNo;
    if (track == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PlayerScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        decoration: BoxDecoration(
          color: AppColors.cardSoft,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [AppColors.softShadow],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ListenableBuilder(
                  listenable: player,
                  builder: (context, _) {
                    final playing = player.isPlaying;
                    return GestureDetector(
                      onTap: player.toggle,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.green,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          playing ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListenableBuilder(
                        listenable: player,
                        builder: (context, _) {
                          final z = player.current;
                          return Text(
                            z == null ? '' : z.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: AppText.rowTitle,
                          );
                        },
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'المنشد عيسى الليث',
                        textAlign: TextAlign.right,
                        style: AppText.small,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_up,
                  color: AppColors.subtitle,
                  size: 28,
                ),
              ],
            ),
            const SizedBox(height: 10),
            StreamBuilder<Duration>(
              stream: player.positionStream,
              builder: (context, snapshot) {
                final pos = snapshot.data ?? Duration.zero;
                final total = player.duration.inMilliseconds;
                final value = total == 0
                    ? 0.0
                    : (pos.inMilliseconds / total).clamp(0.0, 1.0);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 4,
                    backgroundColor: AppColors.green.withOpacity(0.18),
                    valueColor: const AlwaysStoppedAnimation(AppColors.green),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
