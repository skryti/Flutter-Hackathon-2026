import 'package:flutter/material.dart';

import 'client.dart';
import 'src/core/app_constants.dart';
import 'src/core/pronunciation_player.dart';
import 'src/data/vocabulary_repository.dart';
import 'src/shell/wordkeep_shell.dart';
import 'src/theme/lexicon_theme.dart';
import 'src/theme/lexicon_theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  final themeController = LexiconThemeController();
  runApp(
    WordkeepApp(
      repository: ServerpodVocabularyRepository(client),
      pronunciationPlayer: createPlatformPronunciationPlayer(),
      themeController: themeController,
    ),
  );
}

/// Root VocabExplore application widget.
///
/// Accepts optional [repository], [pronunciationPlayer], and [themeController]
/// overrides so widget tests can inject deterministic in-memory implementations.
class WordkeepApp extends StatefulWidget {
  const WordkeepApp({
    super.key,
    this.repository,
    this.pronunciationPlayer,
    this.themeController,
    this.forceDisableAnimations,
  });

  final VocabularyRepository? repository;
  final PronunciationPlayer? pronunciationPlayer;
  final LexiconThemeController? themeController;
  final bool? forceDisableAnimations;

  @override
  State<WordkeepApp> createState() => _WordkeepAppState();
}

class _WordkeepAppState extends State<WordkeepApp> {
  LexiconThemeController? _ownedThemeController;

  LexiconThemeController get _themeController =>
      widget.themeController ??
      (_ownedThemeController ??= LexiconThemeController(
        initialMonochrome: false,
      ));

  @override
  void dispose() {
    _ownedThemeController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveRepository =
        widget.repository ?? ServerpodVocabularyRepository(client);
    final effectivePlayer =
        widget.pronunciationPlayer ?? createPlatformPronunciationPlayer();

    return ListenableBuilder(
      listenable: _themeController,
      builder: (context, _) {
        final isMono = _themeController.isMonochrome;
        return MaterialApp(
          title: appName,
          debugShowCheckedModeBanner: false,
          theme: isMono ? LexiconTheme.darkMonochrome() : LexiconTheme.light(),
          themeAnimationDuration: widget.forceDisableAnimations == true
              ? Duration.zero
              : const Duration(milliseconds: 220),
          builder: (context, child) {
            if (child == null) return const SizedBox.shrink();
            if (widget.forceDisableAnimations == true) {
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
            themeController: _themeController,
            forceDisableAnimations: widget.forceDisableAnimations,
          ),
        );
      },
    );
  }
}
