/// مفاتيح اللغات المدعومة في محتوى Firestore.
const List<String> touryI18nLocaleKeys = [
  'ar',
  'en',
  'ru',
  'ky',
];

Map<String, String> touryParseI18nMap(dynamic raw) {
  if (raw == null || raw is! Map) return {};
  final out = <String, String>{};
  raw.forEach((key, value) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty) {
      out[key.toString()] = text;
    }
  });
  return out;
}

final _arabicScript = RegExp(r'[\u0600-\u06FF]');

bool touryLooksArabic(String value) => _arabicScript.hasMatch(value);

/// Resolves content text for [localeKey].
///
/// Order:
/// 1. exact locale / language-only
/// 2. for `ky`: Russian (Cyrillic sibling) before English
/// 3. English
/// 4. Arabic only when locale is Arabic
/// 5. any non-Arabic value
/// 6. legacy — never leak Arabic into non-ar locales when avoidable
String touryLocalizedText(
  Map<String, String> i18n,
  String legacy, {
  required String localeKey,
}) {
  final langOnly = localeKey.split(RegExp(r'[_-]')).first.toLowerCase();

  String? pick(String key) {
    final v = i18n[key]?.trim();
    if (v == null || v.isEmpty) return null;
    if (langOnly != 'ar' && touryLooksArabic(v)) return null;
    return v;
  }

  final direct = pick(localeKey) ?? pick(langOnly);
  if (direct != null) return direct;

  // Kyrgyz readers prefer Cyrillic Russian over English/Arabic when ky missing.
  if (langOnly == 'ky') {
    final ru = pick('ru');
    if (ru != null) return ru;
  }

  final en = pick('en');
  if (en != null) return en;

  if (langOnly == 'ar') {
    final ar = i18n['ar']?.trim();
    if (ar != null && ar.isNotEmpty) return ar;
  }

  for (final entry in i18n.entries) {
    final v = entry.value.trim();
    if (v.isEmpty) continue;
    if (langOnly != 'ar' && touryLooksArabic(v)) continue;
    return v;
  }

  final legacyTrim = legacy.trim();
  if (legacyTrim.isEmpty) return '';
  if (langOnly != 'ar' && touryLooksArabic(legacyTrim)) {
    return en ?? '';
  }
  return legacyTrim;
}

/// Display-safe address: hide Arabic-only address when UI locale is not Arabic.
String touryLocalizedAddress(
  String address, {
  required String localeKey,
  Map<String, String> addressI18n = const {},
}) {
  final localized = touryLocalizedText(
    addressI18n,
    address,
    localeKey: localeKey,
  );
  final lang = localeKey.split(RegExp(r'[_-]')).first.toLowerCase();
  if (lang != 'ar' && touryLooksArabic(localized)) {
    return '';
  }
  return localized;
}

List<String> touryI18nSearchTerms(Map<String, String> i18n, String legacy) {
  final terms = <String>{legacy.trim()};
  terms.addAll(i18n.values.map((e) => e.trim()).where((e) => e.isNotEmpty));
  return terms.toList(growable: false);
}
