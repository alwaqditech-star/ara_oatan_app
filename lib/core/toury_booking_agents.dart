import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';

/// إشعار المناديب في الخلفية — لا يُبطّئ رسالة نجاح الحجز.
Future<void> touryNotifyAgentsForNewOrder({
  required DocumentReference? villnow,
  required dynamic typecarRev,
  required dynamic nglValue,
  required int totalsaat,
  required double totalmndob3,
  required String currency,
}) async {
  try {
    final agents = await queryUserRecordOnce(
      queryBuilder: (userRecord) => userRecord
          .where('mndob_vill', isEqualTo: villnow)
          .where('actev_mndob', isEqualTo: true)
          .where('ismndom', isEqualTo: true)
          .where('ismndob', isEqualTo: true)
          .where('mndob_type_car', isEqualTo: typecarRev)
          .where('ngl', isEqualTo: nglValue),
    );
    var remaining = await queryUserRecordCount(
      queryBuilder: (userRecord) => userRecord
          .where('mndob_vill', isEqualTo: villnow)
          .where('actev_mndob', isEqualTo: true)
          .where('ismndom', isEqualTo: true)
          .where('ismndob', isEqualTo: true)
          .where('mndob_type_car', isEqualTo: typecarRev)
          .where('ngl', isEqualTo: nglValue),
    );

    for (final agent in agents) {
      if (remaining <= 0) break;

      unawaited(
        WatcCall.call(
          to: agent.phoneNumber,
          msg:
              'السلام عليكم أ/ ${agent.displayName}نفيدكم بوجود طلب جديد في تطبيق \"توري تاكسي\" لمدة *${totalsaat.toString()}ساعات  *مع عائد مالي قدره *${totalmndob3.toString()}$currency*                    نرجو منكم التكرم بقبول الطلب من خلال الدخول إلى التطبيق في أقرب وقت ممكن.مع خالص التحية والتقدير،\"                              فريق دعم تطبيق \"توري تاكسي( هذه الرسالة تمت بشكل ألي من خلال التطبيق (يمكنك الدخول الى تطبيق المندوب',
        ),
      );

      triggerPushNotification(
        notificationTitle: 'طلب جديد',
        notificationText:
            'نفيدكم بوجود طلب جديد في تطبيق \"توري تاكسي\" لمدة *${totalsaat.toString()}ساعات  *مع عائد مالي قدره *${totalmndob3.toString()}$currency*                    نرجو منكم التكرم بقبول الطلب من خلال الدخول إلى التطبيق في أقرب وقت ممكن.مع خالص التحية والتقدير،\"',
        userRefs: [agent.reference],
        initialPageName: 'List',
        parameterData: {},
      );
      remaining--;
    }
  } catch (e, st) {
    debugPrint('touryNotifyAgentsForNewOrder: $e\n$st');
  }
}
