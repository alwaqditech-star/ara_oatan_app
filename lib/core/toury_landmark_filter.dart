import '/app_state.dart';
import '/backend/backend.dart';
import '/core/toury_i18n_text.dart';

/// Names that must never appear as tourist landmarks.
final RegExp touryBannedLandmarkPattern = RegExp(
  r'\b('
  r'aircraft|airplane|aeroplane|fighter|jet|bomber|helicopter|'
  r'boeing|airbus|lockheed|mcdonnell|douglas|panavia|tornado|'
  r'hercules|tristar|dc-4|dc4|'
  r'mig-|su-|f-\d|707|747|777|a320|'
  r'tank\b|warship|missile|military vehicle'
  r')\b',
  caseSensitive: false,
);

bool touryIsBannedLandmarkName(String name) {
  final n = name.trim();
  if (n.isEmpty) return true;
  return touryBannedLandmarkPattern.hasMatch(n);
}

/// Removes banned / junk landmarks already sitting in the trip cart.
int touryPurgeBannedCartItems([FFAppState? state]) {
  final app = state ?? FFAppState();
  final before = app.cartmkss.length;
  final kept = app.cartmkss
      .where((e) => !touryIsBannedLandmarkName(e.naim))
      .toList(growable: false);
  if (kept.length == before) return 0;
  app.update(() {
    app.cartmkss = kept.toList();
    app.addcart = kept.length;
  });
  return before - kept.length;
}

bool touryMkanLooksLikeJunk(MkanRecord record) {
  if (touryIsBannedLandmarkName(record.naim)) return true;
  for (final value in record.namesI18n.values) {
    if (touryIsBannedLandmarkName(value)) return true;
  }
  return false;
}

/// Filter for display: locale-visible + not banned junk.
List<MkanRecord> touryFilterLandmarksForUi(
  Iterable<MkanRecord> items,
  String userLocaleKey,
) {
  return items.where((m) {
    if (touryMkanLooksLikeJunk(m)) return false;
    // Prefer locale → en; never drop a real landmark just because Arabic
    // legacy has no ky/ru string yet (display layer applies fallbacks).
    final name = touryLocalizedText(
      m.namesI18n,
      m.naim,
      localeKey: userLocaleKey,
    );
    final enName = touryLocalizedText(
      m.namesI18n,
      m.naim,
      localeKey: 'en',
    );
    final visible = name.isNotEmpty
        ? name
        : (enName.isNotEmpty ? enName : m.naim.trim());
    if (visible.isEmpty) return false;
    if (touryIsBannedLandmarkName(visible)) return false;
    if (touryIsBannedLandmarkName(m.naim)) return false;
    return true;
  }).toList(growable: false);
}
