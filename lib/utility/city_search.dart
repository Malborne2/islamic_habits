// Search folding for the city picker.
//
// City names are stored in one spelling each, but people type them in many:
// "فآسا" or "فاسا" for Vaasa, "İstanbul" or "istanbul", "N'Djamena" or
// "ndjamena", "Ålesund" or "alesund". Rather than rewriting the stored names,
// both the query and the candidate label are folded to a common form before
// comparing, so every variant matches.
//
// Folding is deliberately lossy and one-way: it is only ever used for
// comparisons, never for display.

/// Arabic forms that differ only by hamza, madda or harakat, plus the
/// Persian/Urdu letters that Arabic keyboards type differently.
const Map<int, String> _arabicFolds = {
  0x0621: '', // ء  standalone hamza
  0x0622: 'ا', // آ  alef with madda
  0x0623: 'ا', // أ  alef with hamza above
  0x0625: 'ا', // إ  alef with hamza below
  0x0627: 'ا', // ا
  0x0671: 'ا', // ٱ  alef wasla
  0x0624: 'و', // ؤ
  0x0648: 'و', // و
  0x0626: 'ي', // ئ
  0x0649: 'ي', // ى  alef maksura
  0x064A: 'ي', // ي
  0x06CC: 'ي', // ی  farsi yeh
  0x0629: 'ه', // ة  taa marbuta
  0x0647: 'ه', // ه
  0x06BE: 'ه', // ھ  heh doachashmee
  0x0643: 'ك', // ك
  0x06A9: 'ك', // ک  keheh
  0x0640: '', // ـ  tatweel
  0x064B: '', // harakat
  0x064C: '',
  0x064D: '',
  0x064E: '',
  0x064F: '',
  0x0650: '',
  0x0651: '',
  0x0652: '',
  0x0653: '',
  0x0654: '',
  0x0655: '',
};

/// Latin letters that carry diacritics in the stored names.
const Map<int, String> _latinFolds = {
  0x00E0: 'a', 0x00E1: 'a', 0x00E2: 'a', 0x00E3: 'a', 0x00E4: 'a',
  0x00E5: 'a', 0x0101: 'a', 0x0103: 'a', 0x0105: 'a',
  0x00E6: 'ae', // æ
  0x00E7: 'c', 0x0107: 'c', 0x010D: 'c', 0x0109: 'c',
  0x010F: 'd', 0x0111: 'd', 0x00F0: 'd',
  0x00E8: 'e', 0x00E9: 'e', 0x00EA: 'e', 0x00EB: 'e', 0x0113: 'e',
  0x0117: 'e', 0x0119: 'e', 0x011B: 'e',
  0x011F: 'g', 0x0123: 'g',
  0x00EC: 'i', 0x00ED: 'i', 0x00EE: 'i', 0x00EF: 'i', 0x012B: 'i',
  0x012F: 'i',
  0x0142: 'l', 0x013C: 'l',
  0x00F1: 'n', 0x0144: 'n', 0x0148: 'n',
  0x00F2: 'o', 0x00F3: 'o', 0x00F4: 'o', 0x00F5: 'o', 0x00F6: 'o',
  0x00F8: 'o', 0x014D: 'o', 0x0151: 'o', 0x0153: 'oe',
  0x0159: 'r',
  0x015B: 's', 0x0161: 's', 0x015F: 's', 0x0219: 's', 0x00DF: 'ss',
  0x0165: 't', 0x0163: 't', 0x021B: 't',
  0x00F9: 'u', 0x00FA: 'u', 0x00FB: 'u', 0x00FC: 'u', 0x016B: 'u',
  0x016F: 'u', 0x0171: 'u',
  0x00FD: 'y', 0x00FF: 'y',
  0x017A: 'z', 0x017C: 'z', 0x017E: 'z',
};

/// Word separators that should split the search key (`N'Djamena`, `A Coruña`).
const Set<int> _splitters = {0x2D, 0x2E, 0x2C, 0x2F, 0x2013, 0x2014};

/// Dropped entirely so "N'Djamena" also answers to "ndjamena".
const Set<int> _dropped = {0x27, 0x2018, 0x2019};

/// Folds [input] to a comparison key: hamza/alef variants unified, Arabic
/// diacritics removed, Latin diacritics stripped, case ignored, whitespace
/// collapsed.
String citySearchKey(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final arabic = _arabicFolds[rune];
    if (arabic != null) {
      buffer.write(arabic);
      continue;
    }
    if (_dropped.contains(rune)) continue;
    if (_splitters.contains(rune)) {
      buffer.write(' ');
      continue;
    }
    // Turkish dotted/dotless i lowercase to themselves in Dart's simple
    // mapping, so fold them before the general lowercase pass.
    if (rune == 0x0130 || rune == 0x0131) {
      buffer.write('i');
      continue;
    }
    buffer.writeCharCode(rune);
  }

  final lowered = buffer.toString().toLowerCase();
  final folded = StringBuffer();
  for (final rune in lowered.runes) {
    final latin = _latinFolds[rune];
    if (latin != null) {
      folded.write(latin);
    } else {
      folded.writeCharCode(rune);
    }
  }
  return folded.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}
