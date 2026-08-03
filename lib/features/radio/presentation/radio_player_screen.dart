import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/duration_formatter.dart';
import '../domain/radio_program.dart';
import '../providers/radio_providers.dart';

class RadioPlayerScreen extends ConsumerWidget {
  const RadioPlayerScreen({
    super.key,
    required this.programId,
  });

  final int programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programAsync = ref.watch(radioProgramDetailProvider(programId));

    return Scaffold(
      backgroundColor: const Color(0xFF1A2634),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('節目詳情', style: TextStyle(fontSize: 14)),
        centerTitle: true,
      ),
      body: programAsync.when(
        data: (detail) {
          return _buildContent(context, ref, detail);
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) => Center(child: Text('載入失敗: $err', style: const TextStyle(color: Colors.white))),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, RadioProgram detail) {
    final playerState = ref.watch(radioPlayerCurrentProvider);
    final service = ref.read(audioPlayerServiceProvider);
    
    // Determine which episode to show in the player header
    final episodes = detail.episodes;
    // We check if any episode of this program is playing by checking if currentProgram exists in our list
    final isAnyEpisodePlaying = playerState.currentProgram != null && 
        episodes.any((e) => e.id == playerState.currentProgram?.id.toString() || e.mp3Url == playerState.currentProgram?.mp3Url);
    
    final currentOrLatest = isAnyEpisodePlaying ? playerState.currentProgram! : (episodes.isNotEmpty ? episodes.first.toProgram() : detail);

    return SafeArea(
      child: Column(
        children: [
          // Header Player
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.md),
                // Cover art
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  child: CachedNetworkImage(
                    imageUrl: currentOrLatest.coverUrl.isNotEmpty ? currentOrLatest.coverUrl : detail.coverUrl,
                    width: 160,
                    height: 160,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(width: 160, height: 160, color: Colors.grey[800], child: const Icon(Icons.music_note, size: 48, color: Colors.grey)),
                    errorWidget: (_, _, _) => Container(width: 160, height: 160, color: Colors.grey[800], child: const Icon(Icons.music_note, size: 48, color: Colors.grey)),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Title + description
                Text(
                  currentOrLatest.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  currentOrLatest.description.isNotEmpty ? currentOrLatest.description : detail.title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),

                if (isAnyEpisodePlaying) ...[
                  const SizedBox(height: AppSpacing.md),
                  // Progress slider
                  SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: AppColors.primary,
                      overlayColor: AppColors.primary.withValues(alpha: 0.2),
                    ),
                    child: Slider(
                      value: playerState.position.inMilliseconds.toDouble(),
                      max: playerState.duration.inMilliseconds > 0 ? playerState.duration.inMilliseconds.toDouble() : 1.0,
                      onChanged: (value) => service.seek(Duration(milliseconds: value.toInt())),
                    ),
                  ),

                  // Time labels
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(DurationFormatter.format(playerState.position), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        Text(DurationFormatter.format(playerState.duration), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(Icons.skip_previous_rounded, color: playerState.hasPrevious ? Colors.white : Colors.white24, size: 36),
                        onPressed: playerState.hasPrevious ? service.skipPrevious : null,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton(
                        icon: const Icon(Icons.replay_10, color: Colors.white, size: 32),
                        onPressed: service.seekBackward,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        child: IconButton(
                          icon: Icon(playerState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 32),
                          onPressed: service.togglePlayPause,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      IconButton(
                        icon: const Icon(Icons.forward_10, color: Colors.white, size: 32),
                        onPressed: service.seekForward,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton(
                        icon: Icon(Icons.skip_next_rounded, color: playerState.hasNext ? Colors.white : Colors.white24, size: 36),
                        onPressed: playerState.hasNext ? service.skipNext : null,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          // Episode List
          Expanded(
            child: episodes.isEmpty
                ? const Center(child: Text('目前沒有單集', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    itemCount: episodes.length,
                    itemBuilder: (context, index) {
                      final ep = episodes[index];
                      final isThisEpPlaying = playerState.currentProgram != null && 
                          (playerState.currentProgram!.id.toString() == ep.id || playerState.currentProgram!.mp3Url == ep.mp3Url);
                      
                      return ListTile(
                        onTap: () {
                          service.playProgram(
                            ep.toProgram(),
                            playlist: episodes.map((e) => e.toProgram()).toList(),
                            startIndex: index,
                          );
                        },
                        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xs),
                        title: Text(
                          ep.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isThisEpPlaying ? AppColors.primary : Colors.white,
                            fontWeight: isThisEpPlaying ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(
                          ep.fileDatetime,
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                        trailing: isThisEpPlaying
                            ? (playerState.isPlaying ? const Icon(Icons.equalizer, color: AppColors.primary) : const Icon(Icons.pause, color: AppColors.primary))
                            : const Icon(Icons.play_circle_outline, color: Colors.white54),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
