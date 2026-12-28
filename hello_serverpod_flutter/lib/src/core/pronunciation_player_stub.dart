import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'pronunciation_player.dart';

PronunciationPlayer createPlatformPronunciationPlayerImpl() =>
    _AudioPlayersFallbackPlayer();

/// Non-web / Dart VM fallback backed by `package:audioplayers`.
class _AudioPlayersFallbackPlayer implements PronunciationPlayer {
  AudioPlayer? _player;
  bool _disposed = false;

  AudioPlayer? _ensurePlayer() {
    if (_disposed) return null;
    if (_player != null) return _player;
    try {
      _player = AudioPlayer();
      return _player;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> play(String audioUrl, {String? word}) async {
    if (_disposed) return false;
    var trimmed = audioUrl.trim();
    if (trimmed.startsWith('//')) {
      trimmed = 'https:$trimmed';
    }
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return false;
    }

    try {
      final player = _ensurePlayer();
      if (player == null) return false;
      try {
        await player.stop();
      } catch (_) {}
      await player.play(UrlSource(trimmed));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    final player = _player;
    if (player == null || _disposed) return;
    try {
      await player.stop();
    } catch (_) {}
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    final player = _player;
    _player = null;
    if (player != null) {
      try {
        unawaited(player.dispose().catchError((Object _) {}));
      } catch (_) {}
    }
  }
}
