import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Abstraction for playing word pronunciation audio clips across platforms
/// and deterministic widget tests.
abstract interface class PronunciationPlayer {
  /// Attempts to play [audioUrl].
  ///
  /// Returns `true` if playback started successfully, or `false` if [audioUrl]
  /// is invalid or playback failed (e.g. 404, Web CORS, missing plugin).
  Future<bool> play(String audioUrl);

  /// Stops any active pronunciation playback without throwing.
  Future<void> stop();

  /// Releases underlying audio resources cleanly.
  void dispose();
}

/// Production [PronunciationPlayer] backed by `package:audioplayers`.
///
/// Lazily initializes [AudioPlayer] inside defensive `try/catch` guards so
/// missing plugins, offline sockets, HTTP 404s, or browser CORS restrictions
/// never surface unhandled exceptions.
class AudioPlayersPronunciationPlayer implements PronunciationPlayer {
  AudioPlayersPronunciationPlayer({AudioPlayer Function()? playerFactory})
    : _playerFactory = playerFactory ?? AudioPlayer.new;

  final AudioPlayer Function() _playerFactory;
  AudioPlayer? _player;
  bool _disposed = false;

  AudioPlayer? _ensurePlayer() {
    if (_disposed) return null;
    final existing = _player;
    if (existing != null) return existing;
    try {
      final created = _playerFactory();
      _player = created;
      return created;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> play(String audioUrl) async {
    if (_disposed) return false;

    final trimmed = audioUrl.trim();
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
      } catch (_) {
        // Ignore stop errors before first playback.
      }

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
    } catch (_) {
      // Ignore stop errors on teardown or unsupported platforms.
    }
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
      } catch (_) {
        // Ignore synchronous dispose errors.
      }
    }
  }
}

/// Safe no-op [PronunciationPlayer] for widget tests and headless runs.
class NoopPronunciationPlayer implements PronunciationPlayer {
  NoopPronunciationPlayer({this.shouldSucceed = true});

  /// Controls whether [play] simulates a successful playback start for valid URLs.
  final bool shouldSucceed;

  /// Recorded URLs passed to [play].
  final List<String> playedUrls = <String>[];

  /// Number of times [stop] was invoked.
  int stopCount = 0;

  /// Whether [dispose] has been called.
  bool isDisposed = false;

  @override
  Future<bool> play(String audioUrl) async {
    if (isDisposed) return false;
    final trimmed = audioUrl.trim();
    if (trimmed.isEmpty) return false;
    playedUrls.add(trimmed);
    return shouldSucceed;
  }

  @override
  Future<void> stop() async {
    stopCount += 1;
  }

  @override
  void dispose() {
    isDisposed = true;
  }
}
