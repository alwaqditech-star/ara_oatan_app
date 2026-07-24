import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '/app_state.dart';
import '/backend/backend.dart';
import '/core/app_ux_widgets.dart';
import '/core/toury_brand_widgets.dart';
import '/core/toury_payment_labels.dart';
import '/flutter_flow/flutter_flow_util.dart';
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
  void initState() {
    super.initState();
    _model = createModel(context, () => PaymentMethods2Model());
  }

  @override
  void dispose() {
    _model.maybeDispose();
    super.dispose();
  }

  void _selectOnline() {
    FFAppState().clearSensitivePaymentSession();
    FFAppState().ElectronicPayment = true;
    FFAppState().payth = TouryPaymentKeys.online;
    Navigator.pop(context);
  }

  void _selectCash() {
    FFAppState().clearSensitivePaymentSession();
    FFAppState().ElectronicPayment = false;
    FFAppState().payth = TouryPaymentKeys.cash;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'ux_choose_payment_method'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TouryPaymentMethodOption(
                icon: Icon(
                  Icons.verified_user_rounded,
                  color: theme.colorScheme.primary,
                  size: 28,
                ),
                label: 'ux_card_payment_network'.tr(),
                iconColor: theme.colorScheme.primary,
                onTap: _selectOnline,
              ),
              const SizedBox(height: 12),
              StreamBuilder<List<SettingsRecord>>(
                stream: TouryFirestoreCache.settingsStream(singleRecord: true),
                builder: (context, snapshot) {
                  final cashEnabled = snapshot.hasData &&
                      snapshot.data!.isNotEmpty &&
                      snapshot.data!.first.oKcash;
                  if (!cashEnabled) return const SizedBox.shrink();
                  return TouryPaymentMethodOption(
                    icon: Icon(
                      Icons.payments_outlined,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                    label: 'ux_cash_payment'.tr(),
                    iconColor: theme.colorScheme.primary,
                    onTap: _selectCash,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
