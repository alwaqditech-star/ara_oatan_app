import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

/// يحوّل أخطاء Google Sign-In إلى رسالة مفهومة للمستخدم.
String touryGoogleAuthErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'account-exists-with-different-credential' =>
        'auth_google_account_conflict'.tr(),
      'invalid-credential' => 'auth_google_developer_error'.tr(),
      'operation-not-allowed' => 'auth_google_not_enabled'.tr(),
      _ => 'auth_google_failed'.tr(),
    };
  }

  if (error is PlatformException) {
    final code = error.code;
    final message = error.message ?? '';
    if (_isUserCancelled(code, message)) {
      return '';
    }
    if (_isDeveloperMisconfiguration(code, message)) {
      return 'auth_google_developer_error'.tr();
    }
  }

  final text = error.toString();
  if (text.contains('DEVELOPER_ERROR') ||
      text.contains('ApiException: 10') ||
      text.contains('sign_in_failed')) {
    return 'auth_google_developer_error'.tr();
  }

  return 'auth_google_failed'.tr();
}

bool touryGoogleAuthWasCancelled(Object error) {
  if (error is PlatformException) {
    return _isUserCancelled(error.code, error.message ?? '');
  }
  return false;
}

bool _isUserCancelled(String code, String message) {
  return code == 'sign_in_canceled' ||
      code == '12501' ||
      message.contains('12501') ||
      message.toLowerCase().contains('canceled') ||
      message.toLowerCase().contains('cancelled');
}

bool _isDeveloperMisconfiguration(String code, String message) {
  return code == 'sign_in_failed' ||
      code == '10' ||
      message.contains('DEVELOPER_ERROR') ||
      message.contains('ApiException: 10');
}
