import 'package:flutter/material.dart';

import '../data/surahs.dart';
import '../services/player_service.dart';
import '../services/prefs_service.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import 'player_screen.dart';

/// شاشة المفضلة — السور التي علّمتها بالنجمة
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _play(BuildContext context, Surah surah) {
    PlayerService.instance.playSurah(surah.number);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PlayerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: ValueListenableBuilder<int>(
        valueListenable: PrefsService.favoritesVersion,
        builder: (context, _, __) {
          final numbers = PrefsService.favorites;
          if (numbers.isEmpty) {
            return const _EmptyState(
              icon: Icons.star_border,
              title: 'لا توجد سور مفضلة بعد',
              subtitle: 'اضغط النجمة بجانب أي سورة لإضافتها هنا',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: numbers.length,
            itemBuilder: (context, index) {
              final surah = surahs[numbers[index] - 1];
              return Container(
                margin: const EdgeInsets.only(bottom: 11),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [AppColors.cardShadow],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _play(context, surah),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFC9A227).withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              toAr(surah.number),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFE3C766),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'سورة ${surah.name}',
                                  textAlign: TextAlign.right,
                                  style: AppText.rowTitle,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${toAr(surah.ayahs)} آية • ${surah.typeLabel}',
                                  textAlign: TextAlign.right,
                                  style: AppText.small,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                PrefsService.toggleFavorite(surah.number),
                            icon: const Icon(
                              Icons.star,
                              color: Color(0xFFC9A227),
                              size: 26,
                            ),
                          ),
                          const Icon(
                            Icons.play_circle_fill,
                            color: AppColors.green,
                            size: 30,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.green.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: AppColors.green),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.title,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppText.sub,
            ),
          ],
        ),
      ),
    );
  }
}
