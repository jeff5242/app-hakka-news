import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/paginated_result.dart';
import '../../../core/providers/core_providers.dart';
import '../data/radio_repository.dart';
import '../domain/radio_category.dart';
import '../domain/radio_program.dart';
import '../services/audio_player_service.dart';

// ---------------------------------------------------------------------------
// Repository
// ---------------------------------------------------------------------------

final radioRepositoryProvider = Provider<RadioRepository>((ref) {
  return HakkaRadioRepository(client: ref.read(radioApiClientProvider));
});

// ---------------------------------------------------------------------------
// Categories
// ---------------------------------------------------------------------------

final radioCategoriesProvider = FutureProvider<List<RadioCategory>>((ref) {
  return ref.read(radioRepositoryProvider).getCategories();
});

final onAirNowProvider = FutureProvider<Map<String, dynamic>?>((ref) {
  return ref.read(radioRepositoryProvider).getOnAirNow();
});

// ---------------------------------------------------------------------------
// Programs by category
// ---------------------------------------------------------------------------

final radioProgramsProvider = FutureProvider.family<
    PaginatedResult<RadioProgram>, int>((ref, categoryId) {
  return ref.read(radioRepositoryProvider).getProgramsByCategory(categoryId);
});

final radioProgramDetailProvider = FutureProvider.family<
    RadioProgram, int>((ref, programId) {
  return ref.read(radioRepositoryProvider).getProgramDetail(programId);
});

// ---------------------------------------------------------------------------
// Audio Player (global singleton)
// ---------------------------------------------------------------------------

final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = AudioPlayerService();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Streams the player state for reactive UI updates.
final radioPlayerStateProvider = StreamProvider<RadioPlayerState>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  // Emit current state first, then stream
  return service.stateStream;
});

/// Synchronous access to current player state.
final radioPlayerCurrentProvider = Provider<RadioPlayerState>((ref) {
  return ref.watch(radioPlayerStateProvider).valueOrNull ??
      ref.read(audioPlayerServiceProvider).state;
});

// ---------------------------------------------------------------------------
// Playback History (SharedPreferences — simple recent list)
// ---------------------------------------------------------------------------

class PlaybackHistoryEntry {
  const PlaybackHistoryEntry({
    required this.programId,
    required this.title,
    required this.coverUrl,
    this.lastPositionSec = 0,
    required this.lastPlayedAt,
  });

  final int programId;
  final String title;
  final String coverUrl;
  final int lastPositionSec;
  final DateTime lastPlayedAt;

  Duration get lastPosition => Duration(seconds: lastPositionSec);

  String _encode() => '$programId|$title|$coverUrl|$lastPositionSec|${lastPlayedAt.toIso8601String()}';

  static PlaybackHistoryEntry? _decode(String raw) {
    final parts = raw.split('|');
    if (parts.length < 5) return null;
    return PlaybackHistoryEntry(
      programId: int.tryParse(parts[0]) ?? 0,
      title: parts[1],
      coverUrl: parts[2],
      lastPositionSec: int.tryParse(parts[3]) ?? 0,
      lastPlayedAt: DateTime.tryParse(parts[4]) ?? DateTime.now(),
    );
  }
}

class PlaybackHistoryService {
  static const _key = 'playback_history';
  static const _maxEntries = 50;

  final SharedPreferences _prefs;

  PlaybackHistoryService(this._prefs);

  List<PlaybackHistoryEntry> getHistory() {
    final raw = _prefs.getStringList(_key) ?? [];
    return raw
        .map(PlaybackHistoryEntry._decode)
        .whereType<PlaybackHistoryEntry>()
        .toList();
  }

  Future<void> saveEntry(PlaybackHistoryEntry entry) async {
    final history = getHistory()
      ..removeWhere((e) => e.programId == entry.programId);
    history.insert(0, entry);
    if (history.length > _maxEntries) {
      history.removeRange(_maxEntries, history.length);
    }
    await _prefs.setStringList(
      _key,
      history.map((e) => e._encode()).toList(),
    );
  }

  int? getLastPosition(int programId) {
    final history = getHistory();
    final entry = history.where((e) => e.programId == programId).firstOrNull;
    return entry?.lastPositionSec;
  }
}

final playbackHistoryProvider = Provider<PlaybackHistoryService?>((ref) {
  // Will be initialized with SharedPreferences instance
  // For now return null — screens should handle null gracefully
  return null;
});
