bool _inMemoryMonochrome = false;

bool loadMonochromePreferenceImpl() => _inMemoryMonochrome;

void saveMonochromePreferenceImpl(bool isMonochrome) {
  _inMemoryMonochrome = isMonochrome;
}
