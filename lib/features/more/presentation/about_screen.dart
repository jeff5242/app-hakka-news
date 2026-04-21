import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('關於客新聞')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.xl),
            // Logo
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadius.large),
              ),
              child: const Center(
                child: Text(
                  '客',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              '客新聞',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'HAKKA NEWS',
              style: TextStyle(
                fontSize: 13,
                letterSpacing: 2,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'v1.0.0',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              '客新聞 App 由財團法人客家公共傳播基金會 (HPCF) '
              '委託牛奶創意股份有限公司開發，'
              '整合客家新聞、AI 客語播報、議題投票與講客廣播電台，'
              '致力於推廣客家文化與公共傳播。',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.8,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              '© 2026 財團法人客家公共傳播基金會',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
