import 'package:ara_oatan_app/core/toury_moyasar.dart';
import 'package:ara_oatan_app/backend/firebase/firebase_app_options.dart';
import 'package:ara_oatan_app/core/saudi_city_registry.dart';
import 'package:ara_oatan_app/core/toury_image.dart';
import 'package:ara_oatan_app/core/toury_resolve_locale.dart';
import 'package:ara_oatan_app/flutter_flow/lat_lng.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('touryResolveDeviceLocale', () {
    test('يطابق العربية عندما تكون لغة الجهاز مدعومة', () {
      expect(
        touryResolveDeviceLocale(
          const [Locale('en'), Locale('ar')],
          deviceLocales: const [Locale('ar', 'SA')],
        ),
        const Locale('ar'),
      );
    });

    test('يعيد الإنجليزية عند عدم دعم لغة الجهاز', () {
      expect(
        touryResolveDeviceLocale(
          const [Locale('en'), Locale('ar')],
          deviceLocales: const [Locale('de')],
        ),
        touryFallbackLocale,
      );
    });
  });

  group('SaudiCityRegistry.normalizePlaceName', () {
    test('يزيل التشكيل والهمزة والـ ال التعريف', () {
      expect(
        SaudiCityRegistry.normalizePlaceName('الْمَدِينَةُ'),
        'مدينه',
      );
      expect(SaudiCityRegistry.normalizePlaceName('مكة'), 'مكه');
      expect(SaudiCityRegistry.normalizePlaceName('Jeddah'), 'jeddah');
    });
  });

  group('SaudiCityRegistry.namesMatch', () {
    test('تطابق تام', () {
      expect(SaudiCityRegistry.namesMatch('مكة', 'مكة'), isTrue);
      expect(SaudiCityRegistry.namesMatch('جدة', 'جده'), isTrue);
    });

    test('تطابق مركّب صحيح', () {
      expect(
        SaudiCityRegistry.namesMatch('مكة', 'مكة المكرمة'),
        isTrue,
      );
      expect(
        SaudiCityRegistry.namesMatch('المدينة المنورة', 'المدينة'),
        isTrue,
      );
    });

    test('يرفض المطابقة الجزئية القصيرة الخاطئة', () {
      expect(SaudiCityRegistry.namesMatch('ري', 'الرياض'), isFalse);
      expect(SaudiCityRegistry.namesMatch('ين', 'ينبع البحر'), isFalse);
      expect(SaudiCityRegistry.namesMatch('طا', 'الطائف'), isFalse);
    });
  });

  group('SaudiCityRegistry.cityFromName', () {
    test('يتعرّف على المدن الرئيسية', () {
      expect(
        SaudiCityRegistry.cityFromName('مكة المكرمة')?.key,
        SaudiCityKey.makkah,
      );
      expect(
        SaudiCityRegistry.cityFromName('Jeddah')?.key,
        SaudiCityKey.jeddah,
      );
      expect(
        SaudiCityRegistry.cityFromName('الطائف')?.key,
        SaudiCityKey.taif,
      );
    });
  });

  group('SaudiCityRegistry.cityFromCoordinates', () {
    test('يحدد مكة من الإحداثيات', () {
      final city = SaudiCityRegistry.cityFromCoordinates(
        const LatLng(21.4225, 39.8262),
      );
      expect(city?.key, SaudiCityKey.makkah);
    });
  });

  group('FirebaseAppOptions', () {
    test('قيم افتراضية متسقة', () {
      expect(FirebaseAppOptions.projectId, isNotEmpty);
      expect(
        FirebaseAppOptions.storageBucket,
        contains(FirebaseAppOptions.projectId),
      );
    });
  });

  group('touryExpandImageUrlCandidates', () {
    test('يوسّع مسار Firebase النسبي', () {
      final urls = touryExpandImageUrlCandidates('mkan/photo.jpg');
      expect(
        urls.any((u) => u.contains('firebasestorage.googleapis.com')),
        isTrue,
      );
      expect(
        urls.any((u) => u.contains(FirebaseAppOptions.storageBucket)),
        isTrue,
      );
    });

    test('يتجاهل القيم الفارغة', () {
      expect(touryExpandImageUrlCandidates(null), isEmpty);
      expect(touryExpandImageUrlCandidates(''), isEmpty);
    });
  });

  group('touryPrioritizeReliableImageUrls', () {
    test('يؤخر روابط Google و JetAdmin', () {
      final google =
          'https://lh3.googleusercontent.com/gps-cs-s/abc=w408-h306-k-no';
      final firebase =
          'https://firebasestorage.googleapis.com/v0/b/tutorial-multi-language-70gx4j.firebasestorage.app/o/mkan%2Fa.jpg?alt=media';
      final jetadmin = 'https://cdn-api.jetadmin.app/files/abc.jpg';
      final sorted = touryPrioritizeReliableImageUrls([
        google,
        jetadmin,
        firebase,
      ]);
      expect(sorted.first, firebase);
      expect(sorted.last, jetadmin);
    });
  });

  group('touryMoyasar', () {
    test('يقرأ حالة الدفع من كائن واحد', () {
      const body = {'id': 'pay_1', 'status': 'paid'};
      expect(touryMoyasarStatus(body), 'paid');
      expect(touryMoyasarPaymentId(body), 'pay_1');
      expect(touryMoyasarIsPaid(body), isTrue);
    });

    test('يقرأ حالة الدفع من قائمة payments', () {
      const body = {
        'payments': [
          {'id': 'pay_2', 'status': 'failed'},
        ],
      };
      expect(touryMoyasarStatus(body), 'failed');
      expect(touryMoyasarIsPaid(body), isFalse);
    });
  });
}
