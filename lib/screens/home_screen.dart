import 'package:flutter/material.dart';

import '../data/surahs.dart';
import '../services/player_service.dart';
import '../services/prefs_service.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import '../widgets/library_card.dart';
import '../widgets/mini_player.dart';
import '../widgets/ornament.dart';
import 'duaa_screen.dart';
import 'favorites_screen.dart';
import 'downloads_screen.dart';
import 'player_screen.dart';
import 'settings_sheet.dart';
import 'surah_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  void _resume(BuildContext context) {
    PlayerService.instance.playSurah(
      PrefsService.lastSurah,
      startAt: Duration(milliseconds: PrefsService.lastPosMs),
    );
    _open(context, const PlayerScreen());
  }

  @override
  Widget build(BuildContext context) {
    final lastSurah = PrefsService.lastSurah;
    final lastPos = Duration(milliseconds: PrefsService.lastPosMs);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
          children: [
            const _Header(),
            const SizedBox(height: 16),
            _HeroCard(
              onResume: () => _resume(context),
              lastLabel:
                  'سورة ${surahs[lastSurah - 1].name} ${formatDuration(lastPos)}',
            ),
            const SizedBox(height: 22),
            _DuaaBanner(
              onTap: () => _open(context, const DuaaScreen()),
            ),
            const SizedBox(height: 26),
            Text(
              'مكتبتك القرآنية',
              textAlign: TextAlign.right,
              style: AppText.section,
            ),
            const SizedBox(height: 4),
            Text(
              'اختر ما تحب الاستماع إليه',
              textAlign: TextAlign.right,
              style: AppText.sub,
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.80,
              children: [
                LibraryCard(
                  title: 'القرآن الكريم بجودة ممتازة',
                  subtitle: 'الشيخ محمد صديق المنشاوي',
                  color: const Color(0xFFDCEBF6),
                  accent: const Color(0xFF4E93C6),
                  icon: Icons.music_note,
                  onTap: () => _open(context, const SurahListScreen()),
                ),
                LibraryCard(
                  title: 'القرآن الكريم بدون إنترنت',
                  subtitle: 'الشيخ محمد صديق المنشاوي',
                  color: const Color(0xFFF7EFD8),
                  accent: const Color(0xFFC9A227),
                  icon: Icons.library_music,
                  onTap: () => _open(context, const DownloadsScreen()),
                ),
                LibraryCard(
                  title: 'المفضلة',
                  subtitle: 'الشيخ محمد صديق المنشاوي',
                  color: const Color(0xFFF8E3E9),
                  accent: const Color(0xFFC6718D),
                  icon: Icons.star,
                  onTap: () => _open(context, const FavoritesScreen()),
                ),
                LibraryCard(
                  title: 'تحميلاتي',
                  subtitle: 'الشيخ محمد صديق المنشاوي',
                  color: const Color(0xFFE4F0DF),
                  accent: const Color(0xFF5E9B5E),
                  icon: Icons.download,
                  onTap: () => _open(context, const DownloadsScreen()),
                ),
                LibraryCard(
                  title: 'أكمل الاستماع',
                  subtitle: 'واصل من حيث توقفت',
                  color: const Color(0xFFDFF0EC),
                  accent: const Color(0xFF3FA894),
                  icon: Icons.star,
                  onTap: () => _resume(context),
                ),
                LibraryCard(
                  title: 'فهرس السور',
                  subtitle: '١١٤ سورة كاملة',
                  color: const Color(0xFFF6EFDF),
                  accent: AppColors.green,
                  icon: Icons.menu_book,
                  onTap: () => _open(context, const SurahListScreen()),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomSheet: ListenableBuilder(
        listenable: PlayerService.instance,
        builder: (context, _) {
          if (PlayerService.instance.surah == null) {
            return const SizedBox.shrink();
          }
          return const MiniPlayer();
        },
      ),
    );
  }
}

/// بانر «الأدعية» بعرض كامل فوق المكتبة
class _DuaaBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _DuaaBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE9F0EA),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.format_quote,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 13),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الأدعية والأذكار',
                        textAlign: TextAlign.right,
                        style: AppText.rowTitle,
                      ),
                      SizedBox(height: 3),
                      Text(
                        'الافتتاح، رمضان، العيد، والأيام — دون إنترنت',
                        textAlign: TextAlign.right,
                        style: AppText.small,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.green.withOpacity(0.35),
                    ),
                  ),
                  child: const Text(
                    'افتح',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الرئيسية', textAlign: TextAlign.right, style: AppText.screenTitle),
              const SizedBox(height: 4),
              Text(
                'أهلًا بك في رحاب القرآن',
                textAlign: TextAlign.right,
                style: AppText.sub.copyWith(fontSize: 15),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const _LanguagePill(),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => showSettingsSheet(context),
          child: Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [AppColors.cardShadow],
            ),
            child: const Icon(
              Icons.settings,
              color: AppColors.greenDark,
              size: 25,
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: PrefsService.language,
      builder: (context, lang, _) {
        return GestureDetector(
          onTap: () => showLanguageSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [AppColors.cardShadow],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E7A3E),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.language,
                    color: Colors.white,
                    size: 15,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  lang,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.title,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onResume;
  final String lastLabel;

  const _HeroCard({required this.onResume, required this.lastLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.heroStart, AppColors.heroEnd],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [AppColors.softShadow],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: StarOrnamentPainter()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.terracotta.withOpacity(0.4),
                          ),
                        ),
                        child: const Text(
                          'القرآن الكريم',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.title,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'استمع للقرآن بصوت محمد صديق المنشاوي',
                        textAlign: TextAlign.right,
                        style: AppText.heroTitle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'اختر السورة وأبدأ من حيث توقفت',
                        textAlign: TextAlign.right,
                        style: AppText.sub,
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: onResume,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.terracotta,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.terracotta.withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.replay,
                                color: Colors.white,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'متابعة آخر استماع',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    lastLabel,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 118,
                    height: 152,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Image.asset(
                      'assets/reciter.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
