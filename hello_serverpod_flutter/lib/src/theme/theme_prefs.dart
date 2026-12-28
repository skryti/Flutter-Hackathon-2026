import 'theme_prefs_stub.dart'
    if (dart.library.js_interop) 'theme_prefs_web.dart';

/// Persists the user's Color vs. Black & White theme preference safely.
bool loadMonochromePreference() => loadMonochromePreferenceImpl();
void saveMonochromePreference(bool isMonochrome) =>
    saveMonochromePreferenceImpl(isMonochrome);
