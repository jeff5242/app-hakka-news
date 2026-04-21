import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../widgets/category_tag.dart';
import '../../domain/poll.dart';

class VoteCard extends StatelessWidget {
  const VoteCard({
    super.key,
    required this.poll,
    this.onTap,
  });

  final Poll poll;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final daysLeft = poll.expiresAt.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CategoryTag(name: poll.category),
                  const Spacer(),
                  if (poll.hasVoted)
                    const Icon(Icons.check_circle,
                        size: 16, color: AppColors.primary),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                poll.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(Icons.people_outline, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    '${poll.totalVotes} 人參與',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    poll.isActive
                        ? (daysLeft > 0 ? '還有 $daysLeft 天' : '即將截止')
                        : '已結束',
                    style: TextStyle(
                      fontSize: 12,
                      color: poll.isActive ? Colors.grey[500] : AppColors.error,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
