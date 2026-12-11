import 'package:flutter/material.dart';

import '../data/duas.dart';
import '../theme/app_theme.dart';
import '../utils.dart';

/// شاشة الأدعية — فئات مرتبة حسب الوقت/المناسبة، تعمل دون إنترنت
class DuaaScreen extends StatelessWidget {
  const DuaaScreen({super.key});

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
                    '${toAr(total)} دعاءً مختارة من الكتاب والسنة — تعمل دون إنترنت',
                    textAlign: TextAlign.right,
                    style: AppText.sub.copyWith(color: AppColors.greenDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...duaCategories.map((category) => _CategorySection(category: category)),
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
