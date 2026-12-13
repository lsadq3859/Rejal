import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../data/zawamil.dart';
import '../services/catalog_service.dart';
import '../services/io/io_helper.dart' as io;
import '../services/player_service.dart';
import '../services/prefs_service.dart';
import '../services/sync_service.dart';
import '../theme/app_theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/mini_player.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  String _cat = 'الكل';
  String _q = '';

  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    CatalogService.instance.list.addListener(_onCatalogChanged);
    // تحديث تلقائي عند فتح التطبيق — ويصل الجديد فور توفر الإنترنت
    WidgetsBinding.instance.addPostFrameCallback((_) => SyncService.autoSync());
    // وفحص دوري كل3 دقائق وهو مفتوح
    _syncTimer = Timer.periodic(
      const Duration(minutes: 3),
      (_) => SyncService.autoSync(),
    );
  }

  void _onCatalogChanged() => setState(() {});

  @override
  void dispose() {
    _syncTimer?.cancel();
    CatalogService.instance.list.removeListener(_onCatalogChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) SyncService.autoSync();
  }

  static const _cats = ['الكل', 'جديد', 'قديم', 'حماسي', 'ديني', 'المولد النبوي'];

  /// تطابق التصنيف المخزَّن مع اسم الشريحة المعروض
  static String _storedOf(String chip) => switch (chip) {
        'حماسي' => 'حماس',
        'المولد النبوي' => 'مولد',
        _ => chip,
      };

  List<Zamil> get _filtered {
    final stored = _storedOf(_cat);
    return CatalogService.instance.list.value.where((z) {
      final okCat = _cat == 'الكل' || z.cat == stored;
      final okQ = _q.isEmpty || z.title.contains(_q);
      return okCat && okQ;
    }).toList();
  }

  int _countOf(String chip) {
    final all = CatalogService.instance.list.value;
    if (chip == 'الكل') return all.length;
    final stored = _storedOf(chip);
    return all.where((z) => z.cat == stored).length;
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  void _resume() {
    PlayerService.instance.playAt(
      PrefsService.lastTrack,
      startAt: Duration(milliseconds: PrefsService.lastPosMs),
    );
    _open(const PlayerScreen());
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                children: [
                  const _Header(),
                  const SizedBox(height: 14),
                  _HeroCard(onResume: _resume),
                  const SizedBox(height: 20),
                  // ---------- البحث ----------
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.pillBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search,
                            color: AppColors.subtitle, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _q = v.trim()),
                            style: const TextStyle(
                              color: AppColors.title,
                              fontFamily: 'Tajawal',
                              fontSize: 15,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: 'ابحث عن زامل…',
                              hintStyle: TextStyle(
                                color: AppColors.subtitle,
                                fontFamily: 'Tajawal',
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                        ),
                        if (_q.isNotEmpty)
                          GestureDetector(
                            onTap: () => setState(() => _q = ''),
                            child: const Icon(Icons.close,
                                color: AppColors.subtitle, size: 20),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // ---------- التصنيفات ----------
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _cats.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final cat = _cats[i];
                        final selected = _cat == cat;
                        return GestureDetector(
                          onTap: () => setState(() => _cat = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.green
                                  : AppColors.cardSoft,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: selected
                                    ? AppColors.green
                                    : AppColors.pillBorder,
                              ),
                            ),
                            child: Text(
                              '${cat} (${toAr(_countOf(cat))})',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Tajawal',
                                color: selected
                                    ? const Color(0xFF0E1B2C)
                                    : AppColors.title,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${toAr(list.length)} زاملاً',
                        style: AppText.sub,
                      ),
                      Text(
                        'يعمل بدون إنترنت',
                        style: AppText.small.copyWith(
                          color: AppColors.greenDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Text(
                        'لا توجد نتائج',
                        textAlign: TextAlign.center,
                        style: AppText.sub,
                      ),
                    ),
                ],
              ),
            ),
            // ---------- القائمة ----------
            Expanded(
              child: list.isEmpty
                  ? const SizedBox.shrink()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      itemCount: list.length + 1,
                      itemBuilder: (context, i) {
                        if (i == list.length) return const _CreditsFooter();
                        return _TrackRow(zamil: list[i], list: list, index: i);
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomSheet: ListenableBuilder(
        listenable: PlayerService.instance,
        builder: (context, _) {
          if (PlayerService.instance.trackNo == null) {
            return const SizedBox.shrink();
          }
          return const MiniPlayer();
        },
      ),
    );
  }
}

/// صف زامل واحد
class _TrackRow extends StatelessWidget {
  final Zamil zamil;
  final List<Zamil> list;
  final int index;

  const _TrackRow({required this.zamil, required this.list, required this.index});

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final active = player.trackNo == zamil.n;
        final playing = active && player.isPlaying;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (active) {
              player.toggle();
            } else {
              player.playList(list, index);
            }
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: active ? AppColors.cardSoft : AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: active ? AppColors.green : Colors.transparent,
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.green
                        : AppColors.heroStart,
                    shape: BoxShape.circle,
                  ),
                  child: playing
                      ? const Icon(Icons.pause,
                          color: Colors.white, size: 20)
                      : Text(
                          toAr(zamil.n),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Tajawal',
                            fontSize: 13.5,
                            color:
                                active ? const Color(0xFF0E1B2C) : AppColors.greenDark,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        zamil.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: AppText.rowTitle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${toAr(zamil.date)} · ${zamil.cat}',
                        textAlign: TextAlign.right,
                        style: AppText.small,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  active ? Icons.graphic_eq : Icons.music_note,
                  color: active ? AppColors.greenDark : AppColors.subtitle,
                  size: 22,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


/// تذييل: إعداد وتطوير صادق الظاهري
class _CreditsFooter extends StatelessWidget {
  const _CreditsFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Column(
        children: [
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppColors.green.withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'إعداد وتطوير صادق الظاهري',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.greenDark,
              fontFamily: 'Tajawal',
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'تطبيق صوت الليث · ${AppConfig.appVersion}',
            textAlign: TextAlign.center,
            style: AppText.small,
          ),
        ],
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
              Text('صوت الليث',
                  textAlign: TextAlign.right, style: AppText.screenTitle),
              const SizedBox(height: 4),
              Text(
                'زوامل المنشد عيسى الليث — أرشيف كامل',
                textAlign: TextAlign.right,
                style: AppText.sub.copyWith(fontSize: 15),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => _showExtras(context),
          child: Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
              boxShadow: [AppColors.cardShadow],
            ),
            child: const Icon(
              Icons.add,
              color: Color(0xFF0E1B2C),
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => _showInfo(context),
          child: Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [AppColors.cardShadow],
            ),
            child: const Icon(
              Icons.info_outline,
              color: AppColors.greenDark,
              size: 25,
            ),
          ),
        ),
      ],
    );
  }

  /// ورقة الإضافات والتحديث: تحديث يدوي + إضافة من الجهاز
  static void _showExtras(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            const SizedBox(height: 14),
            Text('الإضافات والتحديث', style: AppText.section),
            const SizedBox(height: 6),
            Text(
              'يتحدّث التطبيق تلقائياً عند فتح الإنترنت — أو حدّث الآن يدوياً.',
              style: AppText.small,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: Listenable.merge(
                  [SyncService.busy, SyncService.status]),
              builder: (context, _) {
                final busy = SyncService.busy.value;
                return _Tile(
                  icon: Icons.cloud_sync_outlined,
                  title: 'تحديث الآن من الإنترنت',
                  subtitle: SyncService.status.value,
                  busy: busy,
                  onTap: busy
                      ? null
                      : () async {
                          final n = await SyncService.sync();
                          if (!sheetContext.mounted) return;
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            SnackBar(
                              content: Text(n > 0
                                  ? 'تمت إضافة ${toAr(n)} زامل جديد ✓'
                                  : SyncService.status.value),
                            ),
                          );
                        },
                );
              },
            ),
            const SizedBox(height: 10),
            _Tile(
              icon: Icons.add_circle_outline,
              title: 'إضافة زامل من جهازك',
              subtitle: kIsWeb
                  ? 'متاحة في نسخة الجوال'
                  : 'محلي على جهازك فقط — لا يظهر لغيرك',
              onTap: kIsWeb
                  ? null
                  : () {
                      Navigator.of(sheetContext).pop();
                      _pickLocal(context);
                    },
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  /// إضافة ملف صوتي من الجهاز إلى القائمة
  static Future<void> _pickLocal(BuildContext context) async {
    try {
      final results = await FilePicker.pickFiles(type: FileType.audio);
      if (results.isEmpty) return;
      final picked = results.first;

      final bytes = await picked.readAsBytes();
      final path = await io.saveBytes('local', picked.name, bytes);
      if (path.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذّر حفظ الملف')),
          );
        }
        return;
      }
      final title = picked.name
          .replaceAll(
            RegExp(r'\.(mp3|m4a|wav|aac|ogg|flac)$', caseSensitive: false),
            '',
          )
          .trim();
      final date = DateTime.now().toIso8601String().substring(0, 10);
      await CatalogService.instance.add(
        Zamil(CatalogService.instance.reserveN(), title, 'جديد', date, path),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تمت إضافة «$title» إلى القائمة ✓')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّرت الإضافة — حاول مجدداً')),
        );
      }
    }
  }

  static void _showInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('صوت الليث'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الإصدار ${AppConfig.appVersion}'),
            const SizedBox(height: 6),
            Text('زوامل المنشد عيسى الليث — تعمل بدون إنترنت ويتحدّث تلقائياً عند الاتصال.'),
            const SizedBox(height: 6),
            Text(AppConfig.credits),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () =>
                SharePlus.instance.share(ShareParams(text: AppConfig.shareText)),
            icon: const Icon(Icons.share, size: 18),
            label: const Text('مشاركة'),
          ),
          TextButton.icon(
            onPressed: () => openUrl(
              context,
              'mailto:${AppConfig.contactEmail}?subject=${Uri.encodeComponent('تطبيق صوت الليث')}',
            ),
            icon: const Icon(Icons.mail_outline, size: 18),
            label: const Text('تواصل'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onResume;
  const _HeroCard({required this.onResume});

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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.terracotta.withOpacity(0.4),
                        ),
                      ),
                      child: const Text(
                        'المنشد عيسى الليث',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.title,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${toAr(CatalogService.instance.list.value.length)} زاملاً',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0E1B2C),
                          fontFamily: 'Tajawal',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'زوامل الليث كاملة في تطبيقك',
                  textAlign: TextAlign.right,
                  style: AppText.heroTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  'اختر الزامل وابدأ — بلا إنترنت وبجودة عالية',
                  textAlign: TextAlign.right,
                  style: AppText.sub,
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: onResume,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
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
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.play_arrow, color: Colors.white, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'ابدأ الاستماع',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 112,
            height: 142,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.green, width: 2.5),
              boxShadow: const [AppColors.softShadow],
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              'assets/issa.jpg',
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}

/// صف داخل ورقة الإضافات
class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool busy;

  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.pillBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.cardSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.greenDark, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.rowTitle),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppText.small, maxLines: 2),
                ],
              ),
            ),
            const SizedBox(width: 8),
            busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.green,
                    ),
                  )
                : Icon(
                    onTap == null
                        ? Icons.info_outline
                        : Icons.chevron_left,
                    color: AppColors.subtitle,
                    size: 22,
                  ),
          ],
        ),
      ),
    );
  }
}
