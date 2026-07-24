import '/backend/backend.dart';
import '/core/toury_trip_tracking_map.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/core/toury_order_meta.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'map_trdemo_model.dart';
export 'map_trdemo_model.dart';

class MapTrdemoWidget extends StatefulWidget {
  const MapTrdemoWidget({
    super.key,
    required this.idd,
  });

  final DocumentReference? idd;

  static String routeName = 'mapTrdemo';
  static String routePath = '/mapTrdemo';

  @override
  State<MapTrdemoWidget> createState() => _MapTrdemoWidgetState();
}

class _MapTrdemoWidgetState extends State<MapTrdemoWidget> {
  late MapTrdemoModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MapTrdemoModel());
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        resizeToAvoidBottomInset: false,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        appBar: AppBar(
          backgroundColor: FlutterFlowTheme.of(context).primary,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30.0,
            borderWidth: 1.0,
            buttonSize: 60.0,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 30.0,
            ),
            onPressed: () async {
              context.pop();
            },
          ),
          title: Text(
            'map_track_driver_title'.tr(),
            style: FlutterFlowTheme.of(context).labelMedium.override(
                  fontFamily: 'cairo',
                  color: FlutterFlowTheme.of(context).secondaryBackground,
                  fontSize: 16.0,
                  letterSpacing: 0.0,
                ),
          ),
          actions: const [],
          centerTitle: true,
          elevation: 2.0,
        ),
        body: SafeArea(
          top: true,
          child: StreamBuilder<OrderRecord>(
            stream: OrderRecord.getDocument(widget.idd!),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(
                  child: SizedBox(
                    width: 50.0,
                    height: 50.0,
                    child: SpinKitChasingDots(
                      color: FlutterFlowTheme.of(context).primary,
                      size: 50.0,
                    ),
                  ),
                );
              }

              final order = snapshot.data!;
              return Column(
                children: [
                  Expanded(
                    child: TouryTripTrackingMap(
                      order: order,
                      height: MediaQuery.sizeOf(context).height * 0.72,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (order.etaMinutes > 0)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: FlutterFlowTheme.of(context)
                                  .primary
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'map_eta_minutes'.tr(
                                namedArgs: {
                                  'minutes': order.etaMinutes.toString(),
                                },
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'cairo',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        Text(
                          order.naimMndobText.isNotEmpty
                              ? '${'map_driver'.tr()}: ${order.naimMndobText}'
                              : 'map_waiting_driver_location'.tr(),
                          textAlign: TextAlign.center,
                          style: FlutterFlowTheme.of(context).bodyMedium.override(
                                fontFamily: 'cairo',
                                letterSpacing: 0.0,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
