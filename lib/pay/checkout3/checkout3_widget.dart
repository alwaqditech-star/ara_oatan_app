import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '/app_state.dart';
import '/core/toury_payment_labels.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'checkout3_model.dart';

export 'checkout3_model.dart';

class Checkout3Widget extends StatefulWidget {
  const Checkout3Widget({super.key});

  static String routeName = 'Checkout3';
  static String routePath = '/checkout3';

  @override
  State<Checkout3Widget> createState() => _Checkout3WidgetState();
}

class _Checkout3WidgetState extends State<Checkout3Widget> {
  late Checkout3Model _model;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => Checkout3Model());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _selectHostedPayment() {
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
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Icon(
              Icons.verified_user_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'ux_card_payment_network'.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please do not close the page until the payment is completed'
                  .tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _selectHostedPayment,
              icon: const Icon(Icons.lock_outline_rounded),
              label: Text('ux_choose_payment_method'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
