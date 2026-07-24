import 'package:collection/collection.dart';

import '/app_state.dart';
import '/core/toury_payment_labels.dart';
import '/core/toury_pricing.dart';
import '/flutter_flow/lat_lng.dart';

/// هل توجد بيانات موقع/دولة كافية لإكمال الحجز؟
bool touryHasPersistedLocation([FFAppState? state]) {
  final app = state ?? FFAppState();
  final hasCountry = app.dolh != null || app.naimdolh.trim().isNotEmpty;
  final hasVillage = app.villnow != null ||
      app.villa != null ||
      app.naimvillatext.trim().isNotEmpty;
  return hasCountry && hasVillage;
}

/// ساعات مقترحة للرحلة (مع سقف منطقي لتجنب رفض الحجز بالخطأ).
double tourySuggestedTripHours({
  double? previewTimeHours,
  double? osrmTimeMinutes,
  int landmarkCount = 0,
}) {
  var hours = previewTimeHours ?? 0.0;
  if (hours <= 0 && (osrmTimeMinutes ?? 0) > 0) {
    hours = osrmTimeMinutes! / 60.0;
  }
  if (hours <= 0) {
    hours = landmarkCount > 0 ? 1.0 : 0.5;
  }
  return hours.clamp(0.5, 4.0);
}

/// هل ساعات الحجز كافية مقارنة بالتقدير؟
bool touryBookingHoursSufficient({
  required double bookingHours,
  required double suggestedHours,
}) {
  if (bookingHours < 1) return false;
  final required = suggestedHours.ceilToDouble().clamp(1.0, 4.0);
  return bookingHours >= required;
}

/// Central booking rule: roughly two landmarks per booked hour, with a
/// practical ceiling so corrupted carts can never demand hundreds of hours.
int touryMinimumBookingHours({
  required int landmarkCount,
  required bool driverGuide,
}) {
  if (driverGuide || landmarkCount < 3) return 0;
  return ((landmarkCount + 1) ~/ 2).clamp(2, 8);
}

/// ساعات ناقصة للمتابعة (null = كافٍ).
double? touryMissingBookingHours({
  required double bookingHours,
  double? previewTimeHours,
  double? osrmTimeMinutes,
  int landmarkCount = 0,
}) {
  final suggested = tourySuggestedTripHours(
    previewTimeHours: previewTimeHours,
    osrmTimeMinutes: osrmTimeMinutes,
    landmarkCount: landmarkCount,
  );
  if (touryBookingHoursSufficient(
    bookingHours: bookingHours,
    suggestedHours: suggested,
  )) {
    return null;
  }
  final required = suggested.ceilToDouble().clamp(1.0, 4.0);
  return (required - bookingHours).ceilToDouble().clamp(1.0, 4.0);
}

/// هل بيانات الحجز جاهزة لزر «احجز الآن»؟
bool touryCheckoutReadyForBooking([FFAppState? state]) {
  final app = state ?? FFAppState();
  if (app.cartmkss.isEmpty && app.addcart <= 0) return false;
  if (app.mkanuserorder == null) return false;
  if (app.tebycar.trim().isEmpty && app.typecarRev == null) return false;
  if (app.totalsaat < 1) return false;
  if (!app.DriverGuideState &&
      app.Minimumhours >= 2 &&
      app.totalsaat < app.Minimumhours) {
    return false;
  }
  return true;
}

/// مزامنة أعلام الحجز من البيانات المحفوظة (دولة، مدينة، سلة).
void tourySyncBookingFlags() {
  final app = FFAppState();
  var changed = false;

  void touch(void Function() mutate) {
    mutate();
    changed = true;
  }

  if (app.cartmkss.isEmpty && app.addcart > 0) {
    touch(() => app.addcart = 0);
  } else if (app.cartmkss.isNotEmpty && app.addcart != app.cartmkss.length) {
    touch(() => app.addcart = app.cartmkss.length);
  }

  if (app.mkanuserorder == null) {
    final firstLoc =
        app.cartmkss.map((e) => e.loceshn).whereType<LatLng>().firstOrNull;
    if (firstLoc != null) {
      touch(() => app.mkanuserorder = firstLoc);
    } else if (app.latlngvill != null) {
      touch(() => app.mkanuserorder = app.latlngvill);
    } else if (app.akrLoceshn != null) {
      touch(() => app.mkanuserorder = app.akrLoceshn);
    }
  }

  if (app.typeHgz == 0) {
    if (app.DriverGuideState) {
      touch(() => app.typeHgz = 2);
    } else if (app.cartmkss.isNotEmpty || app.addcart > 0) {
      touch(() => app.typeHgz = 1);
    }
  }

  final minimumHours = touryMinimumBookingHours(
    landmarkCount: app.cartmkss.length,
    driverGuide: app.DriverGuideState,
  );
  if (app.Minimumhours != minimumHours) {
    touch(() => app.Minimumhours = minimumHours);
  }

  if (!app.AllowBooking && touryHasPersistedLocation(app)) {
    touch(() {
      app.AllowBooking = true;
      app.villnow ??= app.villa;
      app.villa ??= app.villnow;
      if (app.villtextnow.trim().isEmpty &&
          app.naimvillatext.trim().isNotEmpty) {
        app.villtextnow = app.naimvillatext;
      }
    });
  }

  if (app.typeHgz == 2 && app.DriverGuideState && !app.AllowBooking) {
    touch(() => app.AllowBooking = true);
  }

  if (changed) {
    app.update(() {});
  }
}

/// يهيّئ حالة الحجز قبل فتح صفحة الدفع أو عند تحميلها.
void touryPrepareCheckoutState({bool resetExtraHours = false}) {
  if (resetExtraHours) {
    final app = FFAppState();
    // Never carry last session's extra hours into a new checkout screen.
    app.addhors = 0;
    if (app.saatcar > 0) {
      app.totalsaat = app.saatcar;
    } else if (app.totalsaat < 0) {
      app.totalsaat = 0;
    }
  }
  tourySyncBookingFlags();
  touryRecalculateCheckoutPrice();
}

/// هل تُعرض خيارات الحجز (سيارة، عنوان، جدولة، دفع)؟
bool touryBookingOptionsVisible() {
  final app = FFAppState();
  return app.AllowBooking == true || app.typeHgz == 2;
}

/// هل زر «احجز الآن» النقدي يجب أن يظهر؟
/// يتطلب اختيار نقدي صريح — لا يُسمح بتجاوز اختيار وسيلة الدفع.
bool touryIsCashBookNowPayment(String payth) {
  return touryIsCashPaymentValue(payth);
}

/// True when the user still must pick a payment method before booking.
bool touryRequiresPaymentMethodSelection(String payth) {
  return touryIsUnsetPaymentValue(payth);
}

/// Deprecated: do not auto-convert unset payment to cash.
/// Kept as no-op so older call sites compile while Book now gates on explicit cash.
void touryEnsureCashPaymentIfUnset() {
  // Intentionally empty — forcing cash without user consent caused CRITICAL regression.
}
