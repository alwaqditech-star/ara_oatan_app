# Toury (ara_oatan_app)

تطبيق حجز الجولات السياحية — Flutter + Firebase.

## التشغيل المحلي

```powershell
cd ara_oatan_app-main
flutter pub get
flutter run
```

## البناء للإنتاج

```powershell
flutter build apk --release
# أو
flutter build appbundle --release
```

## الدفع (Moyasar)

**الطريقة المفضلة:** Cloud Functions (`createMoyasarPayment`, `getMoyasarPayment`).

1. فعّل **Blaze (الفوترة)** في Firebase Console
2. انشر الدوال:
   ```powershell
   cd firebase
   firebase deploy --only functions:functions --project tutorial-multi-language-70gx4j
   ```

**Fallback مؤقت** (إذا لم تُفعّل الفوترة بعد):
```powershell
flutter run --dart-define=MOYSAR_AUTH_BASIC=YOUR_BASE64_BASIC_AUTH
```

## Firebase

```powershell
cd firebase
firebase deploy --only firestore:rules,firestore:indexes,storage
```

- **المشروع الحالي:** `tutorial-multi-language-70gx4j`
- قبل الإطلاق العام: أنشئ مشروع Firebase إنتاجي واستبدل `google-services.json` و `GoogleService-Info.plist`.

## App Check (اختياري للتطوير)

```powershell
flutter run --dart-define=ENABLE_FIREBASE_APP_CHECK=true
```

## الاختبارات

```powershell
flutter analyze
flutter test
```

## مسار الحجز الرئيسي

1. `demo_d` — تحديد الموقع
2. `list_vi` — اختيار المعالم
3. `list_car` — اختيار السيارة
4. `checkout66` — الدفع (نقداً أو Moyasar)
5. `payMoyserOK` — تأكيد الدفع الإلكتروني

## قبل النشر على المتجر

- [ ] مشروع Firebase إنتاجي + قواعد أمان
- [ ] نقل مفاتيح Moyasar و WhatsApp إلى Cloud Functions
- [ ] تفعيل App Check في Release
- [ ] Keystore توقيع Release (`android/key.properties`)
- [ ] اختبار الدفع الإلكتروني على جهاز حقيقي
