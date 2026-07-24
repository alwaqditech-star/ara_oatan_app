import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '/app_state.dart';
import '/core/toury_payment_labels.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'addpay_model.dart';

export 'addpay_model.dart';

class AddpayWidget extends StatefulWidget {
  const AddpayWidget({super.key});

  static String routeName = 'addpay';
  static String routePath = '/addpay';

  @override
  State<AddpayWidget> createState() => _AddpayWidgetState();
}

class _AddpayWidgetState extends State<AddpayWidget> {
  late AddpayModel _model;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AddpayModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _continueWithNGenius() {
    FFAppState().clearSensitivePaymentSession();
    FFAppState().ElectronicPayment = true;
    FFAppState().payth = TouryPaymentKeys.online;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('ux_choose_payment_method'.tr())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.lock_person_rounded,
                size: 64,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                'ux_card_payment_network'.tr(),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Please do not close the page until the payment is completed'.tr(),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _continueWithNGenius,
                icon: const Icon(Icons.open_in_browser_rounded),
                label: Text('ux_choose_payment_method'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
