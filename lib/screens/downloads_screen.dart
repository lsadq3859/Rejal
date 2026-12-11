import 'package:flutter/material.dart';

import '../data/surahs.dart';
import '../services/download_service.dart';
import '../services/player_service.dart';
import '../theme/app_theme.dart';
import 'player_screen.dart';

/// شاشة التحميلات — السور المحفوظة للاستماع دون إنترنت
class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  void _play(BuildContext context, Surah surah) {
    PlayerService.instance.playSurah(surah.number);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PlayerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dl = DownloadService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('تحميلاتي')),
      body: ListenableBuilder(
        listenable: dl,
        builder: (context, _) {
          final numbers = dl.files.keys.toList()..sort();
          if (numbers.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _OfflineBadge(),
                    SizedBox(height: 18),
                    Text(
                      'لا توجد تحميلات بعد',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.title,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'حمّل السور من فهرس السور للاستماع دون إنترنت',
                      textAlign: TextAlign.center,
                      style: AppText.sub,
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: numbers.length,
            itemBuilder: (context, index) {
              final number = numbers[index];
              final surah = surahs[number - 1];
              final size = dl.sizeLabel(number);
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
                              color: AppColors.green.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.download_done,
                              color: AppColors.greenDark,
                              size: 24,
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
                                  size.isEmpty
                                      ? 'جاهزة للاستماع دون إنترنت'
                                      : 'جاهزة • $size',
                                  textAlign: TextAlign.right,
                                  style: AppText.small,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _confirmDelete(context, dl, number),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.subtitle,
                              size: 24,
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

  void _confirmDelete(
    BuildContext context,
    DownloadService dl,
    int number,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف التحميل'),
        content: Text(
          'هل تريد حذف سورة ${surahs[number - 1].name} من التحميلات؟',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              dl.delete(number);
              Navigator.of(context).pop();
            },
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineBadge extends StatelessWidget {
  const _OfflineBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: AppColors.green.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.cloud_off_outlined,
        size: 44,
        color: AppColors.green,
      ),
    );
  }
}
