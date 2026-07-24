import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '/app_state.dart';
import '/core/app_design_system.dart';
import '/core/toury_payment_labels.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Compatibility route kept for old links. Card details are entered only on
/// the Network International hosted payment page.
class AddPaymentCardWidget extends StatelessWidget {
  const AddPaymentCardWidget({super.key});

  static String routeName = 'AddPaymentCard';
  static String routePath = '/addPaymentCard';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
      appBar: AppBar(
        title: Text('ux_card_payment_network'.tr()),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => context.safePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: TouryBrand.tealLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 36,
                      color: TouryBrand.tealDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'ux_card_payment_network'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () {
                      FFAppState().clearSensitivePaymentSession();
                      FFAppState().ElectronicPayment = true;
                      FFAppState().payth = TouryPaymentKeys.online;
                      context.safePop();
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: Text('dialog_continue'.tr()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
