import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:geolocator/geolocator.dart';

import '/app_state.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/core/toury_firestore_cache.dart';
import '/core/toury_geo_display.dart';
import '/core/toury_i18n_text.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/flutter_flow/internationalization.dart';
import '/flutter_flow/lat_lng.dart';
import 'saudi_city_registry.dart';

/// نتيجة تحديد الموقع الجغرافي والمدينة.
class TouryResolvedLocation {
  const TouryResolvedLocation({
    required this.success,
    this.position,
    this.fullAddress,
    this.countryName,
    this.cityName,
    this.village,
    this.country,
    this.geocodeResponse,
    this.errorMessage,
    this.resolutionMethod,
    this.isOutsideCoverage = false,
  });

  final bool success;
  final LatLng? position;
  final String? fullAddress;
  final String? countryName;
  final String? cityName;
  final VillagesRecord? village;
  final CountriesRecord? country;
  final dynamic geocodeResponse;
  final String? errorMessage;
  final String? resolutionMethod;

  /// الموقع خارج الدول المفعّلة في النظام.
  final bool isOutsideCoverage;

  String get coordinatesString => position == null
      ? ''
      : '${functions.latitudeFromLocation(position)},${functions.longFromLocation(position)}';

  String get villageName => village?.naim ?? cityName ?? '';

  bool get hasVillage => village != null;
}

/// نتيجة مزامنة الدولة مع موقع GPS.
class TouryCountrySyncResult {
  const TouryCountrySyncResult({
    required this.gpsResolved,
    this.resolved,
    this.wasCorrected = false,
    this.wasCityCorrected = false,
    this.needsManualSelection = false,
    this.isOutsideCoverage = false,
  });

  final bool gpsResolved;
  final TouryResolvedLocation? resolved;
  final bool wasCorrected;

  /// المدينة المخزّنة لا تطابق موقع GPS الحالي.
  final bool wasCityCorrected;
  final bool needsManualSelection;
  final bool isOutsideCoverage;
}

/// خدمة موحّدة لتحديد الموقع الفعلي وربطه بمدن التطبيق.
abstract final class TouryLocationService {
  static List<VillagesRecord>? _villagesCache;
  static List<CountriesRecord>? _countriesCache;

