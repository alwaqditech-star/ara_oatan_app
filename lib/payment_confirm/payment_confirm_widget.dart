import 'package:easy_localization/easy_localization.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/core/toury_dialogs.dart';
import '/core/toury_firestore_cache.dart';
import '/core/toury_payment_notifications.dart';
import '/core/toury_payment_verify.dart';
import '/core/toury_ngenius_service.dart';
import '/core/toury_order_integration.dart';
import '/core/toury_wallet_ngenius.dart';
import 'dart:async';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'payment_confirm_model.dart';
export 'payment_confirm_model.dart';

class PaymentConfirmWidget extends StatefulWidget {
  const PaymentConfirmWidget({
    super.key,
    this.fromWebView,
  });

  /// false عند الوصول بعد إغلاق صفحة 3DS — يُنفَّذ التحقق وإنشاء الطلب.
  final bool? fromWebView;

  static String routeName = 'paymentConfirm';
  static String routePath = '/paymentConfirm';

  @override
  State<PaymentConfirmWidget> createState() => _PaymentConfirmWidgetState();
}

class _PaymentConfirmWidgetState extends State<PaymentConfirmWidget>
    with TickerProviderStateMixin {
  late PaymentConfirmModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PaymentConfirmModel());

    SchedulerBinding.instance.addPostFrameCallback((_) async {
      FFAppState().paymentInProgress = false;
      safeSetState(() {});

      // true = عرض للعرض بعد فشل/إلغاء دون إعادة إنشاء الطلب.
      // false أو null = تحقق من البوابة وأنشئ الطلب.
      if (widget.fromWebView == true) return;

      if (FFAppState().paymentFlowKind == TypeHgz.Wallet) {
        try {
          final credited = await touryFinalizeWalletTopUp();
          FFAppState().DonePay = credited;
          safeSetState(() {});
        } catch (e, st) {
          debugPrint('PaymentConfirm wallet: $e\n$st');
          FFAppState().DonePay = false;
          if (mounted) {
            TouryDialogs.showSnackBar(
              context,
              'wallet_error_generic'.tr(namedArgs: {'error': e.toString()}),
              type: TouryMessageType.error,
            );
          }
        }
        return;
      }

      try {
        final verify = await touryVerifyGatewayPayment(
          FFAppState().paymentOrderId,
        );
        _model.verifyResponse = verify.response;

        if (verify.isPending) {
          FFAppState().DonePay = false;
          if (mounted) {
            TouryDialogs.showSnackBar(
              context,
              'payment_pending_message'.tr(),
              type: TouryMessageType.warning,
            );
          }
          return;
        }

        if (!verify.isPaid) {
          FFAppState().DonePay = false;
          FFAppState().clearSensitivePaymentSession();
          if (mounted) {
            TouryDialogs.showSnackBar(
              context,
              verify.isFailed
                  ? 'payment_failed_message'.tr()
                  : 'payment_verify_error'.tr(),
              type: TouryMessageType.error,
            );
          }
          return;
        }

        FFAppState().DonePay = true;
        safeSetState(() {});

        final gatewayId = verify.orderId ?? FFAppState().paymentOrderId;
        final finalized = await TouryNGeniusService.finalizeBooking(
          sessionId: gatewayId,
          booking: TouryOrderIntegration.cloudBookingPayload(),
        );
        if (!TouryNGeniusService.httpOk(finalized)) {
          throw StateError('Server booking finalization failed.');
        }
        final orderNumber = castToType<String>(
              getJsonField(finalized.jsonBody, r'''$.orderId'''),
            ) ??
            gatewayId;

        final settingsRows = await TouryFirestoreCache.settingsOnce(
          singleRecord: true,
        );
        final nglValue =
            settingsRows.isNotEmpty ? settingsRows.first.ngl : null;

        unawaited(
          touryNotifyAfterSuccessfulOrderPayment(
            villnow: FFAppState().villnow,
            typecarRev: FFAppState().typecarRev,
            nglValue: nglValue,
            totalsaat: FFAppState().totalsaat,
            totalmndob3: FFAppState().totalmndob3,
            currency: FFAppState().RMZCurrency,
            orderIdLabel: orderNumber,
          ),
        );

        FFAppState().totalmndob3 = 0.0;
        FFAppState().clearSensitivePaymentSession();
        safeSetState(() {});
      } catch (e, st) {
        debugPrint('PaymentConfirm init: $e\n$st');
        FFAppState().DonePay = false;
        FFAppState().clearSensitivePaymentSession();
        if (mounted) {
          TouryDialogs.showSnackBar(
            context,
            'payment_order_save_error'.tr(),
            type: TouryMessageType.error,
          );
        }
      }
    });

    animationsMap.addAll({
      'iconOnPageLoadAnimation1': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          RotateEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 600.0.ms,
            begin: 0.0,
            end: 1.0,
          ),
        ],
      ),
      'buttonOnPageLoadAnimation': AnimationInfo(
        loop: true,
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ScaleEffect(
            curve: Curves.easeIn,
            delay: 0.0.ms,
            duration: 600.0.ms,
            begin: const Offset(1.0, 1.0),
            end: const Offset(1.0, 1.0),
          ),
        ],
      ),
      'iconOnPageLoadAnimation2': AnimationInfo(
        loop: true,
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          RotateEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 600.0.ms,
            begin: 0.0,
            end: 1.0,
          ),
        ],
      ),
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      body: SafeArea(
        top: true,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            if (FFAppState().DonePay == true)
              Container(
                width: double.infinity,
                height: 422.6,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                ),
                child: Padding(
                  padding:
                      const EdgeInsetsDirectional.fromSTEB(0.0, 7.0, 0.0, 0.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Container(
                        width: 140.0,
                        height: 140.0,
                        decoration: BoxDecoration(
                          color: FlutterFlowTheme.of(context).primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: FlutterFlowTheme.of(context).primary,
                            width: 2.0,
                          ),
                        ),
                        alignment: const AlignmentDirectional(0.0, 0.0),
                        child: Padding(
                          padding: const EdgeInsets.all(30.0),
                          child: Icon(
                            Icons.check_rounded,
                            color: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            size: 60.0,
                          ).animateOnPageLoad(
                              animationsMap['iconOnPageLoadAnimation1']!),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0.0, 24.0, 0.0, 0.0),
                        child: Text(
                          FFLocalizations.of(context).getText(
                            '4z6c8kax' /* Payment Confirmed! */,
                          ),
                          style: FlutterFlowTheme.of(context)
                              .displaySmall
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .displaySmallFamily,
                                color: FlutterFlowTheme.of(context).primary,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .displaySmallIsCustom,
                              ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            24.0, 8.0, 24.0, 0.0),
                        child: Text(
                          FFLocalizations.of(context).getText(
                            'u59e07ie' /* "Your request has been sent su... */,
                          ),
                          textAlign: TextAlign.center,
                          style: FlutterFlowTheme.of(context)
                              .labelLarge
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .labelLargeFamily,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .labelLargeIsCustom,
                              ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0.0, 14.0, 0.0, 14.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FFButtonWidget(
                              onPressed: () async {
                                context.goNamed(
                                    List22TaskOverviewResponsiveWidget
                                        .routeName);
                              },
                              text: FFLocalizations.of(context).getText(
                                'p9jmmxjk' /* Go to Order */,
                              ),
                              icon: const Icon(
                                Icons.call_missed_outgoing_outlined,
                                size: 15.0,
                              ),
                              options: FFButtonOptions(
                                width: 269.2,
                                height: 50.0,
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                    0.0, 0.0, 0.0, 0.0),
                                iconPadding:
                                    const EdgeInsetsDirectional.fromSTEB(
                                        0.0, 0.0, 0.0, 0.0),
                                color: FlutterFlowTheme.of(context).primary,
                                textStyle: FlutterFlowTheme.of(context)
                                    .bodyLarge
                                    .override(
                                      fontFamily: FlutterFlowTheme.of(context)
                                          .bodyLargeFamily,
                                      color: FlutterFlowTheme.of(context)
                                          .secondaryBackground,
                                      fontSize: 17.0,
                                      letterSpacing: 0.0,
                                      useGoogleFonts:
                                          !FlutterFlowTheme.of(context)
                                              .bodyLargeIsCustom,
                                    ),
                                elevation: 0.0,
                                borderSide: const BorderSide(
                                  color: Colors.transparent,
                                  width: 1.0,
                                ),
                                borderRadius: BorderRadius.circular(40.0),
                              ),
                            ).animateOnPageLoad(
                                animationsMap['buttonOnPageLoadAnimation']!),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (FFAppState().DonePay == false)
              Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Align(
                        alignment: const AlignmentDirectional(0.0, -1.0),
                        child: Icon(
                          Icons.error_sharp,
                          color: FlutterFlowTheme.of(context).error,
                          size: 44.0,
                        ).animateOnPageLoad(
                            animationsMap['iconOnPageLoadAnimation2']!),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0.0, 5.0, 9.0, 5.0),
                        child: Text(
                          FFLocalizations.of(context).getText(
                            'bcn7sdi9' /* The last payment was not compl... */,
                          ),
                          style: FlutterFlowTheme.of(context)
                              .bodyMedium
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .bodyMediumFamily,
                                color: FlutterFlowTheme.of(context).error,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .bodyMediumIsCustom,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            if (FFAppState().DonePay == false)
              Padding(
                padding:
                    const EdgeInsetsDirectional.fromSTEB(0.0, 3.0, 0.0, 3.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FFButtonWidget(
                      onPressed: () async {
                        context.goNamed(
                            List22TaskOverviewResponsiveWidget.routeName);
                      },
                      text: FFLocalizations.of(context).getText(
                        'bu4ebz14' /* Go to Order */,
                      ),
                      icon: const Icon(
                        Icons.call_missed_outgoing_outlined,
                        size: 15.0,
                      ),
                      options: FFButtonOptions(
                        width: 269.2,
                        height: 50.0,
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            0.0, 0.0, 0.0, 0.0),
                        iconPadding: const EdgeInsetsDirectional.fromSTEB(
                            0.0, 0.0, 0.0, 0.0),
                        color: FlutterFlowTheme.of(context).secondaryBackground,
                        textStyle: FlutterFlowTheme.of(context)
                            .bodyLarge
                            .override(
                              fontFamily:
                                  FlutterFlowTheme.of(context).bodyLargeFamily,
                              color: FlutterFlowTheme.of(context).error,
                              fontSize: 17.0,
                              letterSpacing: 0.0,
                              useGoogleFonts: !FlutterFlowTheme.of(context)
                                  .bodyLargeIsCustom,
                            ),
                        elevation: 0.0,
                        borderSide: BorderSide(
                          color: FlutterFlowTheme.of(context).error,
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(40.0),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
