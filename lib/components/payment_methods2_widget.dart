import 'package:ara_oatan_app/backend/schema/servies/walletservies.dart';
import 'package:ara_oatan_app/backend/schema/walletrecord.dart';
import 'package:ara_oatan_app/wallet/screens/walletscreen.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/core/toury_payment_labels.dart';
import '/core/app_design_system.dart';
import '/core/app_ux_widgets.dart';
import '/core/toury_brand_widgets.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'payment_methods2_model.dart';
export 'payment_methods2_model.dart';

class PaymentMethods2Widget extends StatefulWidget {
  const PaymentMethods2Widget({super.key});

  @override
  State<PaymentMethods2Widget> createState() => _PaymentMethods2WidgetState();
}

class _PaymentMethods2WidgetState extends State<PaymentMethods2Widget> {
  late PaymentMethods2Model _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => PaymentMethods2Model());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  Widget _loadingIndicator() {
    return Center(
      child: SizedBox(
        width: 40,
        height: 40,
        child: SpinKitChasingDots(
          color: TouryBrand.teal,
          size: 40,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: TouryBrand.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: TouryText(
                    FFLocalizations.of(context).getText(
                      'al0g8f6x' /* Quick Pay Options */,
                    ),
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: TouryBrand.tealDark,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  color: TouryBrand.textSecondary,
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StreamBuilder<List<SettingsRecord>>(
                    stream: TouryFirestoreCache.settingsStream(
                      singleRecord: true,
                    ),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return _loadingIndicator();
                      }
                      if (snapshot.data!.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      final rowSettingsRecord = snapshot.data!.first;

                      return Row(
                        children: [
                          if ((isiOS == true) || (isWeb == true))
                            Expanded(
                              child: TouryPaymentMethodOption(
                                icon: Icons.apple,
                                label: FFLocalizations.of(context).getText(
                                  'r6tcuech' /* Apple Pay */,
                                ),
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Connection to Maysar Company Server',
                                        style: TextStyle(
                                          fontFamily: 'cairo',
                                          color: FlutterFlowTheme.of(context)
                                              .secondaryBackground,
                                        ),
                                      ),
                                      duration:
                                          const Duration(milliseconds: 4000),
                                      backgroundColor:
                                          FlutterFlowTheme.of(context).error,
                                    ),
                                  );
                                },
                              ),
                            ),
                          if ((isiOS == true) || (isWeb == true))
                            if (rowSettingsRecord.oKcash == true)
                              const SizedBox(width: 12),
                          if (rowSettingsRecord.oKcash == true)
                            Expanded(
                              child: TouryPaymentMethodOption(
                                icon: FontAwesomeIcons.moneyBillWaveAlt,
                                label: FFLocalizations.of(context).getText(
                                  'sq1u9hl3' /* Cash */,
                                ),
                                iconColor: TouryBrand.teal,
                                onTap: () {
                                  FFAppState().ElectronicPayment = false;
                                  FFAppState().payth = TouryPaymentKeys.cash;
                                  safeSetState(() {});
                                  Navigator.pop(context);
                                },
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  TouryText(
                    FFLocalizations.of(context).getText(
                      'xi5p3g7y' /* Saved Cards */,
                    ),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: TouryBrand.tealDark,
                  ),
                  const SizedBox(height: 12),
                  TouryGradientButton(
                    label: FFLocalizations.of(context).getText(
                      'yb1xhqf0' /* Add New Payment Method */,
                    ),
                    icon: Icons.add_card_rounded,
                    height: 48,
                    onPressed: () {
                      context.pushNamed(AddPaymentCardWidget.routeName);
                    },
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<int>(
                    future: queryPaymentMethodsRecordCount(
                      queryBuilder: (paymentMethodsRecord) =>
                          paymentMethodsRecord
                              .where(
                                'userRev',
                                isEqualTo: currentUserReference,
                              )
                              .where(
                                'acctev',
                                isEqualTo: true,
                              ),
                    ),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return _loadingIndicator();
                      }
                      if (snapshot.data == 0) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: TouryText(
                            FFLocalizations.of(context).getText(
                              'bn6w1us9' /* No cards have been added! */,
                            ),
                            fontSize: 13,
                            color: TouryBrand.textSecondary,
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  Expanded(
                    child: StreamBuilder<List<PaymentMethodsRecord>>(
                      stream: queryPaymentMethodsRecord(
                        queryBuilder: (paymentMethodsRecord) =>
                            paymentMethodsRecord
                                .where(
                                  'userRev',
                                  isEqualTo: currentUserReference,
                                )
                                .where(
                                  'acctev',
                                  isEqualTo: true,
                                )
                                .orderBy('dataAdd', descending: true),
                      ),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return _loadingIndicator();
                        }
                        final cards = snapshot.data!;

                        return ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: cards.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final card = cards[index];
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  FFAppState().CardData = CardDataStruct(
                                    name: card.naim,
                                    number: card.numpercard,
                                    month: card.mm,
                                    year: card.yy,
                                    cvc: card.ccv,
                                  );
                                  FFAppState().ElectronicPayment = true;
                                  FFAppState().payth =
                                      'البطاقة المنتهية بـ  *********${functions.getLast4(card.numpercard)}';
                                  safeSetState(() {});
                                  Navigator.pop(context);
                                },
                                borderRadius: TouryBrand.borderRadiusLg,
                                child: Ink(
                                  decoration: TouryBrand.cardDecoration(
                                    elevated: true,
                                    border: Border.all(
                                      color: TouryBrand.border
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          gradient: TouryBrand.primaryGradient,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.credit_card_rounded,
                                          color: Colors.white,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            TouryText(
                                              card.numpercard,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                              color: TouryBrand.textPrimary,
                                              maxLines: 1,
                                            ),
                                            const SizedBox(height: 2),
                                            TouryText(
                                              FFLocalizations.of(context)
                                                  .getText(
                                                'spdx6tb3' /* Payment Card */,
                                              ),
                                              fontSize: 12,
                                              color: TouryBrand.textSecondary,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: TouryBrand.tealLight,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: TouryText(
                                          FFLocalizations.of(context).getText(
                                            '0bnqnxtj' /* Choice */,
                                          ),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: TouryBrand.tealDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
