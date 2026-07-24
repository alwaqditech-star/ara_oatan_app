import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '/backend/backend.dart';
import '/core/toury_geo_content_i18n.dart';
import '/core/toury_google_map_panel.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'dart:async';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:webviewx_plus/webviewx_plus.dart';
import 'citie2_model.dart';
export 'citie2_model.dart';

/// قائمة المدن
class Citie2Widget extends StatefulWidget {
  const Citie2Widget({
    super.key,
    required this.coun,
    this.naim,
    this.osfdolh,
    this.idcit,
    this.imgDolh,
  });

  final DocumentReference? coun;
  final String? naim;
  final String? osfdolh;
  final DocumentReference? idcit;
  final String? imgDolh;

  static String routeName = 'Citie2';
  static String routePath = '/citie2';

  @override
  State<Citie2Widget> createState() => _Citie2WidgetState();
}

class _Citie2WidgetState extends State<Citie2Widget> {
  late Citie2Model _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  final _countryMapController = Completer<GoogleMapController>();

  double _countryMapZoom(CountriesRecord country) {
    final sw = country.boundsSw;
    final ne = country.boundsNe;
    if (sw == null || ne == null) return 4;
    final latSpan = (ne.latitude - sw.latitude).abs();
    final lngSpan = (ne.longitude - sw.longitude).abs();
    final span = latSpan > lngSpan ? latSpan : lngSpan;
    if (span > 60) return 2.2;
    if (span > 30) return 2.8;
    if (span > 15) return 3.4;
    if (span > 8) return 4.2;
    if (span > 4) return 5;
    return 6;
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => Citie2Model());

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
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 30.0,
            ),
            onPressed: () async {
              context.pop();
            },
          ),
          title: Text(
            "Select region / city".tr(),
            style: FlutterFlowTheme.of(context).headlineMedium.override(
                  fontFamily: FlutterFlowTheme.of(context).headlineMediumFamily,
                  color: Colors.white,
                  fontSize: 16.0,
                  letterSpacing: 0.0,
                  useGoogleFonts:
                      !FlutterFlowTheme.of(context).headlineMediumIsCustom,
                ),
          ),
          actions: [
            // LEFT (MENU)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 10, 0),
              child: FlutterFlowIconButton(
                borderRadius: 20.0,
                buttonSize: 40.0,
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Color(0xFF1F1F1F),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ],
          centerTitle: true,
          elevation: 2.0,
        ),
        body: TouryAdaptiveScope(
          padding: TouryLayout.pagePadding(context),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: TouryLayout.countryHeroHeight(context),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (widget.coun != null)
                        TouryCountryHeroBanner(
                          countryRef: widget.coun!,
                          height: TouryLayout.countryHeroHeight(context),
                        )
                      else
                        TouryNetworkImage(
                          url: widget.imgDolh,
                          width: double.infinity,
                          height: TouryLayout.countryHeroHeight(context),
                          fit: BoxFit.cover,
                        ),
                      Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0x9A1D2428),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              16.0, 64.0, 16.0, 12.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 80.h,
                              ),
                              Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                    0.0, 0.0, 0.0, 8.0),
                                child: Text(
                                  valueOrDefault<String>(
                                    widget.naim,
                                    '-',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: FlutterFlowTheme.of(context)
                                      .displaySmall
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .displaySmallFamily,
                                        color: Colors.white,
                                        fontSize: 18.0,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .displaySmallIsCustom,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.coun != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16.0,
                      16.0,
                      16.0,
                      0.0,
                    ),
                    child: FutureBuilder<CountriesRecord>(
                      future: CountriesRecord.getDocumentOnce(widget.coun!),
                      builder: (context, snapshot) {
                        final country = snapshot.data;
                        if (country?.geoCenter == null) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'country_map'.tr(),
                              style: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    fontFamily: FlutterFlowTheme.of(context)
                                        .titleMediumFamily,
                                    fontWeight: FontWeight.w700,
                                    useGoogleFonts:
                                        !FlutterFlowTheme.of(context)
                                            .titleMediumIsCustom,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            TouryMapPanel(
                              controller: _countryMapController,
                              initialLocation: country!.geoCenter,
                              height: 220,
                              initialZoom: _countryMapZoom(country),
                              showCenterPin: false,
                              showMyLocation: false,
                              borderRadius: 8,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      16.0, 16.0, 0.0, 0.0),
                  child: Text(
                    "List of regions".tr(),
                    style: FlutterFlowTheme.of(context).labelLarge.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).labelLargeFamily,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).labelLargeIsCustom,
                        ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      0.0, 16.0, 0.0, 52.0),
                  child: StreamBuilder<List<CitiesRecord>>(
                    stream: queryCitiesRecord(
                      queryBuilder: (citiesRecord) => citiesRecord
                          .where(
                            'dolh',
                            isEqualTo: widget.coun,
                          )
                          .where(
                            'acctev',
                            isEqualTo: true,
                          )
                          .orderBy('sorting'),
                    ),
                    builder: (context, snapshot) {
                      // Customize what your widget looks like when it's loading.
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
                      List<CitiesRecord> columnCitiesRecordList =
                          snapshot.data!;

                      return Column(
                        mainAxisSize: MainAxisSize.max,
                        children: List.generate(columnCitiesRecordList.length,
                            (columnIndex) {
                          final columnCitiesRecord =
                              columnCitiesRecordList[columnIndex];
                          return Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                                0.0, 0.0, 0.0, 11.0),
                            child: InkWell(
                              splashColor: Colors.transparent,
                              focusColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              onTap: () async {
                                unawaited(
                                  () async {
                                    var confirmDialogResponse =
                                        await showDialog<bool>(
                                              context: context,
                                              builder: (alertDialogContext) {
                                                return WebViewAware(
                                                  child: AlertDialog(
                                                    title: Text(
                                                        'select_region_title'
                                                            .tr()),
                                                    content: Text(
                                                        'select_region_msg'
                                                            .tr()),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                alertDialogContext,
                                                                false),
                                                        child: Text(
                                                            'dialog_no'.tr()),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                alertDialogContext,
                                                                true),
                                                        child: Text(
                                                            'dialog_yes'.tr()),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ) ??
                                            false;
                                  }(),
                                );
                                FFAppState().mdenh =
                                    columnCitiesRecord.reference;
                                FFAppState().naimmdenh =
                                    touryCityName(context, columnCitiesRecord);
                                FFAppState().vil = columnCitiesRecord.vil;
                                FFAppState().mapNEW = null;
                                FFAppState().ismapview = false;
                                FFAppState().villa = columnCitiesRecord.vil;
                                FFAppState().update(() {});

                                context.pushNamed(ListWidget.routeName);
                              },
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius: const BorderRadius.only(
                                            bottomLeft: Radius.circular(22.0),
                                            bottomRight: Radius.circular(22.0),
                                            topLeft: Radius.circular(22.0),
                                            topRight: Radius.circular(22.0),
                                          ),
                                          child: TouryNetworkImage(
                                            url: columnCitiesRecord.img,
                                            documentId:
                                                columnCitiesRecord.reference.id,
                                            placeName: touryCityName(
                                                context, columnCitiesRecord),
                                            width: double.infinity,
                                            height: TouryLayout.cardImageHeight(
                                                context),
                                            fit: BoxFit.cover,
                                            borderRadius:
                                                BorderRadius.circular(22.0),
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsetsDirectional
                                                      .fromSTEB(
                                                      0.0, 8.0, 0.0, 0.0),
                                              child: Text(
                                                touryCityName(context,
                                                    columnCitiesRecord),
                                                style:
                                                    FlutterFlowTheme.of(context)
                                                        .bodyLarge
                                                        .override(
                                                          fontFamily:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .bodyLargeFamily,
                                                          letterSpacing: 0.0,
                                                          useGoogleFonts:
                                                              !FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyLargeIsCustom,
                                                        ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        FutureBuilder<int>(
                                          future: TouryFirestoreCache.mkanCount(
                                            cacheKey:
                                                'city:${columnCitiesRecord.reference.path}',
                                            queryBuilder: (mkanRecord) =>
                                                mkanRecord
                                                    .where(
                                                      'id_cit',
                                                      isEqualTo:
                                                          columnCitiesRecord
                                                              .reference,
                                                    )
                                                    .where(
                                                      'acctev',
                                                      isEqualTo: true,
                                                    ),
                                          ),
                                          builder: (context, snapshot) {
                                            // Customize what your widget looks like when it's loading.
                                            if (!snapshot.hasData) {
                                              return Center(
                                                child: SizedBox(
                                                  width: 50.0,
                                                  height: 50.0,
                                                  child: SpinKitChasingDots(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primary,
                                                    size: 50.0,
                                                  ),
                                                ),
                                              );
                                            }
                                            int rowCount = snapshot.data!;

                                            return Row(
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsetsDirectional
                                                          .fromSTEB(
                                                          0.0, 4.0, 0.0, 0.0),
                                                  child: RichText(
                                                    textScaler:
                                                        MediaQuery.of(context)
                                                            .textScaler,
                                                    text: TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text:
                                                              "Number of destinations:"
                                                                  .tr(),
                                                          style:
                                                              const TextStyle(),
                                                        ),
                                                        TextSpan(
                                                          text: rowCount
                                                              .toString(),
                                                          style: TextStyle(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .primary,
                                                          ),
                                                        )
                                                      ],
                                                      style: FlutterFlowTheme
                                                              .of(context)
                                                          .labelSmall
                                                          .override(
                                                            fontFamily:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmallFamily,
                                                            letterSpacing: 0.0,
                                                            useGoogleFonts:
                                                                !FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelSmallIsCustom,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: double.infinity,
                                    height: 44.0,
                                    decoration: BoxDecoration(
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      borderRadius: const BorderRadius.only(
                                        bottomLeft: Radius.circular(12.0),
                                        bottomRight: Radius.circular(12.0),
                                        topLeft: Radius.circular(0.0),
                                        topRight: Radius.circular(0.0),
                                      ),
                                    ),
                                    alignment:
                                        const AlignmentDirectional(0.0, 0.0),
                                    child: Text(
                                      "Specify the region".tr(),
                                      style: FlutterFlowTheme.of(context)
                                          .bodyMedium
                                          .override(
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
                                                    .bodyMediumFamily,
                                            color: Colors.white,
                                            letterSpacing: 0.0,
                                            useGoogleFonts:
                                                !FlutterFlowTheme.of(context)
                                                    .bodyMediumIsCustom,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
