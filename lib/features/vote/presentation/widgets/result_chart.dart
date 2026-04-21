import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/poll.dart';

/// Horizontal bar chart showing vote results.
class ResultChart extends StatelessWidget {
  const ResultChart({
    super.key,
    required this.options,
    required this.totalVotes,
    this.votedOptionId,
  });

  final List<PollOption> options;
  final int totalVotes;
  final int? votedOptionId;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < options.length; i++) ...[
          _OptionBar(
            option: options[i],
            totalVotes: totalVotes,
            isVoted: options[i].id == votedOptionId,
          ),
          if (i < options.length - 1) const SizedBox(height: AppSpacing.md),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(
          '共 ${_formatNumber(totalVotes)} 人參與',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }

  static String _formatNumber(int n) {
    if (n >= 10000) return '${(n / 10000).toStringAsFixed(1)}萬';
    if (n >= 1000) {
      return n.toString().replaceAllMapped(
            RegExp(r'(\d)(?=(\d{3})+$)'),
            (m) => '${m[1]},',
          );
    }
    return n.toString();
  }
}

class _OptionBar extends StatelessWidget {
  const _OptionBar({
    required this.option,
    required this.totalVotes,
    required this.isVoted,
  });

  final PollOption option;
  final int totalVotes;
  final bool isVoted;

  @override
  Widget build(BuildContext context) {
    final percentage = totalVotes > 0
        ? (option.votes / totalVotes * 100)
        : 0.0;
    final fraction = totalVotes > 0 ? option.votes / totalVotes : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (isVoted)
              const Padding(
                padding: EdgeInsets.only(right: 4),
                child: Icon(Icons.check_circle, size: 16, color: AppColors.primary),
              ),
            Expanded(
              child: Text(
                option.text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isVoted ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isVoted ? AppColors.primary : Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: fraction),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation(
                  isVoted ? AppColors.primary : Colors.grey[400]!,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
