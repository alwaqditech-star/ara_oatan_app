import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/core/toury_notification_localizer.dart';

Future<void> touryNotifyAgentsForNewOrder({
  required DocumentReference? villnow,
  required dynamic typecarRev,
  required dynamic nglValue,
  required int totalsaat,
  required double totalmndob3,
  required String currency,
}) async {
  try {
    Query buildAgentQuery(Query query) {
      return query
          .where('mndob_vill', isEqualTo: villnow)
          .where('actev_mndob', isEqualTo: true)
          .where('ismndom', isEqualTo: true)
          .where('ismndob', isEqualTo: true)
          .where('mndob_type_car', isEqualTo: typecarRev)
          .where('ngl', isEqualTo: nglValue);
    }

    final agents = await queryUserRecordOnce(queryBuilder: buildAgentQuery);
    for (final agent in agents) {
      final locale = TouryNotificationLocalizer.localeForUser(agent);
      final title = await TouryNotificationLocalizer.text(
        locale,
        'notification_new_order_driver_title',
      );
      final body = await TouryNotificationLocalizer.text(
        locale,
        'notification_new_order_driver_body',
        args: {
          'hours': totalsaat.toString(),
          'amount': totalmndob3.toStringAsFixed(2),
          'currency': currency,
        },
      );

      if (agent.phoneNumber.trim().isNotEmpty) {
        unawaited(WatcCall.call(to: agent.phoneNumber, msg: body));
      }
      triggerPushNotification(
        notificationTitle: title,
        notificationText: body,
        userRefs: [agent.reference],
        initialPageName: 'Now',
        parameterData: const {},
      );
    }
  } catch (error, stackTrace) {
    debugPrint('touryNotifyAgentsForNewOrder: $error\n$stackTrace');
  }
}
