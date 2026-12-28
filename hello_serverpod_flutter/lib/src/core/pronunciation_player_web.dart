import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'pronunciation_player.dart';

PronunciationPlayer createPlatformPronunciationPlayerImpl() =>
    _WebPronunciationPlayer();

/// Web-native 2-tier pronunciation player built on `package:web` (no deprecated
/// `dart:html` or `audioplayers` web quirks):
///
/// 1. **Tier 1 (Real dictionary audio):** Normalizes `//` → `https:` and plays
///    the MP3/WAV via HTML5 `Audio(url)` with a `2.0s` startup timeout and
///    error listener.
/// 2. **Tier 2 (Automatic TTS fallback):** If `audioUrl` is missing/empty OR
///    Tier 1 fails/errors/times out, speaks [word] immediately via
///    `window.speechSynthesis` (cancelling stuck queues and resuming if paused).
class _WebPronunciationPlayer implements PronunciationPlayer {
  web.HTMLAudioElement? _activeAudio;
  bool _disposed = false;

  @override
  Future<bool> play(String audioUrl, {String? word}) async {
    if (_disposed) return false;
    await stop();

    final normalizedUrl = _normalizeAudioUrl(audioUrl);
    final trimmedWord = word?.trim() ?? '';

    if (normalizedUrl != null) {
      final playedMp3 = await _tryPlayAudioUrl(normalizedUrl);
      if (playedMp3) return true;
    }

    if (trimmedWord.isNotEmpty) {
      return _trySpeakWithSpeechSynthesis(trimmedWord);
    }

    return false;
  }

  Future<bool> _tryPlayAudioUrl(String url) async {
    final completer = Completer<bool>();
    final audio = web.HTMLAudioElement()
      ..src = url
      ..preload = 'auto';
    _activeAudio = audio;

    void resolve(bool value) {
      if (!completer.isCompleted) {
        completer.complete(value);
      }
    }

    final timer = Timer(const Duration(milliseconds: 2000), () {
      if (!completer.isCompleted) {
        try {
          audio.pause();
        } catch (_) {}
        resolve(false);
      }
    });

    final errorListener = ((web.Event _) {
      timer.cancel();
      resolve(false);
    }).toJS;
    final playingListener = ((web.Event _) {
      timer.cancel();
      resolve(true);
    }).toJS;

    audio.addEventListener('error', errorListener);
    audio.addEventListener('playing', playingListener);

    try {
      await audio.play().toDart;
      timer.cancel();
      resolve(true);
    } catch (_) {
      timer.cancel();
      resolve(false);
    } finally {
      audio.removeEventListener('error', errorListener);
      audio.removeEventListener('playing', playingListener);
    }

    final started = await completer.future;
    if (!started && identical(_activeAudio, audio)) {
      _activeAudio = null;
    }
    return started;
  }

  bool _trySpeakWithSpeechSynthesis(String word) {
    try {
      final synth = web.window.speechSynthesis;
      // Clear stuck Chrome queues and wake paused synthesis engines.
      synth.cancel();
      if (synth.paused) {
        synth.resume();
      }

      final utterance = web.SpeechSynthesisUtterance(word)
        ..lang = 'en-US'
        ..rate = 0.9
        ..pitch = 1.0;

      // Best-effort English voice selection without blocking if empty.
      final voices = synth.getVoices().toDart;
      web.SpeechSynthesisVoice? preferred;
      for (final voice in voices) {
        final lang = voice.lang.toLowerCase();
        if (lang == 'en-us' || lang == 'en-gb') {
          preferred = voice;
          break;
        }
        if (preferred == null && lang.startsWith('en')) {
          preferred = voice;
        }
      }
      if (preferred != null) {
        utterance.voice = preferred;
      }

      synth.speak(utterance);
      return true;
    } catch (_) {
      return false;
    }
  }

  String? _normalizeAudioUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('//')) {
      trimmed = 'https:$trimmed';
    } else if (trimmed.startsWith('http://')) {
      trimmed = 'https://${trimmed.substring(7)}';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return null;
    }
    return trimmed;
  }

  @override
  Future<void> stop() async {
    final audio = _activeAudio;
    _activeAudio = null;
    if (audio != null) {
      try {
        audio.pause();
        audio.currentTime = 0;
      } catch (_) {}
    }
    try {
      web.window.speechSynthesis.cancel();
    } catch (_) {}
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(stop());
  }
}
