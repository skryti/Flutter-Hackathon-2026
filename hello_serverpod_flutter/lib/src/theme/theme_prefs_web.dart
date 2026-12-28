import 'package:web/web.dart' as web;

const String _kThemeStorageKey = 'vocabexplore_theme_monochrome';

bool loadMonochromePreferenceImpl() {
  try {
    return web.window.localStorage.getItem(_kThemeStorageKey) == 'true';
  } catch (_) {
    return false;
  }
}

void saveMonochromePreferenceImpl(bool isMonochrome) {
  try {
    web.window.localStorage.setItem(
      _kThemeStorageKey,
      isMonochrome ? 'true' : 'false',
    );
  } catch (_) {}
}
