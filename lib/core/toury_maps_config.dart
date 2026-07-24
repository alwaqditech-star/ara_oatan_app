import '/flutter_flow/lat_lng.dart';

/// مفتاح Google Maps المستخدم في الخرائط وبحث الأماكن (Places).
abstract final class TouryMapsConfig {
  TouryMapsConfig._();

  static const String googleMapsApiKey =
      'AIzaSyD5G1uXTPM2DP-5ZkeLQA_7FsFjxNWOIzM';

  /// Legacy map center used only when UI must paint a map shell before GPS.
  /// Do NOT treat this as the user's real location (H-03).
  static const LatLng mapShellCenter = LatLng(21.4225, 39.8262);
  @Deprecated('Use mapShellCenter or null — never invent Riyadh as GPS')
  static const LatLng defaultCenter = mapShellCenter;
  static const double defaultZoom = 14.0;

  static bool isUsableCoordinate(LatLng? value) {
    if (value == null) return false;
    final lat = value.latitude;
    final lng = value.longitude;
    if (lat.isNaN || lng.isNaN || lat.isInfinite || lng.isInfinite) {
      return false;
    }
    // Reject only the null-island pair (0,0), not every zero component.
    if (lat == 0 && lng == 0) return false;
    return lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
  }

  /// Returns [preferred] when valid; otherwise null (caller must wait for GPS).
  static LatLng? resolveLocationOrNull(LatLng? preferred) {
    return isUsableCoordinate(preferred) ? preferred : null;
  }

  /// Prefer real coords; fall back to map shell only for rendering, never as GPS.
  static LatLng resolveLocation(LatLng? preferred, {LatLng? shell}) {
    return resolveLocationOrNull(preferred) ?? (shell ?? mapShellCenter);
  }
}
