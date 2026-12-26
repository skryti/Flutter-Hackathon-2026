import '../generated/protocol.dart';
import '../services/word_json_codec.dart';

/// Curated vocabulary seeds, starter WordEntry records, and curated Game Lab challenges.
class CuratedDiscoverySeeds {
  CuratedDiscoverySeeds._();

  static final DateTime _seedTimestamp = DateTime.utc(2026, 1, 1);

  /// 120 distinct, high-value curated English vocabulary words across nouns,
  /// verbs, adjectives, and adverbs for the Discover feed.
  static const List<String> words = [
    // Starter featured words
    'serendipity',
    'eloquent',
    'resilient',
    'ephemeral',
    'pragmatic',

    // Nouns
    'alacrity',
    'aplomb',
    'audacity',
    'brevity',
    'candor',
    'catalyst',
    'catharsis',
    'clarity',
    'cognizance',
    'compassion',
    'consensus',
    'conundrum',
    'conviction',
    'curiosity',
    'decorum',
    'dichotomy',
    'diligence',
    'discretion',
    'empathy',
    'enigma',
    'equanimity',
    'euphoria',
    'exigency',
    'finesse',
    'foresight',
    'fortitude',
    'gravitas',
    'harmony',
    'ingenuity',
    'integrity',
    'juxtaposition',
    'kineticism',
    'legacy',
    'lucidity',
    'magnanimity',
    'momentum',
    'nuance',
    'oasis',
    'paradigm',
    'paradox',
    'perseverance',
    'perspective',
    'poise',
    'precision',
    'prowess',
    'repertoire',
    'resonance',
    'restraint',
    'reverie',
    'sagacity',
    'solace',
    'synergy',
    'tenacity',
    'tranquility',
    'zenith',

    // Verbs
    'abate',
    'advocate',
    'alleviate',
    'amplify',
    'articulate',
    'bolster',
    'calibrate',
    'coalesce',
    'corroborate',
    'cultivate',
    'deliberate',
    'discern',
    'disseminate',
    'elucidate',
    'emulate',
    'enervate',
    'enhance',
    'epitomize',
    'escalate',
    'exemplify',
    'expedite',
    'facilitate',
    'fortify',
    'foster',
    'galvanize',
    'harmonize',
    'illuminate',
    'improvise',
    'innovate',
    'mitigate',
    'navigate',
    'perpetuate',
    'reconcile',
    'refine',
    'rejuvenate',
    'scrutinize',
    'substantiate',
    'synthesize',
    'transcend',
    'validate',

    // Adjectives
    'astute',
    'benevolent',
    'candid',
    'coherent',
    'conscientious',
    'diligent',
    'discerning',
    'empathetic',
    'formidable',
    'gregarious',
    'incisive',
    'intrepid',
    'luminous',
    'meticulous',
    'persuasive',
    'sagacious',
    'steadfast',
    'tenacious',
    'versatile',
    'vivid',

    // Adverbs
    'adeptly',
    'candidly',
    'deliberately',
    'effortlessly',
    'gracefully',
    'meticulously',
    'poignantly',
    'profoundly',
    'resolutely',
    'seamlessly',
  ];

