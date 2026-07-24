import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '/app_state.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/enums/enums.dart';
import '/core/toury_ngenius_service.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'add_extra_hours2_model.dart';

export 'add_extra_hours2_model.dart';

class AddExtraHours2Widget extends StatefulWidget {
  const AddExtraHours2Widget({
    super.key,
    required this.idorder,
    required this.srsaah,
    required this.idMndob,
    this.numperOrder,
  });

  final DocumentReference? idorder;
  final double? srsaah;
  final DocumentReference? idMndob;
  final String? numperOrder;

  @override
  State<AddExtraHours2Widget> createState() => _AddExtraHours2WidgetState();
}

class _AddExtraHours2WidgetState extends State<AddExtraHours2Widget> {
  late AddExtraHours2Model _model;
  int _hours = 1;
  bool _submitting = false;

  double get _hourlyRate => widget.srsaah ?? 0;
  double get _total => _hourlyRate * _hours;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AddExtraHours2Model());
  }

  @override
  void dispose() {
    _model.maybeDispose();
    super.dispose();
  }

  Future<void> _startPayment() async {
    if (_submitting || widget.idorder == null || _hourlyRate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('payment_verify_error'.tr())),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      FFAppState().clearSensitivePaymentSession();
      final response = await NGeniusPaymentCall.call(
        description:
            'Touri Taxi extra hours - ${widget.numperOrder ?? widget.idorder!.id}',
        amount: (_total * 100).round(),
        paymentPurpose: 'extra_hours',
        orderPath: widget.idorder!.path,
        extraHours: _hours,
      );
      if (!TouryNGeniusService.createReady(response)) {
        throw StateError('payment_not_ready');
      }

      final sessionId = NGeniusPaymentCall.id(response.jsonBody);
      if (sessionId == null || sessionId.isEmpty) {
        throw StateError('missing_payment_session');
      }
      FFAppState().update(() {
        FFAppState().NumberSaatExtra = _hours;
        FFAppState().totalSaatEXTRA = _total;
        FFAppState().paymentOrderId = sessionId;
        FFAppState().paymentFlowKind = TypeHgz.Saat;
        FFAppState().revOrderSaatExtr = widget.idorder;
        FFAppState().RevMndonSaatExtra = widget.idMndob;
        FFAppState().idOrderSaatEXtra = widget.numperOrder ?? '';
        FFAppState().paymentInProgress = true;
        FFAppState().DonePay = false;
      });

      final paymentUrl = NGeniusPaymentCall.url(response.jsonBody);
      if (!mounted) return;
      if (paymentUrl == null || paymentUrl.isEmpty) {
        final finalized = await TouryNGeniusService.finalizeExtraHours(
          sessionId: sessionId,
        );
        if (!TouryNGeniusService.httpOk(finalized)) {
          throw StateError('payment_not_finalized');
        }
        if (mounted) Navigator.pop(context);
        return;
      }

      context.pushNamed(
        WebviewWidget.routeName,
        queryParameters: {
          'url': serializeParam(paymentUrl, ParamType.String),
        }.withoutNulls,
      );
    } catch (_) {
      FFAppState().clearSensitivePaymentSession();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('payment_verify_error'.tr())),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Need extra hours?'.tr(),
                      style: theme.textTheme.titleLarge?.copyWith(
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
              const SizedBox(height: 16),
              Text(
                'Number of Extra Hours'.tr(),
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed:
                        _hours > 1 ? () => setState(() => _hours--) : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  SizedBox(
                    width: 72,
                    child: Text(
                      '$_hours',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed:
                        _hours < 168 ? () => setState(() => _hours++) : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.verified_user_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text('ux_card_payment_network'.tr()),
                subtitle: Text(
                  '${'Total Amount:'.tr()} ${_total.toStringAsFixed(2)} SAR',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submitting ? null : _startPayment,
                icon: _submitting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.lock_outline_rounded),
                label: Text('Add'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
