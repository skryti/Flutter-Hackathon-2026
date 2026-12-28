import 'pronunciation_player_stub.dart'
    if (dart.library.js_interop) 'pronunciation_player_web.dart';

/// Abstraction for playing word pronunciation audio clips across platforms
/// with automatic spoken TTS fallback when dictionary audio is missing or fails.
abstract interface class PronunciationPlayer {
  /// Attempts to play [audioUrl] (normalized to HTTPS), falling back
  /// automatically to browser Text-to-Speech speaking [word] if [audioUrl] is
  /// empty, blocked, 404, or times out.
  ///
  /// Returns `true` if either real audio or TTS playback started successfully.
  Future<bool> play(String audioUrl, {String? word});

  /// Stops any active pronunciation audio or TTS playback without throwing.
  Future<void> stop();

  /// Releases underlying audio resources cleanly.
  void dispose();
}

/// Creates the best [PronunciationPlayer] for the current platform:
/// - **Web:** 2-tier HTML5 `Audio` + automatic `window.speechSynthesis` fallback.
/// - **Non-web / VM:** `audioplayers` implementation.
PronunciationPlayer createPlatformPronunciationPlayer() =>
    createPlatformPronunciationPlayerImpl();

/// Backwards-compatible alias that uses the resilient 2-tier platform player.
class AudioPlayersPronunciationPlayer implements PronunciationPlayer {
  AudioPlayersPronunciationPlayer()
    : _delegate = createPlatformPronunciationPlayer();

  final PronunciationPlayer _delegate;

  @override
  Future<bool> play(String audioUrl, {String? word}) =>
      _delegate.play(audioUrl, word: word);

  @override
  Future<void> stop() => _delegate.stop();

  @override
  void dispose() => _delegate.dispose();
}

/// Safe no-op [PronunciationPlayer] for widget tests and headless runs.
class NoopPronunciationPlayer implements PronunciationPlayer {
  NoopPronunciationPlayer({this.shouldSucceed = true});

  /// Controls whether [play] simulates a successful playback start.
  final bool shouldSucceed;

  /// Recorded URLs passed to [play].
  final List<String> playedUrls = <String>[];

  /// Recorded words passed to [play].
  final List<String> playedWords = <String>[];

  /// Number of times [stop] was invoked.
  int stopCount = 0;

  /// Whether [dispose] has been called.
  bool isDisposed = false;

  @override
  Future<bool> play(String audioUrl, {String? word}) async {
    if (isDisposed) return false;
    final trimmedUrl = audioUrl.trim();
    final trimmedWord = word?.trim() ?? '';
    if (trimmedUrl.isEmpty && trimmedWord.isEmpty) return false;
    if (trimmedUrl.isNotEmpty) playedUrls.add(trimmedUrl);
    if (trimmedWord.isNotEmpty) playedWords.add(trimmedWord);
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