  /// Complete starter [WordEntry] records seeded idempotently so Word of the Day
  /// and initial exploration work immediately without requiring live external calls.
  static List<WordEntry> get starterWordEntries => [
    WordEntry(
      word: 'serendipity',
      displayWord: 'Serendipity',
      ipa: '/ˌsɛr.ənˈdɪp.ə.ti/',
      audioUrl: null,
      primaryPos: 'noun',
      hindiMeaning: 'अप्रत्याशित सुखद संयोग',
      hindiTransliteration: 'apratyaashit sukhad sanyog',
      simpleExplanation:
          'Finding something wonderful or valuable purely by happy chance while not looking for it.',
      meaningsJson: encodeMeanings([
        WordMeaningGroup(
          partOfSpeech: 'noun',
          definitions: [
            WordMeaningItem(
              definition:
                  'The occurrence of finding pleasant, useful, or valuable things by chance.',
              example:
                  'Meeting her future business partner on a delayed train was pure serendipity.',
            ),
            WordMeaningItem(
              definition:
                  'A natural gift or knack for making fortunate discoveries unexpectedly.',
              example:
                  'Great scientists often combine careful research with moments of serendipity.',
            ),
          ],
        ),
      ]),
      synonymsJson: encodeRelations([
        WordRelation(
          word: 'providence',
          meaning: 'Timely good fortune or protective care',
        ),
        WordRelation(
          word: 'fluke',
          meaning: 'An unlikely stroke of luck',
        ),
        WordRelation(
          word: 'fortuity',
          meaning: 'A chance event with a positive outcome',
        ),
        WordRelation(
          word: 'windfall',
          meaning: 'An unexpected gain or benefit',
        ),
        WordRelation(
          word: 'good fortune',
          meaning: 'Favorable luck arriving unexpectedly',
        ),
      ]),
      antonymsJson: encodeRelations([
        WordRelation(
          word: 'misfortune',
          meaning: 'Bad luck or an unlucky event',
        ),
        WordRelation(
          word: 'calamity',
          meaning: 'A sudden disaster or deep trouble',
        ),
        WordRelation(
          word: 'design',
          meaning: 'Intentional planning rather than luck',
        ),
      ]),
      easierAlternativesJson: encodeRelations([
        WordRelation(
          word: 'happy accident',
          meaning: 'A lucky mistake that turns out well',
        ),
        WordRelation(
          word: 'good luck',
          meaning: 'Positive fortune by chance',
        ),
        WordRelation(
          word: 'lucky break',
          meaning: 'An unexpected helpful opportunity',
        ),
      ]),
      relatedWordsJson: encodeRelations([
        WordRelation(
          word: 'serendipitous',
          meaning: 'Occurring through happy chance',
          relationship: 'adjective form',
        ),
        WordRelation(
          word: 'serendipitously',
          meaning: 'In a fortunate, unplanned manner',
          relationship: 'adverb form',
        ),
        WordRelation(
          word: 'coincidence',
          meaning: 'Events happening together without a clear cause',
          relationship: 'broader concept',
        ),
        WordRelation(
          word: 'synchronicity',
          meaning: 'Meaningful alignment of unrelated events',
          relationship: 'related noun',
        ),
      ]),
      examplesJson: encodeExamples([
        'Discovering a quiet neighborhood bookshop during a sudden rainstorm felt like pure serendipity.',
        'Penicillin is one of medicine’s most famous examples of serendipity at work.',
        'By sheer serendipity, both teams arrived at the exact same design insight independently.',
      ]),
      usageNote:
          'Use serendipity only for pleasant or beneficial surprises—never for neutral coincidences or bad luck.',
      toneNote:
          'Warm, literary, and appreciative; common in essays, storytelling, and thoughtful conversation.',
      confusedWordsNote:
          'Often confused with coincidence (which can be neutral or negative) and luck (which is broader and less poetic).',
      verificationStatus: 'dictionary_and_ai',
      isSeedWord: true,
      createdAt: _seedTimestamp,
      updatedAt: _seedTimestamp,
    ),
    WordEntry(
      word: 'eloquent',
      displayWord: 'Eloquent',
      ipa: '/ˈɛl.ə.kwənt/',
      audioUrl: null,
      primaryPos: 'adjective',
      hindiMeaning: 'प्रभावशाली और स्पष्ट वक्ता',
      hindiTransliteration: 'prabhavshaali aur spasht vakta',
      simpleExplanation:
          'Able to express ideas clearly, fluently, and persuasively in speech or writing.',
      meaningsJson: encodeMeanings([
        WordMeaningGroup(
          partOfSpeech: 'adjective',
          definitions: [
            WordMeaningItem(
              definition:
                  'Fluent, graceful, and persuasive in speaking or writing.',
              example:
                  'She delivered an eloquent speech that moved the entire audience.',
            ),
            WordMeaningItem(
              definition:
                  'Clearly expressing a deep feeling or meaning even without words.',
              example: 'His brief silence was more eloquent than any apology.',
            ),
          ],
        ),
      ]),
      synonymsJson: encodeRelations([
        WordRelation(
          word: 'articulate',
          meaning: 'Speaking clearly and coherently',
        ),
        WordRelation(
          word: 'persuasive',
          meaning: 'Capable of convincing others effectively',
        ),
        WordRelation(
          word: 'silver-tongued',
          meaning: 'Charmingly fluent in speech',
        ),
        WordRelation(
          word: 'expressive',
          meaning: 'Conveying thought or emotion vividly',
        ),
        WordRelation(
          word: 'fluent',
          meaning: 'Speaking smoothly and effortlessly',
        ),
      ]),
      antonymsJson: encodeRelations([
        WordRelation(
          word: 'inarticulate',
          meaning: 'Unable to express ideas clearly',
        ),
        WordRelation(
          word: 'halting',
          meaning: 'Hesitant and broken in speech',
        ),
        WordRelation(
          word: 'tongue-tied',
          meaning: 'Too shy or flustered to speak smoothly',
        ),
      ]),
      easierAlternativesJson: encodeRelations([
        WordRelation(
          word: 'well-spoken',
          meaning: 'Speaking clearly and politely',
        ),
        WordRelation(
          word: 'clear',
          meaning: 'Easy to understand',
        ),
        WordRelation(
          word: 'expressive',
          meaning: 'Showing ideas or feelings well',
        ),
      ]),
      relatedWordsJson: encodeRelations([
        WordRelation(
          word: 'eloquence',
          meaning: 'Graceful and persuasive speech',
          relationship: 'noun form',
        ),
        WordRelation(
          word: 'eloquently',
          meaning: 'In a fluent, moving manner',
          relationship: 'adverb form',
        ),
        WordRelation(
          word: 'rhetoric',
          meaning: 'The art of effective speaking or writing',
          relationship: 'related noun',
        ),
        WordRelation(
          word: 'orator',
          meaning: 'A skilled public speaker',
          relationship: 'related person',
        ),
      ]),
      examplesJson: encodeExamples([
        'The author offered an eloquent defense of public libraries.',
        'Even in a brief email, her writing remains calm and eloquent.',
        'The photograph served as an eloquent reminder of how fast cities evolve.',
      ]),
      usageNote:
          'Describes both people ("an eloquent speaker") and things they produce ("an eloquent essay", "an eloquent gesture").',
      toneNote:
          'Complimentary, refined, and suitable for academic, professional, and literary contexts.',
      confusedWordsNote:
          'Do not confuse with loquacious (talkative) or verbose (using too many words); eloquence values impact and grace, not word count.',
      verificationStatus: 'dictionary_and_ai',
      isSeedWord: true,
      createdAt: _seedTimestamp,
      updatedAt: _seedTimestamp,
    ),
    WordEntry(
      word: 'resilient',
      displayWord: 'Resilient',
      ipa: '/rɪˈzɪl.jənt/',
      audioUrl: null,
      primaryPos: 'adjective',
      hindiMeaning: 'लचीला और जल्दी उबरने वाला',
      hindiTransliteration: 'lacheela aur jaldi ubarne vaala',
      simpleExplanation:
          'Able to recover quickly from difficulties, setbacks, or stress without breaking.',
      meaningsJson: encodeMeanings([
        WordMeaningGroup(
          partOfSpeech: 'adjective',
          definitions: [
            WordMeaningItem(
              definition:
                  'Capable of withstanding or recovering quickly from difficult conditions.',
              example:
                  'Small coastal towns proved remarkably resilient after the storm.',
            ),
            WordMeaningItem(
              definition:
                  'Able to spring back into original shape after bending or stretching.',
              example: 'The running track uses a resilient rubber surface.',
            ),
          ],
        ),
      ]),
      synonymsJson: encodeRelations([
        WordRelation(
          word: 'adaptable',
          meaning: 'Able to adjust smoothly to new conditions',
        ),
        WordRelation(
          word: 'hardy',
          meaning: 'Strong enough to endure tough conditions',
        ),
        WordRelation(
          word: 'buoyant',
          meaning: 'Cheerfully recovering from setbacks',
        ),
        WordRelation(
          word: 'tenacious',
          meaning: 'Holding firm and refusing to give up',
        ),
        WordRelation(
          word: 'elastic',
          meaning: 'Flexible and quick to snap back',
        ),
      ]),
      antonymsJson: encodeRelations([
        WordRelation(
          word: 'fragile',
          meaning: 'Easily broken or overwhelmed',
        ),
        WordRelation(
          word: 'brittle',
          meaning: 'Hard yet likely to crack under pressure',
        ),
        WordRelation(
          word: 'vulnerable',
          meaning: 'Open to harm or lasting damage',
        ),
      ]),
      easierAlternativesJson: encodeRelations([
        WordRelation(
          word: 'strong',
          meaning: 'Able to handle pressure well',
        ),
        WordRelation(
          word: 'tough',
          meaning: 'Not easily defeated by hardship',
        ),
        WordRelation(
          word: 'flexible',
          meaning: 'Able to bend without breaking',
        ),
      ]),
      relatedWordsJson: encodeRelations([
        WordRelation(
          word: 'resilience',
          meaning: 'The capacity to recover quickly from hardship',
          relationship: 'noun form',
        ),
        WordRelation(
          word: 'resiliently',
          meaning: 'In a tough and adaptable way',
          relationship: 'adverb form',
        ),
        WordRelation(
          word: 'fortitude',
          meaning: 'Courage when facing pain or adversity',
          relationship: 'related virtue',
        ),
        WordRelation(
          word: 'grit',
          meaning: 'Long-term determination toward a goal',
          relationship: 'related trait',
        ),
      ]),
      examplesJson: encodeExamples([
        'A resilient mindset treats early mistakes as feedback rather than defeat.',
        'Native grasses have deep roots that make them resilient during long droughts.',
        'Building resilient software means handling network drops gracefully.',
      ]),
      usageNote:
          'Commonly applied to people, communities, ecosystems, materials, and engineering systems.',
      toneNote:
          'Encouraging, constructive, and widely used in workplace, psychology, and everyday speech.',
      confusedWordsNote:
          'Unlike stubborn (which resists change), resilient implies adapting and bouncing back constructively.',
      verificationStatus: 'dictionary_and_ai',
      isSeedWord: true,
      createdAt: _seedTimestamp,
      updatedAt: _seedTimestamp,
    ),
    WordEntry(
      word: 'ephemeral',
      displayWord: 'Ephemeral',
      ipa: '/ɪˈfɛm.ər.əl/',
      audioUrl: null,
      primaryPos: 'adjective',
      hindiMeaning: 'क्षणभंगुर / अल्पकालिक',
      hindiTransliteration: 'kshanbhangur / alpakalik',
      simpleExplanation:
          'Lasting for only a very short time before fading or disappearing.',
      meaningsJson: encodeMeanings([
        WordMeaningGroup(
          partOfSpeech: 'adjective',
          definitions: [
            WordMeaningItem(
              definition: 'Lasting for a markedly brief period of time.',
              example:
                  'Cherry blossoms are prized precisely because their beauty is ephemeral.',
            ),
            WordMeaningItem(
              definition:
                  'In computing or design, existing temporarily for a single session or task.',
              example:
                  'The server spins up ephemeral containers for each build.',
            ),
          ],
        ),
      ]),
      synonymsJson: encodeRelations([
        WordRelation(
          word: 'fleeting',
          meaning: 'Passing swiftly and hard to hold onto',
        ),
        WordRelation(
          word: 'transient',
          meaning: 'Staying in one place only briefly',
        ),
        WordRelation(
          word: 'momentary',
          meaning: 'Lasting for just a moment',
        ),
        WordRelation(
          word: 'evanescent',
          meaning: 'Fading quickly out of sight or memory',
        ),
        WordRelation(
          word: 'short-lived',
          meaning: 'Surviving for a brief duration',
        ),
      ]),
      antonymsJson: encodeRelations([
        WordRelation(
          word: 'enduring',
          meaning: 'Lasting strongly over a long time',
        ),
        WordRelation(
          word: 'permanent',
          meaning: 'Continuing unchanged indefinitely',
        ),
        WordRelation(
          word: 'perpetual',
          meaning: 'Never ending or repeating continually',
        ),
      ]),
      easierAlternativesJson: encodeRelations([
        WordRelation(
          word: 'brief',
          meaning: 'Short in duration',
        ),
        WordRelation(
          word: 'temporary',
          meaning: 'Meant to last only for a short time',
        ),
        WordRelation(
          word: 'passing',
          meaning: 'Going away quickly',
        ),
      ]),
      relatedWordsJson: encodeRelations([
        WordRelation(
          word: 'ephemera',
          meaning: 'Items meant for short-term use, like tickets',
          relationship: 'related noun',
        ),
        WordRelation(
          word: 'ephemerality',
          meaning: 'The quality of being short-lived',
          relationship: 'noun form',
        ),
        WordRelation(
          word: 'ephemerally',
          meaning: 'In a brief, passing way',
          relationship: 'adverb form',
        ),
        WordRelation(
          word: 'impermanence',
          meaning: 'The state of not lasting forever',
          relationship: 'related concept',
        ),
      ]),
      examplesJson: encodeExamples([
        'Social media trends are often ephemeral, peaking within days and vanishing by next month.',
        'Early morning mist over the valley creates an ephemeral sense of stillness.',
        'We kept the ephemeral test data isolated from the main database.',
      ]),
      usageNote:
          'Works well in both poetic reflections (beauty, youth, seasons) and technical architecture (ephemeral storage, ephemeral tokens).',
      toneNote:
          'Thoughtful, slightly poetic, and crisp; elevates descriptive writing.',
      confusedWordsNote:
          'Do not confuse with eternal (the exact opposite) or ethereal (delicate and airy rather than brief).',
      verificationStatus: 'dictionary_and_ai',
      isSeedWord: true,
      createdAt: _seedTimestamp,
      updatedAt: _seedTimestamp,
    ),
    WordEntry(
      word: 'pragmatic',
      displayWord: 'Pragmatic',
      ipa: '/præɡˈmæt.ɪk/',
      audioUrl: null,
      primaryPos: 'adjective',
      hindiMeaning: 'व्यावहारिक और यथार्थवादी',
      hindiTransliteration: 'vyavahaarik aur yatharthvaadi',
      simpleExplanation:
          'Focused on practical results and realistic solutions rather than ideal theories.',
      meaningsJson: encodeMeanings([
        WordMeaningGroup(
          partOfSpeech: 'adjective',
          definitions: [
            WordMeaningItem(
              definition:
                  'Dealing with problems sensibly and realistically based on practical considerations.',
              example:
                  'Instead of chasing perfection, she took a pragmatic approach to launching on time.',
            ),
          ],
        ),
      ]),
      synonymsJson: encodeRelations([
        WordRelation(
          word: 'practical',
          meaning: 'Focused on real-world usefulness',
        ),
        WordRelation(
          word: 'realistic',
          meaning: 'Judging situations accurately as they are',
        ),
        WordRelation(
          word: 'sensible',
          meaning: 'Showing sound, balanced judgment',
        ),
        WordRelation(
          word: 'level-headed',
          meaning: 'Calm and rational in decision-making',
        ),
        WordRelation(
          word: 'utilitarian',
          meaning: 'Designed for function over ornament',
        ),
      ]),
      antonymsJson: encodeRelations([
        WordRelation(
          word: 'idealistic',
          meaning: 'Guided by lofty ideals over practicality',
        ),
        WordRelation(
          word: 'impractical',
          meaning: 'Unlikely to work smoothly in practice',
        ),
        WordRelation(
          word: 'dogmatic',
          meaning: 'Rigidly insisting on rules without flexibility',
        ),
      ]),
      easierAlternativesJson: encodeRelations([
        WordRelation(
          word: 'practical',
          meaning: 'Useful in real everyday situations',
        ),
        WordRelation(
          word: 'down-to-earth',
          meaning: 'Sensible and realistic',
        ),
      ]),
      relatedWordsJson: encodeRelations([
        WordRelation(
          word: 'pragmatism',
          meaning: 'A philosophy valuing practical outcomes',
          relationship: 'noun form',
        ),
        WordRelation(
          word: 'pragmatist',
          meaning: 'A person who prioritizes practical solutions',
          relationship: 'person noun',
        ),
        WordRelation(
          word: 'pragmatically',
          meaning: 'In a realistic, results-focused way',
          relationship: 'adverb form',
        ),
        WordRelation(
          word: 'expedient',
          meaning: 'Convenient and effective for an immediate goal',
          relationship: 'close synonym',
        ),
      ]),
      examplesJson: encodeExamples([
        'A pragmatic budget prioritizes essential repairs before cosmetic upgrades.',
        'The two leaders put aside ideology and forged a pragmatic compromise.',
        'From a pragmatic standpoint, testing the core workflow first saves days of effort.',
      ]),
      usageNote:
          'Generally positive—praising someone for getting things done sensibly within real constraints.',
      toneNote:
          'Professional, analytical, and persuasive in leadership, policy, and engineering discussions.',
      confusedWordsNote:
          'Unlike cynical (assuming selfish motives) or dogmatic (inflexible), pragmatic means adapting constructively to what actually works.',
      verificationStatus: 'dictionary_and_ai',
      isSeedWord: true,
      createdAt: _seedTimestamp,
      updatedAt: _seedTimestamp,
    ),
  ];

