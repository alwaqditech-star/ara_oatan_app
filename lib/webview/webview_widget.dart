import 'dart:async';

import 'package:easy_localization/easy_localization.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/backend/schema/enums/enums.dart';
import '/core/toury_payment_verify.dart';
import '/core/toury_ngenius_service.dart';
import '/core/toury_wallet_ngenius.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_web_view.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/core/toury_wallet_ngenius.dart';
import '/index.dart';
import '/wallet/screens/walletscreen.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webviewx_plus/webviewx_plus.dart';
import 'webview_model.dart';
export 'webview_model.dart';

class WebviewWidget extends StatefulWidget {
  const WebviewWidget({
    super.key,
    required this.url,
  });

  final String? url;

  static String routeName = 'webview';
  static String routePath = '/webview';

  @override
  State<WebviewWidget> createState() => _WebviewWidgetState();
}

class _WebviewWidgetState extends State<WebviewWidget> {
  late WebviewModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  Timer? _verifyTimer;
  bool _finalizingPayment = false;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => WebviewModel());
    _startThreeDsPolling();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  void _startThreeDsPolling() {
    _verifyTimer?.cancel();
    _verifyTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (_finalizingPayment || !mounted) return;

      final orderId = FFAppState().paymentOrderId.trim();
      if (orderId.isEmpty) return;

      final verify = await touryVerifyGatewayPayment(orderId);
      if (verify.isFailed) {
        _verifyTimer?.cancel();
        if (!mounted) return;
        FFAppState().update(() {
          FFAppState().DonePay = false;
          FFAppState().paymentInProgress = false;
        });
        context.pushReplacementNamed(
          PaymentConfirmWidget.routeName,
          queryParameters: {
            'fromWebView': serializeParam(true, ParamType.bool),
          }.withoutNulls,
        );
        return;
      }

      if (!verify.isPaid) return;

      _finalizingPayment = true;
      _verifyTimer?.cancel();

      if (FFAppState().paymentFlowKind == TypeHgz.Wallet) {
        final credited = await touryFinalizeWalletTopUp();
        FFAppState().update(() {
          FFAppState().DonePay = credited;
          FFAppState().paymentInProgress = false;
        });
        if (!mounted) return;
        context.goNamed(List22TaskOverviewResponsiveWidget.routeName);
        return;
      }

      if (FFAppState().paymentFlowKind == TypeHgz.Saat) {
        final finalized = await TouryNGeniusService.finalizeExtraHours(
          sessionId: verify.orderId ?? orderId,
        );
        FFAppState().update(() {
          FFAppState().DonePay = TouryNGeniusService.httpOk(finalized);
          FFAppState().paymentInProgress = false;
        });
        if (!mounted) return;
        context.goNamed(List22TaskOverviewResponsiveWidget.routeName);
        return;
      }

      if (!mounted) return;
      context.pushReplacementNamed(
        PaymentConfirmWidget.routeName,
        queryParameters: {
          'fromWebView': serializeParam(false, ParamType.bool),
        }.withoutNulls,
      );
    });
  }

  @override
  void dispose() {
    _verifyTimer?.cancel();
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).primary,
          automaticallyImplyLeading: false,
          title: Align(
            alignment: const AlignmentDirectional(0.0, 0.0),
            child: Text(
              FFLocalizations.of(context).getText(
                'xnttfo6b' /* Pay the reservation fee */,
              ),
              style: FlutterFlowTheme.of(context).labelMedium.override(
                    fontFamily: 'cairo',
                    color: FlutterFlowTheme.of(context).secondaryBackground,
                    fontSize: 18.0,
                    letterSpacing: 0.0,
                  ),
            ),
          ),
          actions: const [],
          centerTitle: false,
          elevation: 2.0,
        ),
        body: SafeArea(
          top: true,
          child: Column(
            children: [
              Flexible(
                flex: 0,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                                0.0, 3.0, 0.0, 3.0),
                            child: FFButtonWidget(
                              onPressed: () async {
                                final verify = await touryVerifyGatewayPayment(
                                  FFAppState().paymentOrderId,
                                );
                                if (verify.isPending) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            'payment_pending_message'.tr())),
                                  );
                                  return;
                                }
                                if (!verify.isPaid) {
                                  FFAppState().DonePay = false;
                                  if (!context.mounted) return;
                                  context.pushReplacementNamed(
                                    PaymentConfirmWidget.routeName,
                                    queryParameters: {
                                      'fromWebView': serializeParam(
                                        true,
                                        ParamType.bool,
                                      ),
                                    }.withoutNulls,
                                  );
                                  return;
                                }

                                if (FFAppState().paymentFlowKind ==
                                    TypeHgz.Wallet) {
                                  final credited =
                                      await touryFinalizeWalletTopUp();
                                  if (!context.mounted) return;
                                  if (credited) {
                                    context.goNamed(
                                      List22TaskOverviewResponsiveWidget
                                          .routeName,
                                    );
                                  }
                                  return;
                                }

                                if (FFAppState().paymentFlowKind ==
                                    TypeHgz.Saat) {
                                  final finalized = await TouryNGeniusService
                                      .finalizeExtraHours(
                                    sessionId: verify.orderId ??
                                        FFAppState().paymentOrderId,
                                  );
                                  if (!TouryNGeniusService.httpOk(finalized)) {
                                    return;
                                  }
                                  FFAppState().DonePay = true;
                                  FFAppState().paymentInProgress = false;
                                  FFAppState().clearSensitivePaymentSession();
                                  if (!context.mounted) return;
                                  context.goNamed(
                                    List22TaskOverviewResponsiveWidget
                                        .routeName,
                                  );
                                  return;
                                }

                                if (!context.mounted) return;
                                context.pushReplacementNamed(
                                  PaymentConfirmWidget.routeName,
                                  queryParameters: {
                                    'fromWebView': serializeParam(
                                      false,
                                      ParamType.bool,
                                    ),
                                  }.withoutNulls,
                                );
                              },
                              text: FFLocalizations.of(context).getText(
                                'mu3vm7cj' /* Close Page */,
                              ),
                              icon: const Icon(
                                Icons.close,
                                size: 15.0,
                              ),
                              options: FFButtonOptions(
                                height: 30.4,
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                    16.0, 0.0, 16.0, 0.0),
                                iconPadding:
                                    const EdgeInsetsDirectional.fromSTEB(
                                        0.0, 0.0, 0.0, 0.0),
                                color: FlutterFlowTheme.of(context).error,
                                textStyle: FlutterFlowTheme.of(context)
                                    .titleSmall
                                    .override(
                                      fontFamily: 'cairo',
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                      fontSize: 12.0,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.normal,
                                    ),
                                elevation: 0.0,
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                    3.0, 2.0, 3.0, 0.0),
                                child: Text(
                                  FFLocalizations.of(context).getText(
                                    'b9sdhl84' /* Please do not close the page u... */,
                                  ),
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        color:
                                            FlutterFlowTheme.of(context).error,
                                        fontSize: 11.0,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return FlutterFlowWebView(
                      content: widget.url!,
                      bypass: false,
                      height: constraints.maxHeight,
                      verticalScroll: false,
                      horizontalScroll: false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
