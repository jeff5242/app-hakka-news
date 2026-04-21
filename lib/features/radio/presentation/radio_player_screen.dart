import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/duration_formatter.dart';
import '../providers/radio_providers.dart';

class RadioPlayerScreen extends ConsumerWidget {
  const RadioPlayerScreen({
    super.key,
    required this.programId,
  });

  final int programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(radioPlayerCurrentProvider);
    final service = ref.read(audioPlayerServiceProvider);
    final program = playerState.currentProgram;

    if (program == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('沒有正在播放的節目')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1A2634),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('播放器', style: TextStyle(fontSize: 14)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            children: [
              const Spacer(),

              // Cover art
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.large),
                child: CachedNetworkImage(
                  imageUrl: program.coverUrl,
                  width: 240,
                  height: 240,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Container(
                    width: 240,
                    height: 240,
                    color: Colors.grey[800],
                    child: const Icon(
                      Icons.music_note,
                      size: 64,
                      color: Colors.grey,
                    ),
                  ),
                  errorWidget: (_, _, _) => Container(
                    width: 240,
                    height: 240,
                    color: Colors.grey[800],
                    child: const Icon(
                      Icons.music_note,
                      size: 64,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Title + description
              Text(
                program.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                program.description,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                ),
              ),

              const Spacer(),

              // Progress slider
              SliderTheme(
                data: SliderThemeData(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 14,
                  ),
                  activeTrackColor: AppColors.primary,
                  inactiveTrackColor: Colors.white24,
                  thumbColor: AppColors.primary,
                  overlayColor: AppColors.primary.withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: playerState.position.inMilliseconds.toDouble(),
                  max: playerState.duration.inMilliseconds > 0
                      ? playerState.duration.inMilliseconds.toDouble()
                      : 1.0,
                  onChanged: (value) {
                    service.seek(Duration(milliseconds: value.toInt()));
                  },
                ),
              ),

              // Time labels
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DurationFormatter.format(playerState.position),
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      DurationFormatter.format(playerState.duration),
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Previous
                  IconButton(
                    icon: Icon(
                      Icons.skip_previous_rounded,
                      color: playerState.hasPrevious
                          ? Colors.white
                          : Colors.white24,
                      size: 36,
                    ),
                    onPressed:
                        playerState.hasPrevious ? service.skipPrevious : null,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Rewind 15s
                  IconButton(
                    icon: const Icon(
                      Icons.replay_10,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: service.seekBackward,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  // Play/Pause
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                        playerState.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                      onPressed: service.togglePlayPause,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  // Forward 15s
                  IconButton(
                    icon: const Icon(
                      Icons.forward_10,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: service.seekForward,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Next
                  IconButton(
                    icon: Icon(
                      Icons.skip_next_rounded,
                      color: playerState.hasNext
                          ? Colors.white
                          : Colors.white24,
                      size: 36,
                    ),
                    onPressed: playerState.hasNext ? service.skipNext : null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Speed selector
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [1.0, 1.25, 1.5, 2.0].map((speed) {
                  final isSelected = playerState.playbackSpeed == speed;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => service.setSpeed(speed),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.white12,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${speed}x',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
