import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../data/duas.dart';
import '../theme/app_theme.dart';
import '../utils.dart';

/// شاشة الأدعية — فئات مرتبة حسب الوقت/المناسبة + أذكار صوتية، تعمل دون إنترنت
class DuaaScreen extends StatefulWidget {
  const DuaaScreen({super.key});

  @override
  State<DuaaScreen> createState() => _DuaaScreenState();
}

class _DuaaScreenState extends State<DuaaScreen> {
  final AudioPlayer _player = AudioPlayer();
  int? _playingIndex;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _busy = state.processingState == ProcessingState.buffering ||
            state.processingState == ProcessingState.loading;
        if (state.processingState == ProcessingState.completed) {
          _playingIndex = null;
        }
      });
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle(int index) async {
    if (_playingIndex == index) {
      if (_player.playing) {
        await _player.pause();
      } else {
        await _player.play();
      }
      return;
    }
    try {
      setState(() => _busy = true);
      await _player.setAsset(duaAudios[index].asset);
      if (!mounted) return;
      setState(() => _playingIndex = index);
      await _player.play();
    } catch (_) {
      if (mounted) {
        setState(() {
          _playingIndex = null;
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = duaCategories.fold<int>(0, (sum, c) => sum + c.items.length);
    return Scaffold(
      appBar: AppBar(title: const Text('الأدعية')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.green.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.offline_bolt, color: AppColors.greenDark),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${toAr(total)} دعاءً مختارة من الكتاب والسنة + ${toAr(duaAudios.length)} تسجيلات صوتية — كلها تعمل دون إنترنت',
                    textAlign: TextAlign.right,
                    style: AppText.sub.copyWith(color: AppColors.greenDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...duaCategories.map((category) => _CategorySection(category: category)),
          _AudioSection(
            playingIndex: _playingIndex,
            busy: _busy,
            onToggle: _toggle,
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final DuaaCategory category;
  const _CategorySection({required this.category});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: category.color,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(category.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      textAlign: TextAlign.right,
                      style: AppText.rowTitle.copyWith(fontSize: 18),
                    ),
                    Text(
                      '${category.subtitle} • ${toAr(category.items.length)}',
                      textAlign: TextAlign.right,
                      style: AppText.small,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (category.note != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF7E8C8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'ℹ ${category.note}',
                textAlign: TextAlign.right,
                style: AppText.small.copyWith(fontSize: 12.5),
              ),
            ),
          ],
          const SizedBox(height: 10),
          ...category.items.map((duaa) => _DuaaCard(duaa: duaa, color: category.color)),
        ],
      ),
    );
  }
}

class _DuaaCard extends StatelessWidget {
  final Duaa duaa;
  final Color color;

  const _DuaaCard({required this.duaa, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: BorderDirectional(
          start: BorderSide.none,
          end: BorderSide(color: color.withOpacity(0.55), width: 4),
        ),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            duaa.text,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 17.5,
              height: 2.0,
              fontWeight: FontWeight.w600,
              color: AppColors.title,
            ),
          ),
          if (duaa.note != null) ...[
            const SizedBox(height: 8),
            Text(
              duaa.note!,
              textAlign: TextAlign.right,
              style: AppText.small.copyWith(fontSize: 12.5, height: 1.6),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(Icons.menu_book, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                duaa.source,
                textAlign: TextAlign.right,
                style: AppText.small.copyWith(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// قسم الأذكار الصوتية — تشغيل مباشر من داخل التطبيق دون إنترنت
class _AudioSection extends StatelessWidget {
  final int? playingIndex;
  final bool busy;
  final ValueChanged<int> onToggle;

  const _AudioSection({
    required this.playingIndex,
    required this.busy,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.terracotta,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.graphic_eq, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أذكار بالصوت',
                      textAlign: TextAlign.right,
                      style: AppText.rowTitle.copyWith(fontSize: 18),
                    ),
                    Text(
                      'من برنامج رجال الله • ${toAr(duaAudios.length)} تسجيلات',
                      textAlign: TextAlign.right,
                      style: AppText.small,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF7E8C8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '🔊 تسجيلات صوتية من قناة تليجرام @Hassen_Al_hadi — تُشغَّل داخل التطبيق دون إنترنت',
              textAlign: TextAlign.right,
              style: AppText.small.copyWith(fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < duaAudios.length; i++)
            _AudioCard(
              audio: duaAudios[i],
              index: i,
              isPlaying: playingIndex == i,
              busy: busy && playingIndex == i,
              onTap: () => onToggle(i),
            ),
        ],
      ),
    );
  }
}

class _AudioCard extends StatelessWidget {
  final DuaaAudio audio;
  final int index;
  final bool isPlaying;
  final bool busy;
  final VoidCallback onTap;

  const _AudioCard({
    required this.audio,
    required this.index,
    required this.isPlaying,
    required this.busy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isPlaying ? AppColors.terracotta : AppColors.terracotta.withOpacity(0.35),
          width: isPlaying ? 1.8 : 1.2,
        ),
        boxShadow: const [AppColors.cardShadow],
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(26),
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: isPlaying ? AppColors.terracotta : AppColors.green,
                shape: BoxShape.circle,
              ),
              child: busy
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  audio.title,
                  textAlign: TextAlign.right,
                  style: AppText.rowTitle.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  '${audio.subtitle} • ${audio.source}',
                  textAlign: TextAlign.right,
                  style: AppText.small.copyWith(fontSize: 11.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Icon(
                Icons.schedule,
                size: 14,
                color: AppColors.subtitle,
              ),
              const SizedBox(height: 2),
              Text(
                audio.duration,
                style: AppText.small.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
