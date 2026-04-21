import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/duration_formatter.dart';
import '../../domain/radio_program.dart';

class ProgramCard extends StatelessWidget {
  const ProgramCard({
    super.key,
    required this.program,
    this.isPlaying = false,
    this.onTap,
  });

  final RadioProgram program;
  final bool isPlaying;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: program.coverUrl,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          placeholder: (_, _) => Container(
            width: 56,
            height: 56,
            color: Colors.grey[200],
          ),
          errorWidget: (_, _, _) => Container(
            width: 56,
            height: 56,
            color: Colors.grey[200],
            child: const Icon(Icons.music_note, color: Colors.grey),
          ),
        ),
      ),
      title: Text(
        program.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        DurationFormatter.fromSeconds(program.durationSec),
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[500],
        ),
      ),
      trailing: isPlaying
          ? const Icon(Icons.equalizer, color: Color(0xFFF26522))
          : const Icon(Icons.play_circle_outline, color: Colors.grey),
    );
  }
}
