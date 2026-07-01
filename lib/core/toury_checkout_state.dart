import '/app_state.dart';
import '/core/toury_payment_labels.dart';

/// هل توجد بيانات موقع/دولة كافية لإكمال الحجز؟
bool touryHasPersistedLocation([FFAppState? state]) {
  final app = state ?? FFAppState();
  final hasCountry = app.dolh != null || app.naimdolh.trim().isNotEmpty;
  final hasVillage = app.villnow != null ||
      app.villa != null ||
      app.naimvillatext.trim().isNotEmpty;
  return hasCountry && hasVillage;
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

  if (app.typeHgz == 0) {
    if (app.DriverGuideState) {
      touch(() => app.typeHgz = 2);
    } else if (app.cartmkss.isNotEmpty || app.addcart > 0) {
      touch(() => app.typeHgz = 1);
    }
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
void touryPrepareCheckoutState() {
  tourySyncBookingFlags();
}

/// هل تُعرض خيارات الحجز (سيارة، عنوان، جدولة، دفع)؟
bool touryBookingOptionsVisible() {
  final app = FFAppState();
  return app.AllowBooking == true || app.typeHgz == 2;
}

/// هل زر «احجز الآن» النقدي يجب أن يظهر؟ (نقداً أو لم يُخترَ الدفع بعد)
bool touryIsCashBookNowPayment(String payth) {
  return touryIsUnsetPaymentValue(payth) || touryIsCashPaymentValue(payth);
}

/// يضبط الدفع نقداً إن لم يُخترَ بعد.
void touryEnsureCashPaymentIfUnset() {
  final app = FFAppState();
  if (touryIsUnsetPaymentValue(app.payth)) {
    app.payth = TouryPaymentKeys.cash;
  }
}
