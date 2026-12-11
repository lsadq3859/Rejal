import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// صفحة سياسة الخصوصية (تعمل دون إنترنت — نص قابل للتعديل من config)
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سياسة الخصوصية')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [AppColors.cardShadow],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    CircleIcon(Icons.shield_outlined),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'خصوصيتك أهم من كل شيء',
                        textAlign: TextAlign.right,
                        style: AppText.rowTitle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ..._paragraphWidgets,
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Center(child: VersionPill()),
        ],
      ),
    );
  }
}

final _paragraphWidgets = <Widget>[..._texts.map(_p)];

const _texts = <String>[
  'نُقدّر ثقتك في تطبيقنا، ونلتزم بخصوصيتك. توضح هذه السياسة كيفية تعاملنا '
      'مع بياناتك عند استخدامك لتطبيق القرآن الكريم.',
  '• لا نجمع أي بيانات شخصية: لا نطلب اسمك ولا بريدك الإلكتروني ولا موقعك '
      'الجغرافي، ولا نشغّل أي أدوات تتبّع أو إعلانات.',
  '• التفضيلات محلية فقط: المفضلة، موضع الاستماع الأخير، ولغة التطبيق تُحفظ '
      'على جهازك وحده، ولا تُرسل إلى أي خادم.',
  '• التلاوات تُبثّ من خادم mp3quran.net الرسمي، وقد يسجّل الخادم بيانات '
      'تقنية عامة (مثل عنوان IP) ضرورية لتقديم الخدمة وفق سياساته.',
  '• التحميلات تُخزَّن داخل مساحة التطبيق على جهازك، ويمكنك حذفها في أي وقت '
      'من شاشة «تحميلاتي».',
  '• المشاركة والتقييم: عند مشاركة التطبيق أو تقييمه، تُفتح صفحات متجر '
      'Google Play، وتخضع لسياسة المتجر الخاصة بها.',
  '• لأي استفسار أو ملاحظة حول الخصوصية، يسعدنا تواصلك معنا عبر البريد '
      'الموضّح في قسم «الإبلاغ عن مشكل».',
  'قد نحدّث هذه السياسة من وقت لآخر، وسيُنشر أي تعديل مهم داخل التطبيق.',
];

Widget _p(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: AppText.sub.copyWith(fontSize: 14.5, height: 1.7),
      ),
    );
