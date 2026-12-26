import 'package:flutter/material.dart';

import 'client.dart';
import 'src/core/app_constants.dart';
import 'src/core/pronunciation_player.dart';
import 'src/data/vocabulary_repository.dart';
import 'src/shell/wordkeep_shell.dart';
import 'src/theme/lexicon_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(
    WordkeepApp(
      repository: ServerpodVocabularyRepository(client),
      pronunciationPlayer: AudioPlayersPronunciationPlayer(),
    ),
  );
}

/// Root Wordkeep application widget.
///
/// Accepts optional [repository] and [pronunciationPlayer] overrides so widget
/// tests can inject deterministic in-memory implementations without opening
/// network sockets or platform audio plugins.
class WordkeepApp extends StatelessWidget {
  const WordkeepApp({
    super.key,
    this.repository,
    this.pronunciationPlayer,
    this.forceDisableAnimations,
  });

  final VocabularyRepository? repository;
  final PronunciationPlayer? pronunciationPlayer;
  final bool? forceDisableAnimations;

  @override
  Widget build(BuildContext context) {
    final effectiveRepository =
        repository ?? ServerpodVocabularyRepository(client);
    final effectivePlayer =
        pronunciationPlayer ?? AudioPlayersPronunciationPlayer();

    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: LexiconTheme.light(),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        if (forceDisableAnimations == true) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child,
          );
        }
        return child;
      },
      home: WordkeepShell(
        repository: effectiveRepository,
        pronunciationPlayer: effectivePlayer,
        forceDisableAnimations: forceDisableAnimations,
      ),
    );
  }
}
