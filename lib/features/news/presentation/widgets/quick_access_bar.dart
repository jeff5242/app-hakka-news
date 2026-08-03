import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

class QuickAccessBar extends StatelessWidget {
  const QuickAccessBar({
    super.key,
    required this.onLearnHakkaTap,
  });

  final VoidCallback onLearnHakkaTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildItem(
            context,
            icon: Icons.radio_outlined,
            label: '講客廣播',
            onTap: () => context.go('/home/radio'),
          ),
          _buildItem(
            context,
            icon: Icons.play_circle_outline,
            label: '影音',
            onTap: () => context.go('/home/video'),
          ),
          _buildItem(
            context,
            icon: Icons.school_outlined,
            label: '學客語',
            onTap: onLearnHakkaTap,
          ),
          _buildItem(
            context,
            icon: Icons.favorite_outline,
            label: '捐款',
            onTap: () async {
              final url = Uri.parse('https://www.hpcf.tw/donate');
              if (await canLaunchUrl(url)) {
                await launchUrl(url);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    const primaryColor = AppColors.primary;
    
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: primaryColor, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
