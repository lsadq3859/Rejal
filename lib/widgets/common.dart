import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../theme/app_theme.dart';

/// شريط السحب أعلى الشيتات السفلية
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 5,
        decoration: BoxDecoration(
          color: AppColors.handle,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

/// الدائرة الخضراء التي تحوي أيقونة الصف
class CircleIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;

  const CircleIcon(this.icon, {super.key, this.size = 46, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color ?? AppColors.green,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.48),
    );
  }
}

/// الشارة الدائرية للإصدار مثل: v3.1.0
class VersionPill extends StatelessWidget {
  final String text;
  const VersionPill({super.key, this.text = AppConfig.appVersion});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.green, width: 1.2),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.greenDark,
        ),
      ),
    );
  }
}

/// فتح رابط خارجي بأمان مع رسالة خطأ عند الفشل
Future<void> openUrl(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) {
    _showError(context);
    return;
  }
  try {
    final ok = await canLaunchUrl(uri);
    if (ok) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _showError(context);
    }
  } catch (_) {
    _showError(context);
  }
}

void _showError(BuildContext context) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('تعذّر فتح الرابط حاليًا')),
  );
}
