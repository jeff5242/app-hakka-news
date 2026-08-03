import 'dart:async';

import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../domain/news_article.dart';

class ReelVideoPlayer extends StatefulWidget {
  const ReelVideoPlayer({
    super.key,
    required this.article,
    required this.onTapContent,
  });

  final NewsArticle article;
  final VoidCallback onTapContent;

  @override
  State<ReelVideoPlayer> createState() => _ReelVideoPlayerState();
}

class _ReelVideoPlayerState extends State<ReelVideoPlayer> {
  late YoutubePlayerController _controller;
  StreamSubscription<YoutubePlayerValue>? _readySub;

  /// visibility 決定的「應該播放」意圖；播放器 ready 前先暫存。
  bool _shouldPlay = false;
  bool _playerReady = false;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (!mounted) return;
    // 涵蓋過半視為當前頁 → 播放；離開過半 → 暫停
    if (info.visibleFraction >= 0.6 && !_shouldPlay) {
      _shouldPlay = true;
      if (_playerReady) _controller.playVideo();
    } else if (info.visibleFraction <= 0.4 && _shouldPlay) {
      _shouldPlay = false;
      if (_playerReady) _controller.pauseVideo();
    }
  }

  @override
  void initState() {
    super.initState();
    final videoId = _extractYoutubeId(widget.article.videoUrl ?? '') ?? '';
    _controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: false,
        playsInline: true,
        enableCaption: false,
      ),
    );

    // cueVideoById 完成後 playerState 會離開 unknown，此時才能下播放指令
    _readySub = _controller.stream.listen((value) {
      if (_playerReady || value.playerState == PlayerState.unknown) return;
      _playerReady = true;
      if (_shouldPlay) _controller.playVideo();
    });
  }

  @override
  void dispose() {
    _readySub?.cancel();
    _controller.close();
    super.dispose();
  }

  String? _extractYoutubeId(String url) {
    final regExp = RegExp(
        r'.*(?:youtu.be\/|v\/|u\/\w\/|embed\/|shorts\/|watch\?v=|\&v=)([^#\&\?]*).*');
    final match = regExp.firstMatch(url);
    return (match != null && match.group(1)!.length == 11)
        ? match.group(1)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: ValueKey('reel-${widget.article.id}'),
      onVisibilityChanged: _onVisibilityChanged,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Video Player

        
        // Gradient overlay and content
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
              padding: const EdgeInsets.only(
                  left: 16, right: 16, top: 40, bottom: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.8),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  YoutubePlayer(
                    controller: _controller,
                    aspectRatio: 9 / 14,
                    // 垂直拖曳進全螢幕會攔截 Reel 的上下滑換頁手勢，必須關閉
                    enableFullScreenOnVerticalDrag: false,
                  ),
                  Text(
                    widget.article.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.article.excerpt,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
        ),
      ],
    );
  }
}
