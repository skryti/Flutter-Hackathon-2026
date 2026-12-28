import 'package:flutter/foundation.dart';

import 'theme_prefs.dart';

/// Lightweight global controller switching VocabExplore between:
/// - **Color** (default Cobalt Ink + Alabaster + Buttercream + Tomato-Vermilion)
/// - **B&W** (sharp monochrome dark editorial theme)
class LexiconThemeController extends ChangeNotifier {
  LexiconThemeController({bool? initialMonochrome})
    : _isMonochrome = initialMonochrome ?? loadMonochromePreference();

  bool _isMonochrome;

  bool get isMonochrome => _isMonochrome;

  void toggle() => setMonochrome(!_isMonochrome);

  void setMonochrome(bool value) {
    if (_isMonochrome == value) return;
    _isMonochrome = value;
    saveMonochromePreference(value);
    notifyListeners();
  }
}
