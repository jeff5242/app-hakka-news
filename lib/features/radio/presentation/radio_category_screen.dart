import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/error_state_widget.dart';
import '../providers/radio_providers.dart';
import 'widgets/program_card.dart';

class RadioCategoryScreen extends ConsumerWidget {
  const RadioCategoryScreen({
    super.key,
    required this.categoryId,
  });

  final int categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programsAsync = ref.watch(radioProgramsProvider(categoryId));
    final playerState = ref.watch(radioPlayerCurrentProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('節目列表')),
      body: programsAsync.when(
        data: (result) => ListView.separated(
          itemCount: result.items.length,
          separatorBuilder: (_, _) => const Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
          ),
          itemBuilder: (context, index) {
            final program = result.items[index];
            final isPlaying =
                playerState.currentProgram?.id == program.id &&
                    playerState.isPlaying;

            return ProgramCard(
              program: program,
              isPlaying: isPlaying,
              onTap: () {
                ref.read(audioPlayerServiceProvider).playProgram(
                      program,
                      playlist: result.items,
                      startIndex: index,
                    );
                context.push('/radio/player/${program.id}');
              },
            );
          },
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (_, _) => ErrorStateWidget(
          message: '節目載入失敗',
          onRetry: () => ref.invalidate(radioProgramsProvider(categoryId)),
        ),
      ),
    );
  }
}