  /// الحصول على موقع GPS بدقة عالية.
  static Future<LatLng?> getHighAccuracyPosition({
    Duration timeout = const Duration(seconds: 25),
    Duration maxLastKnownAge = const Duration(minutes: 5),
  }) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    Position? current;
    try {
      current = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: timeout,
      );
    } catch (_) {
      // جرّب مصادر أخرى أدناه.
    }

    if (current != null &&
        _isUsableGpsPair(current.latitude, current.longitude) &&
        _positionAccuracyMeters(current) > 200) {
      try {
        final refined = await Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 0,
          ),
        ).first.timeout(const Duration(seconds: 12));
        if (_positionAccuracyMeters(refined) <
            _positionAccuracyMeters(current)) {
          current = refined;
        }
      } catch (_) {}
    }

    if (current != null &&
        _isUsableGpsPair(current.latitude, current.longitude) &&
        _positionAccuracyMeters(current) <= 3000) {
      return LatLng(current.latitude, current.longitude);
    }

    final lastKnown = await Geolocator.getLastKnownPosition();
    if (lastKnown != null &&
        _isUsableGpsPair(lastKnown.latitude, lastKnown.longitude) &&
        _isRecentPosition(lastKnown, maxLastKnownAge) &&
        _positionAccuracyMeters(lastKnown) <= 1000) {
      return LatLng(lastKnown.latitude, lastKnown.longitude);
    }

    try {
      final coarse = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: timeout,
      );
      if (_isUsableGpsPair(coarse.latitude, coarse.longitude)) {
        return LatLng(coarse.latitude, coarse.longitude);
      }
    } catch (_) {}

    return null;
  }

  /// Reject null-island (0,0) only — a single axis of 0 can be valid.
  static bool _isUsableGpsPair(double latitude, double longitude) {
    if (latitude.isNaN ||
        longitude.isNaN ||
        latitude.isInfinite ||
        longitude.isInfinite) {
      return false;
    }
    if (latitude == 0 && longitude == 0) return false;
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  static double _positionAccuracyMeters(Position position) {
    final accuracy = position.accuracy;
    if (accuracy.isNaN || accuracy < 0) return double.infinity;
    return accuracy;
  }

  static bool _isRecentPosition(Position position, Duration maxAge) {
    final age = DateTime.now().difference(position.timestamp);
    return age >= Duration.zero && age <= maxAge;
  }

  /// إحداثيات GPS فعلية أو null — بدون إحداثيات افتراضية.
  static Future<LatLng?> getUserPositionOrNull() async {
    try {
      return await getHighAccuracyPosition();
    } catch (_) {
      return null;
    }
  }

  /// تحديد الموقع الحالي كاملاً: GPS + Geocoding + مطابقة المدينة.
  static Future<TouryResolvedLocation> resolveCurrentLocation() async {
    try {
      final position = await getHighAccuracyPosition();
      if (position == null) {
        return TouryResolvedLocation(
          success: false,
          errorMessage: 'dialog_location_error'.tr(),
        );
      }
      return resolveFromCoordinates(position);
    } catch (e) {
      return TouryResolvedLocation(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// تحليل إحداثيات معيّنة وربطها بمدينة التطبيق.
  static Future<TouryResolvedLocation> resolveFromCoordinates(
    LatLng position,
  ) async {
    final inSaudi = SaudiCityRegistry.isWithinSaudiArabia(position);
    final bboxCity = SaudiCityRegistry.cityFromCoordinates(position);
    final geocode = await _reverseGeocode(
      position,
      countryCode: inSaudi || bboxCity != null ? 'sa' : null,
    );

    if (!geocode.succeeded) {
      return _resolveWithoutGeocode(position, bboxCity);
    }

    var countryName = geocode.countryName ?? 'country_saudi'.tr();
    if (inSaudi) {
      countryName = 'country_saudi'.tr();
    }
    final fullAddress = geocode.fullAddress;
    final geocodeCity = geocode.cityName;

    final villageResult = await _matchVillage(
      position: position,
      candidates: [
        if (geocodeCity != null) geocodeCity,
        ...geocode.candidates,
        if (bboxCity != null) bboxCity.displayNameAr,
        ...?bboxCity?.aliases,
      ],
      bboxCity: bboxCity,
    );

    final country = await _matchCountry(
      countryName,
      position,
      bboxCity,
      countryCode: geocode.countryCode,
    );
    final outsideCoverage = country == null && !inSaudi && bboxCity == null;

    return TouryResolvedLocation(
      success: !outsideCoverage &&
          (villageResult.village != null ||
              geocodeCity != null ||
              country != null),
      position: position,
      fullAddress: fullAddress,
      countryName: outsideCoverage ? null : (country?.naim ?? countryName),
      cityName: outsideCoverage
          ? null
          : (villageResult.village?.naim ??
              geocodeCity ??
              bboxCity?.displayNameAr),
      village: outsideCoverage ? null : villageResult.village,
      country: country,
      geocodeResponse: geocode.raw,
      resolutionMethod: villageResult.method,
      isOutsideCoverage: outsideCoverage,
      errorMessage: outsideCoverage
          ? null
          : (villageResult.village == null && geocodeCity == null
              ? 'location_city_unresolved'.tr()
              : null),
    );
  }

  static Future<
      ({
        bool succeeded,
        dynamic raw,
        String? cityName,
        String? countryName,
        String? countryCode,
        String? fullAddress,
        List<String> candidates,
      })> _reverseGeocode(
    LatLng position, {
    String? countryCode,
  }) async {
    final lat = functions.latitudeFromLocation(position) ??
        position.latitude.toString();
    final lng =
        functions.longFromLocation(position) ?? position.longitude.toString();

    final openCage = await PENmdenhCall.call(
      io: '$lat,$lng',
      countryCode: countryCode,
      language: _geocodingLanguage(),
    );
    if (!openCage.succeeded) {
      return (
        succeeded: false,
        raw: null,
        cityName: null,
        countryName: null,
        countryCode: null,
        fullAddress: null,
        candidates: <String>[],
      );
    }

    final json = openCage.jsonBody;
    return (
      succeeded: true,
      raw: json,
      cityName: PENmdenhCall.resolveCityName(json),
      countryName: PENmdenhCall.dolh(json),
      countryCode: PENmdenhCall.countryCode(json),
      fullAddress: PENmdenhCall.fullAdress(json),
      candidates: PENmdenhCall.placeNameCandidates(json),
    );
  }

  static String _geocodingLanguage() {
    final locale = FFLocalizations.getStoredLocale();
    final code = locale?.languageCode ?? 'en';
    return code == 'zh' ? 'zh-CN' : code;
  }

  static Future<TouryResolvedLocation> _resolveWithoutGeocode(
    LatLng position,
    SaudiCityDefinition? bboxCity,
  ) async {
    final inSaudi = SaudiCityRegistry.isWithinSaudiArabia(position);
    if (!inSaudi && bboxCity == null) {
      return TouryResolvedLocation(
        success: false,
        position: position,
        resolutionMethod: 'geocode_unavailable',
        isOutsideCoverage: false,
        errorMessage: 'location_city_unresolved'.tr(),
      );
    }
    final villageResult = await _matchVillage(
      position: position,
      candidates: bboxCity == null
          ? const []
          : SaudiCityRegistry.allSearchTermsFor(bboxCity),
      bboxCity: bboxCity,
    );
    final country = await _matchCountry(
      'country_saudi'.tr(),
      position,
      bboxCity,
      countryCode: 'sa',
    );
    final outsideCoverage = country == null && !inSaudi && bboxCity == null;

    return TouryResolvedLocation(
      success: !outsideCoverage &&
          (villageResult.village != null || bboxCity != null),
      position: position,
      countryName:
          outsideCoverage ? null : (country?.naim ?? 'country_saudi'.tr()),
      cityName: outsideCoverage
          ? null
          : (villageResult.village?.naim ?? bboxCity?.displayNameAr),
      village: outsideCoverage ? null : villageResult.village,
      country: country,
      resolutionMethod: villageResult.method ?? 'bbox_fallback',
      isOutsideCoverage: outsideCoverage,
      errorMessage: outsideCoverage
          ? null
          : (villageResult.village == null && bboxCity == null
              ? 'dialog_location_error'.tr()
              : null),
    );
  }

  static Future<({VillagesRecord? village, String? method})> _matchVillage({
    required LatLng position,
    required List<String> candidates,
    SaudiCityDefinition? bboxCity,
  }) async {
    final villages = await _loadActiveVillages();
    final normalizedCandidates = candidates
        .map(SaudiCityRegistry.normalizePlaceName)
        .where((s) => s.isNotEmpty)
        .toSet();

    // 1) مطابقة مباشرة بالاسم من Geocoding أو السجل الجغرافي.
    for (final candidate in normalizedCandidates) {
      final match = _findByNormalizedName(villages, candidate);
      if (match != null) {
        return (village: match, method: 'name_match');
      }
    }

    // 2) مطابقة عبر تعريف المدينة (مكة، جدة، المدينة، الطائف).
    SaudiCityDefinition? cityDef = bboxCity;
    cityDef ??= SaudiCityRegistry.cityFromName(candidates.firstOrNull);
    if (cityDef != null) {
      for (final term in SaudiCityRegistry.allSearchTermsFor(cityDef)) {
        final norm = SaudiCityRegistry.normalizePlaceName(term);
        final match = _findByNormalizedName(villages, norm);
        if (match != null) {
          return (village: match, method: 'registry_${cityDef.key.name}');
        }
      }
    }

    // 3) أقرب قرية/مدينة بإحداثياتها المخزّنة (ضمن نفس المدينة إن وُجدت).
    // Tight radius avoids snapping to a far wrong city (was 80–120 km).
    final nearest = _findNearestVillage(
      villages,
      position,
      maxKm: bboxCity != null ? 35 : 45,
      bboxCity: bboxCity,
    );
    if (nearest != null) {
      return (
        village: nearest.record,
        method: 'nearest_${nearest.km.toStringAsFixed(1)}km'
      );
    }

    return (village: null, method: null);
  }

  static VillagesRecord? _findByNormalizedName(
    List<VillagesRecord> villages,
    String normalizedCandidate,
  ) {
    if (normalizedCandidate.isEmpty) return null;
    VillagesRecord? best;
    var bestScore = 0;
    for (final village in villages) {
      final fields = [
        village.naim,
        village.naimciteText,
        village.naimViilMap,
        village.osf,
      ];
      for (final field in fields) {
        final norm = SaudiCityRegistry.normalizePlaceName(field);
        if (norm.isEmpty) continue;
        final score =
            SaudiCityRegistry.nameMatchScore(norm, normalizedCandidate);
        if (score > bestScore) {
          bestScore = score;
          best = village;
        }
      }
    }
    return bestScore > 0 ? best : null;
  }

  static ({VillagesRecord record, double km})? _findNearestVillage(
    List<VillagesRecord> villages,
    LatLng position, {
    required double maxKm,
    SaudiCityDefinition? bboxCity,
  }) {
    Iterable<VillagesRecord> pool = villages;
    if (bboxCity != null) {
      final terms = SaudiCityRegistry.allSearchTermsFor(bboxCity)
          .map(SaudiCityRegistry.normalizePlaceName)
          .where((s) => s.isNotEmpty)
          .toSet();
      final inCity = villages.where((village) {
        final names = [
          village.naim,
          village.naimciteText,
          village.naimViilMap,
          village.osf,
        ].map(SaudiCityRegistry.normalizePlaceName);
        return names.any(
          (name) => terms.any(
            (term) => SaudiCityRegistry.nameMatchScore(name, term) > 0,
          ),
        );
      }).toList();
      if (inCity.isNotEmpty) {
        pool = inCity;
      }
    }

    VillagesRecord? best;
    double bestKm = double.infinity;
    for (final village in pool) {
      final coords = village.latLing;
      if (coords == null) continue;
      final km = functions.geoDistance(position, coords) ?? double.infinity;
      if (km <= maxKm && km < bestKm) {
        bestKm = km;
        best = village;
      }
    }
    if (best == null) return null;
    return (record: best, km: bestKm);
  }

  static Future<CountriesRecord?> _matchCountry(
    String? countryName,
    LatLng position,
    SaudiCityDefinition? bboxCity, {
    String? countryCode,
  }) async {
    final countries = await _loadCountries();
    if (bboxCity != null || SaudiCityRegistry.isWithinSaudiArabia(position)) {
      return _findSaudiCountry(countries);
    }

    final normalizedCode = countryCode?.trim().toLowerCase();
    if (normalizedCode != null && normalizedCode.isNotEmpty) {
      final byCode = countries
          .where(
            (country) => country.isoCode.trim().toLowerCase() == normalizedCode,
          )
          .firstOrNull;
      if (byCode != null) return byCode;
    }

    for (final country in countries) {
      final sw = country.boundsSw;
      final ne = country.boundsNe;
      if (sw == null || ne == null) continue;
      if (position.latitude >= sw.latitude &&
          position.latitude <= ne.latitude &&
          position.longitude >= sw.longitude &&
          position.longitude <= ne.longitude) {
        return country;
      }
    }

    if (countryName == null || countryName.isEmpty) return null;
    final norm = SaudiCityRegistry.normalizePlaceName(countryName);
    for (final country in countries) {
      final names = [
        country.naim,
        country.naimEnglesh,
        country.osf,
        ...country.namesI18n.values,
      ];
      for (final name in names) {
        final n = SaudiCityRegistry.normalizePlaceName(name);
        if (SaudiCityRegistry.namesMatch(n, norm)) {
          return country;
        }
      }
    }
    return null;
  }

  static CountriesRecord? _findSaudiCountry(List<CountriesRecord> countries) {
    final flagged = countries.where((c) => c.saudi).firstOrNull;
    if (flagged != null) return flagged;

    for (final country in countries) {
      final names = [country.naim, country.naimEnglesh, country.osf];
      for (final name in names) {
        final n = SaudiCityRegistry.normalizePlaceName(name);
        if (n.contains('سعود') ||
            n.contains('saudi') ||
            n.contains('ksa') ||
            n.contains('kingdom of saudi')) {
          return country;
        }
      }
    }
    return null;
  }

  /// هل اسمَي الدولة يشيران لنفس الدولة؟
  static bool countryNamesMatch(String? a, String? b) {
    if (a == null || b == null) return false;
    final na = SaudiCityRegistry.normalizePlaceName(a);
    final nb = SaudiCityRegistry.normalizePlaceName(b);
    if (na.isEmpty || nb.isEmpty) return false;
    return na == nb || na.contains(nb) || nb.contains(na);
  }

  /// هل اسمَي المدينة يشيران لنفس المدينة؟
  static bool cityNamesMatch(String? a, String? b) {
    if (a == null || b == null) return false;
    if (SaudiCityRegistry.namesMatch(a, b)) return true;
    final na = SaudiCityRegistry.normalizePlaceName(a);
    final nb = SaudiCityRegistry.normalizePlaceName(b);
    if (na.isEmpty || nb.isEmpty) return false;
    return na == nb || na.contains(nb) || nb.contains(na);
  }

  static bool _locationFarFromStored(LatLng gps, LatLng? stored,
      {double maxKm = 35}) {
    if (stored == null) return false;
    final km = functions.geoDistance(gps, stored) ?? 0;
    return km > maxKm;
  }

  /// تحديث المدينة/الدولة المحفوظة من GPS دون مسح السلة.
  /// Display names follow the active UI locale (never force Arabic into ky/ru/en).
  /// Pickup uses the **actual GPS fix**; village is the service-area match only.
  static void applyResolvedToAppState(TouryResolvedLocation resolved) {
    if (resolved.isOutsideCoverage) return;

    final localeKey = touryActiveContentLocaleKey();
    final app = FFAppState();
    app.update(() {
      if (resolved.country != null) {
        app.dolh = resolved.country!.reference;
        app.naimdolh =
            touryLocalizedCountryLabel(resolved.country!, localeKey);
      } else if (resolved.countryName != null &&
          resolved.countryName!.isNotEmpty) {
        // Geocoder string — never push Arabic labels into non-ar UI chrome.
        final name = resolved.countryName!;
        if (localeKey == 'ar' || !touryLooksArabic(name)) {
          app.naimdolh = name;
        }
      }

      if (resolved.village != null) {
        final village = resolved.village!;
        app.villa = village.reference;
        app.villnow = village.reference;
        app.vil = village.reference;
        app.naimvillatext = touryLocalizedVillageLabel(village, localeKey);
        app.villtextnow = app.naimvillatext;
        app.naimmdenh = touryLocalizedCityCiteLabel(village, localeKey);
        app.mdenh = village.cities;
      } else if (resolved.cityName != null && resolved.cityName!.isNotEmpty) {
        final city = resolved.cityName!;
        if (localeKey == 'ar' || !touryLooksArabic(city)) {
          app.naimvillatext = city;
          app.villtextnow = city;
        }
      }

      // Always prefer live GPS for pickup / map center (not village centroid).
      if (resolved.position != null) {
        app.latlngvill = resolved.position;
        app.mkanuserorder = resolved.position;
        app.akrLoceshn = resolved.position;
        app.LOceshtoaddAdress = resolved.coordinatesString;
      }

      if (resolved.fullAddress != null && resolved.fullAddress!.isNotEmpty) {
        app.fullAdress = resolved.fullAddress!;
      }
      app.AllowBooking = true;
      app.IsLnstantAddress = true;
    });

    if (resolved.village != null) {
      TouryFirestoreCache.prefetchMkanFirstPage(resolved.village!.reference);
    }
  }

  /// Re-resolve stored country/city display names after a language change.
  static Future<void> refreshStoredGeoLabels() async {
    final app = FFAppState();
    final localeKey = touryActiveContentLocaleKey();
    try {
      final countryRef = app.dolh;
      if (countryRef != null) {
        final country = await CountriesRecord.getDocumentOnce(countryRef);
        app.naimdolh = touryLocalizedCountryLabel(country, localeKey);
      }
      final villageRef = app.villnow ?? app.villa ?? app.vil;
      if (villageRef != null) {
        final village = await VillagesRecord.getDocumentOnce(villageRef);
        app.naimvillatext = touryLocalizedVillageLabel(village, localeKey);
        app.villtextnow = app.naimvillatext;
        app.naimmdenh = touryLocalizedCityCiteLabel(village, localeKey);
      }
      app.update(() {});
    } catch (e) {
      // ignore: avoid_print
      print('refreshStoredGeoLabels failed: $e');
    }
  }

  /// مزامنة الموقع المحفوظ عند فتح التطبيق إذا كان قديماً أو خاطئاً.
  /// Always prefers a fresh GPS fix so the user does not need a manual locate tap.
  static Future<bool> syncPersistedLocationFromGps() async {
    try {
      final resolved = await resolveCurrentLocation();
      if (resolved.position == null || resolved.isOutsideCoverage) {
        return false;
      }

      // Always re-bind on open: GPS pickup + matched country/city for service area.
      applyResolvedToAppState(resolved);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// مزامنة الدولة المخزّنة مع موقع GPS الحالي.
  static Future<TouryCountrySyncResult> syncCountryFromGps({
    String? storedCountryName,
    DocumentReference? storedCountryRef,
    String? storedCityName,
    LatLng? storedCityCoords,
  }) async {
    final resolved = await resolveCurrentLocation();
    if (resolved.position == null) {
      return const TouryCountrySyncResult(gpsResolved: false);
    }

    if (resolved.isOutsideCoverage) {
      return TouryCountrySyncResult(
        gpsResolved: true,
        resolved: resolved,
        isOutsideCoverage: true,
      );
    }

    final detected = resolved.country;
    final detectedName = detected?.naim ?? resolved.countryName ?? '';
    final detectedCity = resolved.village?.naim ?? resolved.cityName ?? '';
    final hasStored =
        storedCountryName != null && storedCountryName.trim().isNotEmpty;
    final hasStoredCity =
        storedCityName != null && storedCityName.trim().isNotEmpty;

    final cityMismatch = hasStoredCity &&
        detectedCity.isNotEmpty &&
        !cityNamesMatch(storedCityName, detectedCity);
    final distanceMismatch = _locationFarFromStored(
      resolved.position!,
      storedCityCoords,
    );
    final wasCityCorrected = cityMismatch || distanceMismatch;

    if (!hasStored) {
      return TouryCountrySyncResult(
        gpsResolved: true,
        resolved: resolved,
        wasCorrected: detectedName.isNotEmpty,
        wasCityCorrected: detectedCity.isNotEmpty,
      );
    }

    final refMatches = detected != null &&
        storedCountryRef != null &&
        storedCountryRef.path == detected.reference.path;

    if (refMatches || countryNamesMatch(storedCountryName, detectedName)) {
      if (wasCityCorrected) {
        return TouryCountrySyncResult(
          gpsResolved: true,
          resolved: resolved,
          wasCityCorrected: true,
        );
      }
      return TouryCountrySyncResult(
        gpsResolved: true,
        resolved: resolved,
      );
    }

    if (SaudiCityRegistry.isWithinSaudiArabia(resolved.position!)) {
      final saudi = detected ?? _findSaudiCountry(await _loadCountries());
      final corrected = TouryResolvedLocation(
        success: resolved.success || saudi != null,
        position: resolved.position,
        fullAddress: resolved.fullAddress,
        countryName: saudi?.naim ?? 'country_saudi'.tr(),
        cityName: resolved.cityName,
        village: resolved.village,
        country: saudi,
        geocodeResponse: resolved.geocodeResponse,
        resolutionMethod: 'saudi_auto_correct',
      );
      return TouryCountrySyncResult(
        gpsResolved: true,
        resolved: corrected,
        wasCorrected: true,
        wasCityCorrected: wasCityCorrected,
      );
    }

    return TouryCountrySyncResult(
      gpsResolved: true,
      resolved: resolved,
      needsManualSelection: true,
    );
  }

  static Future<List<VillagesRecord>> _loadActiveVillages() async {
    if (_villagesCache != null) return _villagesCache!;
    _villagesCache = await queryVillagesRecordOnce(
      queryBuilder: (q) => q.where('acctev', isEqualTo: true),
    );
    return _villagesCache!;
  }

  static Future<List<CountriesRecord>> _loadCountries() async {
    if (_countriesCache != null) return _countriesCache!;
    _countriesCache = await queryCountriesRecordOnce(
      queryBuilder: (q) => q.where('acctev', isEqualTo: true),
    );
    return _countriesCache!;
  }

  /// إبطال الكاش عند تغيير البيانات يدوياً.
  static void clearCache() {
    _villagesCache = null;
    _countriesCache = null;
  }

  /// إبطال الكاش وإعادة التحميل (مثلاً بعد تغيير الدولة أو تحديث البيانات).
  static Future<void> refreshCache() async {
    clearCache();
    await warmCache();
  }

  /// تحميل مسبق لبيانات الموقع لتسريع أول استخدام.
  static Future<void> warmCache() async {
    try {
      await Future.wait([
        _loadActiveVillages(),
        _loadCountries(),
      ]);
    } catch (_) {}
  }
}
