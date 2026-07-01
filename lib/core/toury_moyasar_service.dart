import 'dart:convert';

import '/backend/api_requests/api_manager.dart';
import '/backend/cloud_functions/cloud_functions.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// مفتاح Moyasar عبر `--dart-define` فقط (fallback عند تعطّل Cloud Functions).
const _moyasarAuthBasic = String.fromEnvironment('MOYSAR_AUTH_BASIC');

Future<ApiCallResponse> _directMoyasarPost(
  String path,
  Map<String, dynamic> body,
) async {
  if (_moyasarAuthBasic.isEmpty) {
    return const ApiCallResponse(
      null,
      {},
      503,
      exception: 'Moyasar fallback not configured',
    );
  }

  return ApiManager.instance.makeApiCall(
    callName: 'MoyasarDirect',
    apiUrl: 'https://api.moyasar.com/v1/$path',
    callType: ApiCallType.POST,
    headers: {
      'Authorization': 'Basic $_moyasarAuthBasic',
      'Content-Type': 'application/json',
    },
    params: const {},
    body: jsonEncode(body),
    bodyType: BodyType.JSON,
    returnBody: true,
    encodeBodyUtf8: false,
    decodeUtf8: false,
    cache: false,
    isStreamingApi: false,
    alwaysAllowBody: false,
  );
}

Future<ApiCallResponse> _directMoyasarGet(String path) async {
  if (_moyasarAuthBasic.isEmpty) {
    return const ApiCallResponse(
      null,
      {},
      503,
      exception: 'Moyasar fallback not configured',
    );
  }

  return ApiManager.instance.makeApiCall(
    callName: 'MoyasarDirectGet',
    apiUrl: 'https://api.moyasar.com/v1/$path',
    callType: ApiCallType.GET,
    headers: {
      'Authorization': 'Basic $_moyasarAuthBasic',
      'Content-Type': 'application/json',
    },
    params: const {},
    returnBody: true,
    encodeBodyUtf8: false,
    decodeUtf8: false,
    cache: false,
    isStreamingApi: false,
    alwaysAllowBody: false,
  );
}

Future<ApiCallResponse> _directMoyasarRefund(
  String paymentId,
  int? amountHalalas,
) async {
  if (_moyasarAuthBasic.isEmpty) {
    return const ApiCallResponse(
      null,
      {},
      503,
      exception: 'Moyasar fallback not configured',
    );
  }

  return ApiManager.instance.makeApiCall(
    callName: 'MoyasarDirectRefund',
    apiUrl: 'https://api.moyasar.com/v1/payments/$paymentId/refund',
    callType: ApiCallType.POST,
    headers: {
      'Authorization': 'Basic $_moyasarAuthBasic',
      'Content-Type': 'application/json',
    },
    params: const {},
    body: amountHalalas != null
        ? jsonEncode({'amount': amountHalalas})
        : '{}',
    bodyType: BodyType.JSON,
    returnBody: true,
    encodeBodyUtf8: false,
    decodeUtf8: false,
    cache: false,
    isStreamingApi: false,
    alwaysAllowBody: false,
  );
}

/// إنشاء دفعة Moyasar — Cloud Functions أولاً، ثم fallback اختياري.
Future<ApiCallResponse> touryCreateMoyasarPayment({
  required String description,
  required int amount,
  required String name,
  required String number,
  required String cvc,
  required String month,
  required String year,
}) async {
  final data = await makeCloudCall('createMoyasarPayment', {
    'description': description,
    'amount': amount,
    'name': name,
    'number': number,
    'cvc': cvc,
    'month': month,
    'year': year,
  });

  if (!data.containsKey('error') && data.isNotEmpty) {
    return ApiCallResponse(data, const {}, 200);
  }

  return _directMoyasarPost('payments', {
    'amount': amount,
    'currency': 'SAR',
    'description': description,
    'callback_url': 'https://touritaxi.odoo.com/tmt-lm-lj',
    'source': {
      'type': 'creditcard',
      'name': name,
      'number': number.replaceAll(' ', ''),
      'cvc': cvc,
      'month': month,
      'year': year,
    },
  });
}

/// التحقق من حالة الدفع.
Future<ApiCallResponse> touryGetMoyasarPayment({required String id}) async {
  final data = await makeCloudCall('getMoyasarPayment', {'id': id});

  if (!data.containsKey('error') && data.isNotEmpty) {
    return ApiCallResponse(data, const {}, 200);
  }

  return _directMoyasarGet('payments/$id');
}

/// استرداد/إلغاء دفعة.
Future<ApiCallResponse> touryRefundMoyasarPayment({
  required String id,
  int? amountHalalas,
}) async {
  final data = await makeCloudCall('refundMoyasarPayment', {
    'id': id,
    if (amountHalalas != null) 'amount': amountHalalas,
  });

  if (!data.containsKey('error') && data.isNotEmpty) {
    return ApiCallResponse(data, const {}, 200);
  }

  return _directMoyasarRefund(id, amountHalalas);
}

/// بعد إنشاء الدفع — هل يمكن فتح صفحة 3DS؟
bool touryMoyasarCreateReady(ApiCallResponse? response) {
  if (response?.succeeded != true) return false;
  final body = response!.jsonBody;
  return touryMoyasarPaymentId(body) != null &&
      castToType<String>(getJsonField(body, r'''$.source.transaction_url''')) !=
          null;
}

String? touryMoyasarPaymentId(dynamic jsonBody) {
  if (jsonBody == null) return null;
  return castToType<String>(getJsonField(jsonBody, r'''$.id''')) ??
      castToType<String>(getJsonField(jsonBody, r'''$.payments[:].id'''));
}

String? touryMoyasarStatus(dynamic jsonBody) {
  if (jsonBody == null) return null;
  return castToType<String>(getJsonField(jsonBody, r'''$.status''')) ??
      castToType<String>(getJsonField(jsonBody, r'''$.payments[:].status'''));
}

bool touryMoyasarIsPaid(dynamic jsonBody) =>
    touryMoyasarStatus(jsonBody) == 'paid';

bool touryMoyasarHttpOk(ApiCallResponse? response) =>
    response?.succeeded == true;
