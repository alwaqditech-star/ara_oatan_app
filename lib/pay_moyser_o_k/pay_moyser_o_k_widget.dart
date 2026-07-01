import 'package:easy_localization/easy_localization.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/core/toury_moyasar.dart';
import '/core/toury_booking_agents.dart';
import '/core/toury_dialogs.dart';
import '/core/toury_firestore_cache.dart';
import '/core/toury_wallet_moyasar.dart';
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
import 'pay_moyser_o_k_model.dart';
export 'pay_moyser_o_k_model.dart';

class PayMoyserOKWidget extends StatefulWidget {
  const PayMoyserOKWidget({
    super.key,
    this.mnwebView,
  });

  final bool? mnwebView;

  static String routeName = 'payMoyserOK';
  static String routePath = '/payMoyserOK';

  @override
  State<PayMoyserOKWidget> createState() => _PayMoyserOKWidgetState();
}

class _PayMoyserOKWidgetState extends State<PayMoyserOKWidget>
    with TickerProviderStateMixin {
  late PayMoyserOKModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PayMoyserOKModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      FFAppState().MyserStartPay = false;
      safeSetState(() {});

      if (widget.mnwebView != false) return;

      if (FFAppState().TypeHgzPAYMOYSER == TypeHgz.Wallet) {
        try {
          final credited = await touryFinalizeWalletTopUpFromMoyasar();
          FFAppState().DonePay = credited;
          safeSetState(() {});
        } catch (e, st) {
          debugPrint('PayMoyserOK wallet: $e\n$st');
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
        _model.apiResult5yz = await MyserGetCall.call(
          id: FFAppState().PayMyserid,
        );

        if (!touryMoyasarHttpOk(_model.apiResult5yz)) {
          FFAppState().DonePay = false;
          if (mounted) {
            TouryDialogs.showSnackBar(
              context,
              'تعذّر التحقق من الدفع. حاول مرة أخرى.',
              type: TouryMessageType.error,
            );
          }
          return;
        }

        final jsonBody = _model.apiResult5yz?.jsonBody ?? '';
        if (!touryMoyasarIsPaid(jsonBody)) {
          FFAppState().DonePay = false;
          if (mounted) {
            TouryDialogs.showSnackBar(
              context,
              'لم يكتمل الدفع. تحقق من البطاقة وحاول مجدداً.',
              type: TouryMessageType.error,
            );
          }
          return;
        }

        FFAppState().DonePay = true;
        safeSetState(() {});

        _model.conOrder = await queryOrderRecordCount();
        final orderPayload = {
          ...createOrderRecordData(
            total: FFAppState().totalAllnow3,
            user: currentUserReference,
            lokeshn: FFAppState().mkanuserorder,
            dataOrder: getCurrentTimestamp,
            cartext: FFAppState().tebycar,
            carRev: FFAppState().typecarRev,
            naimUserText: currentUserDisplayName,
            phoneNumper: valueOrDefault(currentUserDocument?.phoneN, 0),
            addCartNumer: FFAppState().addcart,
            villText: FFAppState().villtextnow,
            citiesUserNow: FFAppState().villnow,
            totalTaim: FFAppState().totalsaat,
            vill: FFAppState().villnow,
            iDorder: ((_model.conOrder ?? 0) + 1).toString(),
            halhOrder: Halh.Pending,
            schedule: FFAppState().dataSchedule,
            fullSchedule: FFAppState().fulltextSchedule,
            halhText: 'بإنتظار قبول المندوب',
            totalApp: FFAppState().totalapp2,
            totalVat: FFAppState().vat2,
            halh: 'بإنتظار قبول المندوب',
            imgProfileClent: currentUserPhoto,
            loceshStreng: FFAppState().mkanuserorder?.toString(),
            allnow: true,
            activeOrder: false,
            totalMndob2: FFAppState().totalmndob3,
            ksm: FFAppState().totalKsm2,
            driverGuide: FFAppState().DriverGuideState == true,
            reviewMndonsend: false,
            retengUser: valueOrDefault<double>(
              functions
                  .averageRating(
                      (currentUserDocument?.reteng.toList() ?? []).toList())
                  ?.toDouble(),
              0.0,
            ),
            srSAAH: FFAppState().srtypecar.toDouble(),
            paymentMethod: PaymentMethod.OnlinePayment,
            idMoyser: touryMoyasarPaymentId(jsonBody),
          ),
          ...mapToFirestore(
            {
              'listAmakn': getAmaknCostmListFirestoreData(
                FFAppState().cartmkss,
              ),
            },
          ),
        };

        await OrderRecord.collection.doc().set(orderPayload);

        final settingsRows = await TouryFirestoreCache.settingsOnce(
          singleRecord: true,
        );
        final nglValue =
            settingsRows.isNotEmpty ? settingsRows.first.ngl : null;

        unawaited(
          touryNotifyAgentsForNewOrder(
            villnow: FFAppState().villnow,
            typecarRev: FFAppState().typecarRev,
            nglValue: nglValue,
            totalsaat: FFAppState().totalsaat,
            totalmndob3: FFAppState().totalmndob3,
            currency: FFAppState().RMZCurrency,
          ),
        );

        FFAppState().totalmndob3 = 0.0;
        safeSetState(() {});
      } catch (e, st) {
        debugPrint('PayMoyserOK init: $e\n$st');
        FFAppState().DonePay = false;
        if (mounted) {
          TouryDialogs.showSnackBar(
            context,
            'حدث خطأ أثناء حفظ الطلب. تواصل مع الدعم إن تم خصم المبلغ.',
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
                            32.0, 20.0, 32.0, 0.0),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: FlutterFlowTheme.of(context).alternate,
                              width: 2.0,
                            ),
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
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                        32.0, 3.0, 32.0, 9.0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: FlutterFlowTheme.of(context).primaryBackground,
                        borderRadius: BorderRadius.circular(2.0),
                        border: Border.all(
                          color: FlutterFlowTheme.of(context).error,
                          width: 1.0,
                        ),
                      ),
                    ),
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
