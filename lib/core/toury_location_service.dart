import 'package:collection/collection.dart';
import 'package:geolocator/geolocator.dart';

import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/flutter_flow/custom_functions.dart' as functions;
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
    this.needsManualSelection = false,
    this.isOutsideCoverage = false,
  });

  final bool gpsResolved;
  final TouryResolvedLocation? resolved;
  final bool wasCorrected;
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

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: timeout,
      );
      if (position.latitude != 0 && position.longitude != 0) {
        return LatLng(position.latitude, position.longitude);
      }
    } catch (_) {
      // جرّب آخر موقع معروف ثم موقع أقل دقة.
    }

    final lastKnown = await Geolocator.getLastKnownPosition();
    if (lastKnown != null &&
        lastKnown.latitude != 0 &&
        lastKnown.longitude != 0) {
      return LatLng(lastKnown.latitude, lastKnown.longitude);
    }

    final coarse = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: timeout,
    );
    if (coarse.latitude != 0 || coarse.longitude != 0) {
      return LatLng(coarse.latitude, coarse.longitude);
    }
    return null;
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
        return const TouryResolvedLocation(
          success: false,
          errorMessage: 'تعذّر الحصول على إحداثيات الموقع',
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
    final apiResult = await PENmdenhCall.call(
      io:
          '${functions.latitudeFromLocation(position)},${functions.longFromLocation(position)}',
      countryCode: inSaudi || bboxCity != null ? 'sa' : null,
    );

    if (!(apiResult.succeeded)) {
      return _resolveWithoutGeocode(position, bboxCity);
    }

    final json = apiResult.jsonBody;
    final candidates = PENmdenhCall.placeNameCandidates(json);
    var countryName = PENmdenhCall.dolh(json) ?? 'السعودية';
    if (inSaudi) {
      countryName = 'السعودية';
    }
    final fullAddress = PENmdenhCall.fullAdress(json);
    final geocodeCity = PENmdenhCall.resolveCityName(json);

    final villageResult = await _matchVillage(
      position: position,
      candidates: [
        if (geocodeCity != null) geocodeCity,
        ...candidates,
        if (bboxCity != null) bboxCity.displayNameAr,
        ...?bboxCity?.aliases,
      ],
      bboxCity: bboxCity,
    );

    final country = await _matchCountry(countryName, position, bboxCity);
    final outsideCoverage =
        country == null && !inSaudi && bboxCity == null;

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
      geocodeResponse: json,
      resolutionMethod: villageResult.method,
      isOutsideCoverage: outsideCoverage,
      errorMessage: outsideCoverage
          ? null
          : (villageResult.village == null && geocodeCity == null
              ? 'لم نتمكن من تحديد المدينة بدقة'
              : null),
    );
  }

  static Future<TouryResolvedLocation> _resolveWithoutGeocode(
    LatLng position,
    SaudiCityDefinition? bboxCity,
  ) async {
    final villageResult = await _matchVillage(
      position: position,
      candidates: bboxCity == null ? const [] : SaudiCityRegistry.allSearchTermsFor(bboxCity),
      bboxCity: bboxCity,
    );
    final country = await _matchCountry('السعودية', position, bboxCity);
    final inSaudi = SaudiCityRegistry.isWithinSaudiArabia(position);
    final outsideCoverage =
        country == null && !inSaudi && bboxCity == null;

    return TouryResolvedLocation(
      success: !outsideCoverage &&
          (villageResult.village != null || bboxCity != null),
      position: position,
      countryName: outsideCoverage ? null : (country?.naim ?? 'السعودية'),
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
              ? 'فشل تحديد الموقع'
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

    // 3) أقرب قرية/مدينة بإحداثياتها المخزّنة.
    final nearest = _findNearestVillage(villages, position, maxKm: 120);
    if (nearest != null) {
      return (village: nearest.record, method: 'nearest_${nearest.km.toStringAsFixed(1)}km');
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
  }) {
    VillagesRecord? best;
    double bestKm = double.infinity;
    for (final village in villages) {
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
    SaudiCityDefinition? bboxCity,
  ) async {
    final countries = await _loadCountries();
    if (bboxCity != null || SaudiCityRegistry.isWithinSaudiArabia(position)) {
      return _findSaudiCountry(countries);
    }

    if (countryName == null || countryName.isEmpty) return null;
    final norm = SaudiCityRegistry.normalizePlaceName(countryName);
    for (final country in countries) {
      final names = [
        country.naim,
        country.naimEnglesh,
        country.osf,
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

  /// مزامنة الدولة المخزّنة مع موقع GPS الحالي.
  static Future<TouryCountrySyncResult> syncCountryFromGps({
    String? storedCountryName,
    DocumentReference? storedCountryRef,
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
    final hasStored =
        storedCountryName != null && storedCountryName.trim().isNotEmpty;

    if (!hasStored) {
      return TouryCountrySyncResult(
        gpsResolved: true,
        resolved: resolved,
        wasCorrected: detectedName.isNotEmpty,
      );
    }

    final refMatches = detected != null &&
        storedCountryRef != null &&
        storedCountryRef.path == detected.reference.path;

    if (refMatches || countryNamesMatch(storedCountryName, detectedName)) {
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
        countryName: saudi?.naim ?? 'السعودية',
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
