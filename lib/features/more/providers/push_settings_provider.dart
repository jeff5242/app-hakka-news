import 'package:flutter_riverpod/flutter_riverpod.dart';

class PushSettings {
  const PushSettings({
    this.breakingNews = true,
    this.newPoll = true,
    this.newProgram = true,
  });

  final bool breakingNews;
  final bool newPoll;
  final bool newProgram;

  PushSettings copyWith({
    bool? breakingNews,
    bool? newPoll,
    bool? newProgram,
  }) {
    return PushSettings(
      breakingNews: breakingNews ?? this.breakingNews,
      newPoll: newPoll ?? this.newPoll,
      newProgram: newProgram ?? this.newProgram,
    );
  }
}

class PushSettingsNotifier extends StateNotifier<PushSettings> {
  PushSettingsNotifier() : super(const PushSettings());

  void setBreakingNews(bool value) {
    state = state.copyWith(breakingNews: value);
    // TODO: FCM topic subscribe/unsubscribe
  }

  void setNewPoll(bool value) {
    state = state.copyWith(newPoll: value);
  }

  void setNewProgram(bool value) {
    state = state.copyWith(newProgram: value);
  }
}

final pushSettingsProvider =
    StateNotifierProvider<PushSettingsNotifier, PushSettings>((ref) {
  return PushSettingsNotifier();
});
