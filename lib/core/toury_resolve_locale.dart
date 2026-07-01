import 'package:flutter/material.dart';

import '/flutter_flow/internationalization.dart';

/// اللغات المدعومة في التطبيق (EasyLocalization + FFLocalizations).
const List<Locale> tourySupportedLocales = [
  Locale('en'),
  Locale('ar'),
  Locale('ru'),
  Locale('ky'),
  Locale('az'),
  Locale('ka'),
  Locale('tr'),
  Locale('ur'),
  Locale('fr'),
  Locale('id'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
];

const Locale touryFallbackLocale = Locale('en');

/// يطابق لغة الجهاز مع لغة مدعومة، أو يعيد الإنجليزية.
Locale touryResolveDeviceLocale(
  List<Locale> supported, {
  List<Locale>? deviceLocales,
}) {
  final locales = deviceLocales ??
      WidgetsBinding.instance.platformDispatcher.locales;
  for (final device in locales) {
    final matched = _matchSupportedLocale(device, supported);
    if (matched != null) {
      return matched;
    }
  }
  return touryFallbackLocale;
}

/// لغة البدء: تفضيل المستخدم المحفوظة، وإلا لغة الجهاز، وإلا الإنجليزية.
Locale touryResolveStartupLocale([
  List<Locale> supported = tourySupportedLocales,
]) {
  final stored = FFLocalizations.getStoredLocale();
  if (stored != null) {
    return stored;
  }
  return touryResolveDeviceLocale(supported);
}

/// مفتاح التخزين لـ FFLocalizations من [Locale].
String touryLocaleStorageKey(Locale locale) {
  if (locale.scriptCode != null && locale.scriptCode!.isNotEmpty) {
    return '${locale.languageCode}_${locale.scriptCode}';
  }
  return locale.languageCode;
}

Locale? _matchSupportedLocale(Locale device, List<Locale> supported) {
  for (final candidate in supported) {
    if (candidate.languageCode != device.languageCode) {
      continue;
    }
    final deviceScript = device.scriptCode;
    final candidateScript = candidate.scriptCode;
    if (candidateScript != null && candidateScript.isNotEmpty) {
      if (deviceScript == candidateScript) {
        return candidate;
      }
      continue;
    }
    if (deviceScript == null ||
        deviceScript.isEmpty ||
        candidateScript == null ||
        candidateScript.isEmpty) {
      return candidate;
    }
  }
  return null;
}