  /// 15 curated [UpgradeChallenge] items (5 easy, 5 medium, 5 advanced)
  /// for the Game Lab "Upgrade Your Word" quiz and Cheat Sheet.
  static List<UpgradeChallenge> get starterUpgradeChallenges => [
    // ======================== EASY (5) ========================
    UpgradeChallenge(
      basicWord: 'happy',
      contextSentence:
          'After months of quiet effort, Maya felt ___ when her community garden finally opened.',
      optionsJson: encodeOptions([
        'elated',
        'melancholic',
        'indifferent',
        'weary',
      ]),
      correctOption: 'elated',
      explanation:
          '"Elated" expresses bright, joyful pride after an achievement, whereas "melancholic" means sad and "indifferent" means uncaring.',
      difficulty: 'easy',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'elated',
          shortMeaning: 'Thrilled and joyfully proud',
          hindiMeaning: 'अत्यंत प्रसन्न',
          hindiTransliteration: 'atyant prasanna',
        ),
        PowerWordItem(
          word: 'jubilant',
          shortMeaning: 'Showing great triumph and joy',
          hindiMeaning: 'उल्लासित',
          hindiTransliteration: 'ullaasit',
        ),
        PowerWordItem(
          word: 'content',
          shortMeaning: 'Peacefully satisfied',
          hindiMeaning: 'संतुष्ट',
          hindiTransliteration: 'santusht',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'big',
      contextSentence:
          'The volunteer drive had a ___ impact on literacy rates across the entire district.',
      optionsJson: encodeOptions([
        'profound',
        'trivial',
        'minute',
        'fragile',
      ]),
      correctOption: 'profound',
      explanation:
          '"Profound" upgrades "big" when describing deep, meaningful impact; "trivial" and "minute" mean tiny or unimportant.',
      difficulty: 'easy',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'profound',
          shortMeaning: 'Deeply felt or far-reaching',
          hindiMeaning: 'गहरा और व्यापक',
          hindiTransliteration: 'gahara aur vyaapak',
        ),
        PowerWordItem(
          word: 'substantial',
          shortMeaning: 'Large in value or importance',
          hindiMeaning: 'ठोस और बड़ा',
          hindiTransliteration: 'thos aur bada',
        ),
        PowerWordItem(
          word: 'immense',
          shortMeaning: 'Extremely large or great',
          hindiMeaning: 'विशाल',
          hindiTransliteration: 'vishaal',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'fast',
      contextSentence:
          'Thanks to clear documentation, the onboarding process was remarkably ___.',
      optionsJson: encodeOptions([
        'swift',
        'sluggish',
        'tedious',
        'obscure',
      ]),
      correctOption: 'swift',
      explanation:
          '"Swift" conveys smooth, prompt speed, while "sluggish" and "tedious" mean slow or tiresome.',
      difficulty: 'easy',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'swift',
          shortMeaning: 'Happening quickly and smoothly',
          hindiMeaning: 'तेज़ और सहज',
          hindiTransliteration: 'tez aur sahaj',
        ),
        PowerWordItem(
          word: 'brisk',
          shortMeaning: 'Energetically quick',
          hindiMeaning: 'फुर्तीला',
          hindiTransliteration: 'phurteela',
        ),
        PowerWordItem(
          word: 'expeditious',
          shortMeaning: 'Done with speed and efficiency',
          hindiMeaning: 'शीघ्र और कुशल',
          hindiTransliteration: 'sheeghra aur kushal',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'smart',
      contextSentence:
          'Her ___ observation during the design review saved the team weeks of rework.',
      optionsJson: encodeOptions([
        'astute',
        'naive',
        'reckless',
        'vague',
      ]),
      correctOption: 'astute',
      explanation:
          '"Astute" means sharp-minded and perceptive in practical situations; "naive" and "vague" describe the opposite.',
      difficulty: 'easy',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'astute',
          shortMeaning: 'Quick to notice and judge accurately',
          hindiMeaning: 'चतुर और सूक्ष्मदर्शी',
          hindiTransliteration: 'chatur aur sookshmadarshi',
        ),
        PowerWordItem(
          word: 'insightful',
          shortMeaning: 'Showing deep understanding',
          hindiMeaning: 'गहरी समझ वाला',
          hindiTransliteration: 'gahari samajh vaala',
        ),
        PowerWordItem(
          word: 'perceptive',
          shortMeaning: 'Sensitive to subtle details',
          hindiMeaning: 'संवेदनशील और तेज',
          hindiTransliteration: 'samvedansheel aur tez',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'tired',
      contextSentence:
          'By the end of the double shift, the rescue crew looked visibly ___.',
      optionsJson: encodeOptions([
        'fatigued',
        'invigorated',
        'alert',
        'spirited',
      ]),
      correctOption: 'fatigued',
      explanation:
          '"Fatigued" is a natural, precise upgrade for physical or mental exhaustion, unlike "invigorated" or "spirited".',
      difficulty: 'easy',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'fatigued',
          shortMeaning: 'Deeply tired from exertion',
          hindiMeaning: 'थका हुआ',
          hindiTransliteration: 'thaka hua',
        ),
        PowerWordItem(
          word: 'weary',
          shortMeaning: 'Worn out in energy or patience',
          hindiMeaning: 'क्लांत / थका-हारा',
          hindiTransliteration: 'klaant / thaka-haara',
        ),
        PowerWordItem(
          word: 'depleted',
          shortMeaning: 'Drained of strength or reserves',
          hindiMeaning: 'शक्तिहीन',
          hindiTransliteration: 'shaktiheen',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),

    // ======================== MEDIUM (5) ========================
    UpgradeChallenge(
      basicWord: 'clear',
      contextSentence:
          'The professor offered a ___ explanation that turned a confusing theorem into intuition.',
      optionsJson: encodeOptions([
        'lucid',
        'ambiguous',
        'cryptic',
        'convoluted',
      ]),
      correctOption: 'lucid',
      explanation:
          '"Lucid" describes writing or speech that is crystal clear and easy to follow; "ambiguous", "cryptic", and "convoluted" all mean unclear.',
      difficulty: 'medium',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'lucid',
          shortMeaning: 'Expressed with luminous clarity',
          hindiMeaning: 'सुस्पष्ट',
          hindiTransliteration: 'suspashṭ',
        ),
        PowerWordItem(
          word: 'coherent',
          shortMeaning: 'Logical and well-connected',
          hindiMeaning: 'सुसंगत',
          hindiTransliteration: 'susangat',
        ),
        PowerWordItem(
          word: 'unambiguous',
          shortMeaning: 'Leaving no room for doubt',
          hindiMeaning: 'असंदिग्ध',
          hindiTransliteration: 'asandigdh',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'fix',
      contextSentence:
          'Installing shaded bus shelters will help ___ the summer heat for daily commuters.',
      optionsJson: encodeOptions([
        'mitigate',
        'aggravate',
        'amplify',
        'neglect',
      ]),
      correctOption: 'mitigate',
      explanation:
          '"Mitigate" means to make a problem less severe or painful, whereas "aggravate" and "amplify" worsen it.',
      difficulty: 'medium',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'mitigate',
          shortMeaning: 'Make less harsh or severe',
          hindiMeaning: 'तीव्रता कम करना',
          hindiTransliteration: 'teevrata kam karna',
        ),
        PowerWordItem(
          word: 'alleviate',
          shortMeaning: 'Ease pain or difficulty',
          hindiMeaning: 'राहत देना',
          hindiTransliteration: 'raahat dena',
        ),
        PowerWordItem(
          word: 'rectify',
          shortMeaning: 'Put right or correct an error',
          hindiMeaning: 'सुधारना',
          hindiTransliteration: 'sudhaarna',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'honest',
      contextSentence:
          'I appreciated his ___ feedback, even though the draft clearly needed major edits.',
      optionsJson: encodeOptions([
        'candid',
        'evasive',
        'deceptive',
        'flattering',
      ]),
      correctOption: 'candid',
      explanation:
          '"Candid" means open, truthful, and straightforward without sugarcoating, unlike "evasive" or "deceptive".',
      difficulty: 'medium',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'candid',
          shortMeaning: 'Frank and straightforward',
          hindiMeaning: 'स्पष्टवादी',
          hindiTransliteration: 'spashtavaadi',
        ),
        PowerWordItem(
          word: 'forthright',
          shortMeaning: 'Direct and outspoken',
          hindiMeaning: 'साफगोई वाला',
          hindiTransliteration: 'saafgoi vaala',
        ),
        PowerWordItem(
          word: 'sincere',
          shortMeaning: 'Genuine and free of pretense',
          hindiMeaning: 'सच्चा',
          hindiTransliteration: 'sachcha',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'careful',
      contextSentence:
          'Watchmakers rely on ___ attention to tiny springs and tolerances.',
      optionsJson: encodeOptions([
        'meticulous',
        'haphazard',
        'cursory',
        'carefree',
      ]),
      correctOption: 'meticulous',
      explanation:
          '"Meticulous" expresses extreme care for small details; "haphazard" means disorganized and "cursory" means rushed.',
      difficulty: 'medium',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'meticulous',
          shortMeaning: 'Showing extreme precision and care',
          hindiMeaning: 'अति सावधान',
          hindiTransliteration: 'ati saavdhaan',
        ),
        PowerWordItem(
          word: 'scrupulous',
          shortMeaning: 'Thorough and principled',
          hindiMeaning: 'ईमानदार और सूक्ष्म',
          hindiTransliteration: 'imaandaar aur sookshm',
        ),
        PowerWordItem(
          word: 'diligent',
          shortMeaning: 'Steady and hardworking',
          hindiMeaning: 'परिश्रमी',
          hindiTransliteration: 'parishrami',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'brave',
      contextSentence:
          'The ___ botanist trekked across icy ridges to catalog alpine orchids.',
      optionsJson: encodeOptions([
        'intrepid',
        'timid',
        'hesitant',
        'cautious',
      ]),
      correctOption: 'intrepid',
      explanation:
          '"Intrepid" conveys fearless adventure in the face of hardship, contrasting sharply with "timid" or "hesitant".',
      difficulty: 'medium',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'intrepid',
          shortMeaning: 'Fearless and adventurous',
          hindiMeaning: 'निडर और साहसी',
          hindiTransliteration: 'nidar aur saahasi',
        ),
        PowerWordItem(
          word: 'resolute',
          shortMeaning: 'Admirably determined',
          hindiMeaning: 'दृढ़ निश्चयी',
          hindiTransliteration: 'dridh nishchayi',
        ),
        PowerWordItem(
          word: 'valiant',
          shortMeaning: 'Possessing great courage',
          hindiMeaning: 'वीर',
          hindiTransliteration: 'veer',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),

    // ======================== ADVANCED (5) ========================
    UpgradeChallenge(
      basicWord: 'short',
      contextSentence:
          'Morning dew on desert stones is ___ — gone before the sun climbs high.',
      optionsJson: encodeOptions([
        'ephemeral',
        'perpetual',
        'enduring',
        'monumental',
      ]),
      correctOption: 'ephemeral',
      explanation:
          '"Ephemeral" captures beauty or phenomena that last only briefly, whereas "perpetual" and "enduring" mean long-lasting.',
      difficulty: 'advanced',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'ephemeral',
          shortMeaning: 'Lasting for a very brief time',
          hindiMeaning: 'क्षणभंगुर',
          hindiTransliteration: 'kshanbhangur',
        ),
        PowerWordItem(
          word: 'evanescent',
          shortMeaning: 'Quickly fading from sight',
          hindiMeaning: 'शीघ्र विलीन होने वाला',
          hindiTransliteration: 'sheeghra vileen hone vaala',
        ),
        PowerWordItem(
          word: 'transient',
          shortMeaning: 'Temporary and passing',
          hindiMeaning: 'अस्थायी',
          hindiTransliteration: 'asthaayi',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'talkative',
      contextSentence:
          'Even the usually ___ host fell silent as the pianist began the encore.',
      optionsJson: encodeOptions([
        'loquacious',
        'taciturn',
        'reticent',
        'laconic',
      ]),
      correctOption: 'loquacious',
      explanation:
          '"Loquacious" means inclined to talk freely and at length; "taciturn", "reticent", and "laconic" all describe quiet or terse speech.',
      difficulty: 'advanced',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'loquacious',
          shortMeaning: 'Very talkative and chatty',
          hindiMeaning: 'बातूनी',
          hindiTransliteration: 'baatooni',
        ),
        PowerWordItem(
          word: 'garrulous',
          shortMeaning: 'Excessively talkative on trivial matters',
          hindiMeaning: 'वाचाल',
          hindiTransliteration: 'vaachaal',
        ),
        PowerWordItem(
          word: 'voluble',
          shortMeaning: 'Speaking fluently and effortlessly',
          hindiMeaning: 'धाराप्रवाह बोलने वाला',
          hindiTransliteration: 'dhaaraapravaah bolne vaala',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'prove',
      contextSentence:
          'Archival letters helped ___ the historian’s theory about the coastal trade route.',
      optionsJson: encodeOptions([
        'corroborate',
        'refute',
        'undermine',
        'fabricate',
      ]),
      correctOption: 'corroborate',
      explanation:
          '"Corroborate" means to confirm or support a statement with independent evidence; "refute" and "undermine" weaken or disprove it.',
      difficulty: 'advanced',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'corroborate',
          shortMeaning: 'Confirm with supporting evidence',
          hindiMeaning: 'पुष्टि करना',
          hindiTransliteration: 'pushti karna',
        ),
        PowerWordItem(
          word: 'substantiate',
          shortMeaning: 'Provide solid proof for a claim',
          hindiMeaning: 'प्रमाणित करना',
          hindiTransliteration: 'pramaanit karna',
        ),
        PowerWordItem(
          word: 'validate',
          shortMeaning: 'Verify accuracy or soundness',
          hindiMeaning: 'मान्य ठहराना',
          hindiTransliteration: 'maanya thahraana',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'everywhere',
      contextSentence:
          'Pocket cameras have become so ___ that nearly any street scene is recorded instantly.',
      optionsJson: encodeOptions([
        'ubiquitous',
        'scarce',
        'sporadic',
        'isolated',
      ]),
      correctOption: 'ubiquitous',
      explanation:
          '"Ubiquitous" means seeming to be present everywhere at once, while "scarce", "sporadic", and "isolated" mean rare or scattered.',
      difficulty: 'advanced',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'ubiquitous',
          shortMeaning: 'Present or found everywhere',
          hindiMeaning: 'सर्वव्यापी',
          hindiTransliteration: 'sarvavyaapi',
        ),
        PowerWordItem(
          word: 'omnipresent',
          shortMeaning: 'Widely or constantly present',
          hindiMeaning: 'हर जगह मौजूद',
          hindiTransliteration: 'har jagah maujood',
        ),
        PowerWordItem(
          word: 'pervasive',
          shortMeaning: 'Spreading throughout every part',
          hindiMeaning: 'व्यापक',
          hindiTransliteration: 'vyaapak',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
    UpgradeChallenge(
      basicWord: 'practical',
      contextSentence:
          'Rather than waiting for ideal funding, the studio adopted a ___ phased rollout.',
      optionsJson: encodeOptions([
        'pragmatic',
        'quixotic',
        'utopian',
        'capricious',
      ]),
      correctOption: 'pragmatic',
      explanation:
          '"Pragmatic" focuses on realistic, workable results; "quixotic" and "utopian" are unrealistically idealistic.',
      difficulty: 'advanced',
      powerWordPackJson: encodePowerWordPack([
        PowerWordItem(
          word: 'pragmatic',
          shortMeaning: 'Focused on realistic solutions',
          hindiMeaning: 'व्यावहारिक',
          hindiTransliteration: 'vyavahaarik',
        ),
        PowerWordItem(
          word: 'judicious',
          shortMeaning: 'Showing wise, balanced judgment',
          hindiMeaning: 'विवेकपूर्ण',
          hindiTransliteration: 'vivekpoorn',
        ),
        PowerWordItem(
          word: 'expedient',
          shortMeaning: 'Useful and effective right now',
          hindiMeaning: 'तात्कालिक उपयोगी',
          hindiTransliteration: 'taatkalik upyogi',
        ),
      ]),
      createdAt: _seedTimestamp,
    ),
  ];
}
