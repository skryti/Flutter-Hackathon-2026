import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_serverpod/src/core/pronunciation_player.dart';
import 'package:hello_serverpod/src/theme/lexicon_theme.dart';
import 'package:hello_serverpod/src/widgets/auth_sheet.dart';
import 'package:hello_serverpod_client/hello_serverpod_client.dart';

import 'widget_test.dart' hide main;

void main() {
  setUpAll(() {
    LexiconTheme.configureForTest();
  });

  testWidgets(
    'Guest bookmark opens AuthPanel with dev-console verification & anti-enumeration copy, and sign-up/sign-in unlocks personal state',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        final repo = FakeVocabularyRepository();
        final player = NoopPronunciationPlayer();

        await pumpApp(
          tester,
          repository: repo,
          player: player,
          viewport: const Size(1440, 900),
        );

        // Search 'serendipity' as a guest.
        await tester.enterText(
          find.byKey(const ValueKey<String>('explore_search_input')),
          'serendipity',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('explore_search_submit')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Serendipity'), findsWidgets);

        // Tap Save as guest -> opens AuthPanel dialog.
        final saveBtn = find.byKey(
          const ValueKey<String>('word_detail_save_button'),
        );
        await tester.ensureVisible(saveBtn);
        await tester.tap(saveBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.byType(AuthPanel), findsOneWidget);
        expect(
          find.textContaining('Sign in to save "Serendipity"'),
          findsOneWidget,
        );

        // Switch to Sign Up tab and inspect dev-console notice + anti-enumeration copy.
        await tester.tap(
          find.byKey(const ValueKey<String>('auth_mode_sign_up')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          find.textContaining(
            'In local development without SMTP, your verification code is logged',
          ),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const ValueKey<String>('auth_email_input')),
          'judge@wordkeep.dev',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('auth_submit_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          find.textContaining(
            'If this email is new, a verification code was logged to the Serverpod server console',
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('auth_notice_sign_in_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('auth_notice_reset_button')),
          findsOneWidget,
        );

        // Finish registration -> unlocks personal state and completes the pending Save.
        await tester.enterText(
          find.byKey(const ValueKey<String>('auth_code_input')),
          '123456',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('auth_password_input')),
          'WordkeepPass123',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('auth_submit_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(repo.isAuthenticated, isTrue);
        expect(repo.currentUserEmail, 'judge@wordkeep.dev');
        expect(find.byType(AuthPanel), findsNothing);
        expect(find.text('Saved'), findsOneWidget);

        // Drain any save SnackBar cleanly before opening the account dialog.
        await tester.pump(const Duration(seconds: 5));

        // Open account dialog -> verify signed-in summary -> sign out -> sign back in.
        await tester.tap(
          find.byKey(const ValueKey<String>('shell_account_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Signed in to VocabExplore'), findsOneWidget);
        expect(find.text('judge@wordkeep.dev'), findsWidgets);

        await tester.tap(
          find.byKey(const ValueKey<String>('auth_sign_out_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(repo.isAuthenticated, isFalse);

        await tester.enterText(
          find.byKey(const ValueKey<String>('auth_email_input')),
          'judge@wordkeep.dev',
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('auth_password_input')),
          'WordkeepPass123',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('auth_submit_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(repo.isAuthenticated, isTrue);
        expect(find.byType(AuthPanel), findsNothing);

        // Drain any SnackBar timer cleanly.
        await tester.pump(const Duration(seconds: 5));
      });
    },
  );

  testWidgets(
    'Collection vault: search, POS & source filters, sort, notes CRUD, remove, search history save & clear, and Reading Companion preview',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        final userId = UuidValue.fromString(
          '00000000-0000-4000-8000-000000000001',
        );

        final serendipity = buildFixtureWordDetails(
          id: 1,
          word: 'serendipity',
          displayWord: 'Serendipity',
          ipa: '/ˌsɛr.ənˈdɪp.ə.ti/',
          primaryPos: 'noun',
          hindiMeaning: 'सौभाग्य से मिली अच्छी चीज़',
          hindiTransliteration: 'saubhagya se mili acchi cheez',
          simpleExplanation: 'Finding something valuable by happy chance.',
          meanings: const <WordMeaningGroup>[],
          synonyms: const <WordRelation>[],
          antonyms: const <WordRelation>[],
          easierAlternatives: const <WordRelation>[],
          relatedWords: const <WordRelation>[],
          examples: const <String>[],
          usageNote: '',
          toneNote: '',
          confusedWordsNote: '',
        );
        final ephemeral = buildFixtureWordDetails(
          id: 4,
          word: 'ephemeral',
          displayWord: 'Ephemeral',
          ipa: '/ɪˈfɛm.ər.əl/',
          primaryPos: 'adjective',
          hindiMeaning: 'क्षणभंगुर',
          hindiTransliteration: 'kshanbhangur',
          simpleExplanation: 'Lasting for only a brief moment before fading.',
          meanings: const <WordMeaningGroup>[],
          synonyms: const <WordRelation>[],
          antonyms: const <WordRelation>[],
          easierAlternatives: const <WordRelation>[],
          relatedWords: const <WordRelation>[],
          examples: const <String>[],
          usageNote: '',
          toneNote: '',
          confusedWordsNote: '',
        );
        final ameliorate = buildFixtureWordDetails(
          id: 5,
          word: 'ameliorate',
          displayWord: 'Ameliorate',
          ipa: '/əˈmiː.li.ə.reɪt/',
          primaryPos: 'verb',
          hindiMeaning: 'सुधारना',
          hindiTransliteration: 'sudharna',
          simpleExplanation: 'To make a difficult situation better.',
          meanings: const <WordMeaningGroup>[],
          synonyms: const <WordRelation>[],
          antonyms: const <WordRelation>[],
          easierAlternatives: const <WordRelation>[],
          relatedWords: const <WordRelation>[],
          examples: const <String>[],
          usageNote: '',
          toneNote: '',
          confusedWordsNote: '',
        );
        final lucid = buildFixtureWordDetails(
          id: 3,
          word: 'lucid',
          displayWord: 'Lucid',
          ipa: '/ˈluː.sɪd/',
          primaryPos: 'adjective',
          hindiMeaning: 'स्पष्ट और सुबोध',
          hindiTransliteration: 'spasht aur subodh',
          simpleExplanation: 'Clear, calm, and easy to follow.',
          meanings: const <WordMeaningGroup>[],
          synonyms: const <WordRelation>[],
          antonyms: const <WordRelation>[],
          easierAlternatives: const <WordRelation>[],
          relatedWords: const <WordRelation>[],
          examples: const <String>[],
          usageNote: '',
          toneNote: '',
          confusedWordsNote: '',
        );

        final repo = FakeVocabularyRepository(
          authenticated: true,
          initialSavedWords: <SavedWordView>[
            SavedWordView(
              savedWord: SavedWord(
                id: 11,
                authUserId: userId,
                wordEntryId: 1,
                note: 'Train station memory',
                source: 'explore',
                savedAt: DateTime.utc(2026, 12, 21),
                updatedAt: DateTime.utc(2026, 12, 21),
              ),
              details: serendipity,
            ),
            SavedWordView(
              savedWord: SavedWord(
                id: 12,
                authUserId: userId,
                wordEntryId: 5,
                note: null,
                source: 'game_lab',
                savedAt: DateTime.utc(2026, 12, 22),
                updatedAt: DateTime.utc(2026, 12, 22),
              ),
              details: ameliorate,
            ),
            SavedWordView(
              savedWord: SavedWord(
                id: 13,
                authUserId: userId,
                wordEntryId: 4,
                note: 'Cherry blossoms in spring',
                source: 'discover',
                savedAt: DateTime.utc(2026, 12, 23),
                updatedAt: DateTime.utc(2026, 12, 23),
              ),
              details: ephemeral,
            ),
          ],
          initialSearchHistory: <SearchHistoryItem>[
            SearchHistoryItem(
              id: 201,
              queryWord: 'lucid',
              searchedAt: DateTime.utc(2026, 12, 24, 9, 0),
              wordEntry: lucid.entry,
              isSaved: false,
            ),
            SearchHistoryItem(
              id: 202,
              queryWord: 'serendipity',
              searchedAt: DateTime.utc(2026, 12, 24, 8, 0),
              wordEntry: serendipity.entry,
              isSaved: true,
            ),
          ],
          initialBooks: <Book>[
            Book(
              id: 401,
              authUserId: userId,
              title: 'The Remains of the Day',
              author: 'Kazuo Ishiguro',
              createdAt: DateTime.utc(2026, 12, 20),
            ),
          ],
        );

        final player = NoopPronunciationPlayer();

        await pumpApp(
          tester,
          repository: repo,
          player: player,
          viewport: const Size(1440, 900),
        );

        // Navigate to Collection.
        await tester.tap(find.text('Collection'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('3 saved words'), findsOneWidget);
        expect(find.text('Serendipity'), findsOneWidget);
        expect(find.text('Ameliorate'), findsOneWidget);
        expect(find.text('Ephemeral'), findsOneWidget);

        // Search by note text (debounced 280ms).
        await tester.enterText(
          find.byKey(const ValueKey<String>('collection_search_input')),
          'cherry',
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('1 saved word'), findsOneWidget);
        expect(find.text('Ephemeral'), findsOneWidget);
        expect(find.text('Serendipity'), findsNothing);

        // Reset search filter.
        await tester.tap(find.text('Reset filters'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.text('3 saved words'), findsOneWidget);

        // Filter by POS = Verb.
        await tester.tap(find.text('Verb'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.text('1 saved word'), findsOneWidget);
        expect(find.text('Ameliorate'), findsOneWidget);

        await tester.tap(find.text('All POS'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        // Filter by Source = Discover.
        await tester.tap(find.widgetWithText(ChoiceChip, 'Discover'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.text('1 saved word'), findsOneWidget);
        expect(find.text('Ephemeral'), findsOneWidget);

        await tester.tap(find.text('All Sources'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        // Sort A - Z.
        await tester.tap(
          find.byKey(const ValueKey<String>('collection_sort_dropdown')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        await tester.tap(find.text('A – Z').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        final ameliorateDy = tester.getTopLeft(find.text('Ameliorate')).dy;
        final serendipityDy = tester.getTopLeft(find.text('Serendipity')).dy;
        expect(ameliorateDy, lessThan(serendipityDy));

        // Notes CRUD: add note to Ameliorate, verify, then clear note.
        final editNoteBtn = find.byKey(
          const ValueKey<String>('collection_edit_note_ameliorate'),
        );
        await tester.ensureVisible(editNoteBtn);
        await tester.tap(editNoteBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        await tester.enterText(
          find.byKey(const ValueKey<String>('collection_note_input')),
          'Use in policy essays',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('collection_note_save')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Use in policy essays'), findsOneWidget);

        await tester.ensureVisible(editNoteBtn);
        await tester.tap(editNoteBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(
          find.byKey(const ValueKey<String>('collection_note_clear')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Use in policy essays'), findsNothing);

        // Remove Ephemeral.
        final removeBtn = find.byKey(
          const ValueKey<String>('collection_remove_ephemeral'),
        );
        await tester.ensureVisible(removeBtn);
        await tester.tap(removeBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Ephemeral'), findsNothing);
        expect(find.text('2 saved words'), findsOneWidget);

        // Switch to Search History tab -> one-tap Save 'lucid' -> Clear History.
        await tester.ensureVisible(find.text('Search History'));
        await tester.tap(find.text('Search History'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Chronological Search History'), findsOneWidget);
        expect(find.text('Lucid'), findsOneWidget);

        final historySaveLucid = find.byKey(
          const ValueKey<String>('history_save_lucid'),
        );
        await tester.ensureVisible(historySaveLucid);
        await tester.tap(historySaveLucid);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          find.byKey(const ValueKey<String>('history_save_lucid')),
          findsNothing,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('clear_search_history_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(
          find.byKey(const ValueKey<String>('confirm_clear_history_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(
          find.textContaining('No search history yet.'),
          findsOneWidget,
        );

        // Saved Words remain intact (now 3 with Lucid saved from history).
        await tester.tap(find.text('Saved Words'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('3 saved words'), findsOneWidget);

        // Switch to Reading Companion preview tab.
        await tester.tap(find.text('Reading'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          find.text('COMING SOON · PHASE 2 READING COMPANION'),
          findsOneWidget,
        );
        expect(find.text('The Remains of the Day'), findsOneWidget);

        await tester.pump(const Duration(seconds: 5));
      });
    },
  );

  testWidgets(
    'Discover flow: random word, Skip & Generate Another, Save, and separate Discovery History',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        // 1. Guest Discover flow.
        final guestRepo = FakeVocabularyRepository(authenticated: false);
        final player = NoopPronunciationPlayer();

        await pumpApp(
          tester,
          repository: guestRepo,
          player: player,
          viewport: const Size(1440, 900),
        );

        await tester.tap(find.text('Discover'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Discover New Words'), findsOneWidget);
        expect(find.text('Serendipity'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('discover_another_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Eloquent'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('discover_skip_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Lucid'), findsOneWidget);

        // Guest toggling Discovery History sees non-blocking sign-in prompt.
        await tester.tap(
          find.byKey(const ValueKey<String>('discover_history_toggle')),
        );
        await tester.pump();
        expect(
          find.byKey(const ValueKey<String>('discover_history_panel')),
          findsOneWidget,
        );
        expect(find.text('Sign In to Persist History'), findsOneWidget);

        // 2. Signed-in Discover flow & separate Discovery History.
        final signedInRepo = FakeVocabularyRepository(authenticated: true);
        await pumpApp(
          tester,
          repository: signedInRepo,
          player: NoopPronunciationPlayer(),
          viewport: const Size(1440, 900),
        );

        await tester.tap(find.text('Discover'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Serendipity'), findsOneWidget);

        // Skip first word -> logs 'skipped' and loads next word ('Eloquent').
        await tester.tap(
          find.byKey(const ValueKey<String>('discover_skip_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Eloquent'), findsOneWidget);

        // Save second word -> logs 'saved'.
        await tester.tap(
          find.byKey(const ValueKey<String>('discover_save_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(
          signedInRepo.discoveryActionCalls,
          containsAll(<({int wordEntryId, String action})>[
            (wordEntryId: 1, action: 'skipped'),
            (wordEntryId: 2, action: 'saved'),
          ]),
        );

        // Open Discovery History panel and verify separate badges.
        await tester.tap(
          find.byKey(const ValueKey<String>('discover_history_toggle')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(
          find.byKey(const ValueKey<String>('discover_history_panel')),
          findsOneWidget,
        );
        expect(find.text('SAVED'), findsOneWidget);
        expect(find.text('SKIPPED'), findsOneWidget);

        // Verify Search History remains empty (strictly isolated from Discover).
        final searchHistory = await signedInRepo.getSearchHistory();
        expect(searchHistory, isEmpty);

        await tester.pump(const Duration(seconds: 5));
      });
    },
  );

  testWidgets(
    'Game Lab: Easy/Medium/Advanced quiz feedback, Power-Word Pack Open (recordHistory: false) & Save (source: game_lab), and Cheat Sheet',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        final repo = FakeVocabularyRepository(authenticated: true);
        final player = NoopPronunciationPlayer();

        await pumpApp(
          tester,
          repository: repo,
          player: player,
          viewport: const Size(1440, 900),
        );

        await tester.tap(find.text('Game Lab'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Easy challenge: answer 'lucid' (correct).
        expect(find.text('Word Game Lab'), findsOneWidget);
        expect(find.text('REPLACE BASIC WORD: “CLEAR”'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('gamelab_option_lucid')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(
          find.byKey(const ValueKey<String>('gamelab_feedback_banner')),
          findsOneWidget,
        );
        expect(find.text('Exact upgrade! “lucid” fits best.'), findsOneWidget);
        expect(find.text('1 / 1'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);

        // Switch to Medium difficulty and test wrong answer feedback.
        await tester.tap(
          find.byKey(const ValueKey<String>('gamelab_diff_medium')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('REPLACE BASIC WORD: “SUPPORT”'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('gamelab_option_erode')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(
          find.text('Not quite — best upgrade is “bolster”.'),
          findsOneWidget,
        );

        // Switch to Advanced difficulty and answer 'ameliorate'.
        await tester.tap(
          find.byKey(const ValueKey<String>('gamelab_diff_advanced')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('REPLACE BASIC WORD: “IMPROVE”'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey<String>('gamelab_option_ameliorate')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(
          find.text('Exact upgrade! “ameliorate” fits best.'),
          findsOneWidget,
        );

        // Power-Word Pack: Save 'ameliorate' -> verifies source: 'game_lab'.
        final savePowerBtn = find.byKey(
          const ValueKey<String>('powerword_save_ameliorate'),
        );
        await tester.ensureVisible(savePowerBtn);
        await tester.tap(savePowerBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(
          repo.saveByNameCalls,
          contains((word: 'ameliorate', source: 'game_lab')),
        );
        expect(find.text('Saved'), findsWidgets);

        // Switch to Cheat Sheet tab & filter before opening a word in Explore.
        await tester.ensureVisible(find.text('Cheat Sheet'));
        await tester.tap(find.text('Cheat Sheet'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Instead of “clear”'), findsOneWidget);
        expect(find.text('Instead of “support”'), findsOneWidget);
        expect(find.text('Instead of “improve”'), findsOneWidget);

        await tester.tap(find.widgetWithText(ChoiceChip, 'Advanced'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Instead of “clear”'), findsNothing);
        expect(find.text('Instead of “improve”'), findsOneWidget);

        // Power-Word Pack: Open 'ameliorate' -> switches to Explore with recordHistory: false.
        final openPowerBtn = find.byKey(
          const ValueKey<String>('powerword_open_ameliorate'),
        );
        await tester.ensureVisible(openPowerBtn);
        await tester.tap(openPowerBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.text('Ameliorate'), findsOneWidget);
        expect(repo.lastSearchRecordHistory, isFalse);
        final history = await repo.getSearchHistory();
        expect(history, isEmpty);

        await tester.pump(const Duration(seconds: 5));
      });
    },
  );

  testWidgets(
    'Mobile 390x844 with reduced motion navigates all 4 sections with zero overflow errors',
    (tester) async {
      await runWithCleanFlutterErrors(() async {
        final repo = FakeVocabularyRepository(authenticated: true);
        final player = NoopPronunciationPlayer();

        await pumpApp(
          tester,
          repository: repo,
          player: player,
          viewport: const Size(390, 844),
          disableAnimations: true,
        );

        expect(find.byType(NavigationBar), findsOneWidget);

        for (final label in const <String>[
          'Collection',
          'Discover',
          'Game Lab',
          'Explore',
        ]) {
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationBar),
              matching: find.text(label),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        }
      });
    },
  );
}
