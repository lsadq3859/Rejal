import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../services/prefs_service.dart';
import '../theme/app_theme.dart';
import '../widgets/action_row.dart';
import '../widgets/common.dart';
import 'privacy_screen.dart';
import 'quick_actions_sheet.dart';

/// الشيت السفلي للإعدادات — مقيّض بارتفاع مريح حتى لا يغطي الشاشة
Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.76,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            const SizedBox(height: 14),
            Stack(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 60),
                  child: Column(
                    children: [
                      Text(
                        'الإعدادات',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: AppColors.title,
                          fontFamily: 'ArefRuqaa',
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'إدارة خيارات التطبيق',
                        textAlign: TextAlign.center,
                        style: AppText.sub,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 24),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // بطاقة تعريفية (حول التطبيق)
            GestureDetector(
              onTap: () => showAboutDialog(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [AppColors.cardShadow],
                ),
                child: const Row(
                  children: [
                    CircleIcon(Icons.info_outline),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConfig.developerName,
                            textAlign: TextAlign.right,
                            style: AppText.rowTitle,
                          ),
                          SizedBox(height: 3),
                          Text(
                            'الخصوصية، المشاركة، والتقييم',
                            textAlign: TextAlign.right,
                            style: AppText.sub,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8),
                    VersionPill(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  showQuickActionsSheet(context);
                },
                child: const Text(
                  'إجراءات سريعة',
                  textAlign: TextAlign.right,
                  style: AppText.section,
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...buildQuickActionRows(context),
            const SizedBox(height: 18),
            Center(
              child: Text(
                AppConfig.credits,
                textAlign: TextAlign.center,
                style: AppText.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.greenDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// بناء صفوف الإجراءات السريعة — تُستخدم في الإعدادات وشاشة الإجراءات
List<Widget> buildQuickActionRows(BuildContext context) {
  return [
    ActionRow(
      icon: Icons.language,
      title: 'لغة التطبيق',
      subtitle: 'اختر اللغة التي تناسبك',
      onTap: () => showLanguageSheet(context),
    ),
    ActionRow(
      icon: Icons.shield_outlined,
      title: 'سياسة الخصوصية',
      subtitle: 'شروط التطبيق وسياسةه',
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PrivacyScreen()),
        );
      },
    ),
    ActionRow(
      icon: Icons.alternate_email,
      title: 'التواصل معنا',
      subtitle: 'راسلنا عبر البريد الإلكتروني',
      trailing: const Icon(Icons.mail_outline, color: AppColors.subtitle),
      onTap: () => contactUs(context),
    ),
    ActionRow(
      icon: Icons.report_gmailerrorred_outlined,
      title: 'الإبلاغ عن مشكل',
      subtitle: 'راسلنا وساعدنا نحسّن التطبيق',
      trailing: const Icon(Icons.mail_outline, color: AppColors.subtitle),
      onTap: () => reportProblem(context),
    ),
    ActionRow(
      icon: Icons.share,
      title: 'مشاركة مع الأهدقاء',
      subtitle: 'شارك تجربتك مع هذا التطبيق',
      onTap: () {
        SharePlus.instance.share(ShareParams(text: AppConfig.shareText));
      },
    ),
    ActionRow(
      icon: Icons.flag_outlined,
      title: 'حول التطبيق',
      subtitle: 'معلومات التطبيق، الإصدار، وحقوق النشر',
      trailing: const VersionPill(),
      onTap: () => showAboutDialog(context),
    ),
  ];
}

/// فتح تطبيق البريد — يُستخدم في التواصل والإبلاغ
Future<void> _openMail(BuildContext context, String subject) async {
  final uri = Uri.parse(
    'mailto:${AppConfig.contactEmail}'
    '?subject=${Uri.encodeComponent(subject)}',
  );
  var opened = false;
  try {
    opened = await launchUrl(uri);
  } catch (_) {
    opened = false;
  }
  if (opened || !context.mounted) return;
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('التواصل معنا'),
      content: Text(
        'يرجى مراسلتنا على البريد الإلكتروني:\n${AppConfig.contactEmail}',
        textAlign: TextAlign.right,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('حسنًا'),
        ),
      ],
    ),
  );
}

/// فتح تطبيق البريد للإبلاغ عن مشكل
Future<void> reportProblem(BuildContext context) =>
    _openMail(context, 'إبلاغ عن مشكل — ${AppConfig.appName}');

/// فتح تطبيق البريد للتواصل
Future<void> contactUs(BuildContext context) =>
    _openMail(context, 'تواصل معنا — ${AppConfig.appName}');

/// معلومات التطبيق (نافذة مدمّجة الأبعاد)
void showAboutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.menu_book, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 12),
          const Text(
            AppConfig.appName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.title,
              fontFamily: 'ArefRuqaa',
            ),
          ),
          const SizedBox(height: 6),
          const VersionPill(),
          const SizedBox(height: 10),
          const Text(
            AppConfig.developerName,
            textAlign: TextAlign.center,
            style: AppText.rowTitle,
          ),
          const SizedBox(height: 6),
          Text(
            'الاستماع لتلاوات القرآن الكريم بصوت الشيخ\\n'
            'محمد صديق المنشاوي — رواية حفص عن عاصم',
            textAlign: TextAlign.center,
            style: AppText.sub,
          ),
          const SizedBox(height: 10),
          Text(
            '${AppConfig.credits}\\nجميع الحقوق محفوظة © ٢٠٢٦',
            textAlign: TextAlign.center,
            style: AppText.small,
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'إغلاق',
            style: TextStyle(
              color: AppColors.greenDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// شيت اختيار اللغة (مقيّض بارتفاع صغير)
Future<void> showLanguageSheet(BuildContext context) {
  const languages = ['العربية', 'English', 'اردو', 'Français', 'Türkçe'];
  return showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              const SizedBox(height: 14),
              const Text(
                'لغة التطبيق',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.title,
                  fontFamily: 'ArefRuqaa',
                ),
              ),
              const SizedBox(height: 6),
              const Text('اختر اللغة التي تناسبك', style: AppText.sub),
              const SizedBox(height: 14),
              ValueListenableBuilder<String>(
                valueListenable: PrefsService.language,
                builder: (context, current, _) {
                  return Column(
                    children: languages.map((lang) {
                      final selected = lang == current;
                      return ListTile(
                        onTap: () async {
                          await PrefsService.setLanguage(lang);
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('تم اختيار اللغة: $lang')),
                            );
                          }
                        },
                        title: Text(
                          lang,
                          textAlign: TextAlign.right,
                          style: AppText.rowTitle.copyWith(
                            color: selected
                                ? AppColors.greenDark
                                : AppColors.title,
                          ),
                        ),
                        trailing: selected
                            ? const Icon(Icons.check_circle,
                                color: AppColors.green)
                            : const Icon(Icons.circle_outlined,
                                color: AppColors.subtitle),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
