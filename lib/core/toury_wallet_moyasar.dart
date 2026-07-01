import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';

import '/app_state.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/schema/servies/walletservies.dart';
import '/core/toury_moyasar.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// يبدأ شحن المحفظة عبر Moyasar ويعيد رابط 3DS إن وُجد.
Future<ApiCallResponse?> touryStartWalletTopUpMoyasar({
  required String userId,
  required double amountSar,
  required String paymentMethodId,
}) async {
  if (amountSar <= 0) {
    return null;
  }

  final method =
      await PaymentMethodsRecord.getDocumentOnce(
    PaymentMethodsRecord.collection.doc(paymentMethodId),
  );

  final amountHalalas = (amountSar * 100).round();
  final response = await MyserCall.call(
    description:
        '${'wallet_add_description'.tr()} — $currentUserDisplayName',
    amount: amountHalalas,
    name: method.naim,
    number: method.numpercard,
    month: method.mm,
    year: method.yy,
    cvc: method.ccv,
  );

  if (!touryMoyasarCreateReady(response)) {
    return response;
  }

  final paymentId = touryMoyasarPaymentId(response.jsonBody);
  if (paymentId == null || paymentId.isEmpty) {
    return response;
  }

  final app = FFAppState();
  app.update(() {
    app.PayMyserid = paymentId;
    app.walletTopUpAmount = amountSar;
    app.walletTopUpPaymentMethodId = paymentMethodId;
    app.walletTopUpUserId = userId;
    app.TypeHgzPAYMOYSER = TypeHgz.Wallet;
    app.MyserStartPay = true;
    app.DonePay = false;
  });

  return response;
}

/// بعد نجاح الدفع في Moyasar — يُضاف الرصيد للمحفظة (مرة واحدة لكل payment id).
Future<bool> touryFinalizeWalletTopUpFromMoyasar() async {
  final app = FFAppState();
  final paymentId = app.PayMyserid.trim();
  if (paymentId.isEmpty) {
    return false;
  }

  final verify = await MyserGetCall.call(id: paymentId);
  if (!touryMoyasarHttpOk(verify) ||
      !touryMoyasarIsPaid(verify.jsonBody)) {
    return false;
  }

  final userId = app.walletTopUpUserId.isNotEmpty
      ? app.walletTopUpUserId
      : (currentUserUid ?? '');
  final paymentMethodId = app.walletTopUpPaymentMethodId;
  final amount = app.walletTopUpAmount;

  if (userId.isEmpty || paymentMethodId.isEmpty || amount <= 0) {
    return false;
  }

  await WalletService.addMoney(
    userId: userId,
    amount: amount,
    paymentMethodId: paymentMethodId,
    description: 'wallet_add_description'.tr(),
    moyasarPaymentId: paymentId,
  );

  app.update(() {
    app.MyserStartPay = false;
    app.DonePay = true;
    app.walletTopUpAmount = 0;
    app.walletTopUpPaymentMethodId = '';
    app.walletTopUpUserId = '';
  });

  return true;
}

void touryClearWalletMoyasarPending() {
  final app = FFAppState();
  app.update(() {
    app.MyserStartPay = false;
    app.walletTopUpAmount = 0;
    app.walletTopUpPaymentMethodId = '';
    app.walletTopUpUserId = '';
  });
}

/// سحب عبر استرداد Moyasar لإيداع سابق بنفس البطاقة.
Future<void> touryWithdrawWalletViaMoyasar({
  required String userId,
  required double amountSar,
  required String paymentMethodId,
}) async {
  if (amountSar <= 0) {
    throw Exception('Invalid amount');
  }

  final moyasarPaymentId = await WalletService.findMoyasarDepositPaymentId(
    userId: userId,
    paymentMethodId: paymentMethodId,
    minAmount: amountSar,
  );

  if (moyasarPaymentId == null || moyasarPaymentId.isEmpty) {
    throw Exception('wallet_withdraw_no_moyasar_deposit'.tr());
  }

  final amountHalalas = (amountSar * 100).round();
  final refund = await touryRefundMoyasarPayment(
    id: moyasarPaymentId,
    amountHalalas: amountHalalas,
  );

  if (!touryMoyasarHttpOk(refund)) {
    throw Exception(
      touryMoyasarStatus(refund.jsonBody) ?? 'wallet_withdraw_refund_failed'.tr(),
    );
  }

  await WalletService.withdrawMoney(
    userId: userId,
    amount: amountSar,
    paymentMethodId: paymentMethodId,
    description: 'wallet_withdraw_description'.tr(),
    moyasarPaymentId: moyasarPaymentId,
  );
}
