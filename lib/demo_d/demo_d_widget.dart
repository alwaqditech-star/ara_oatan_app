import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/flutter_flow/flutter_flow_animations.dart';
import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:collection/collection.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:provider/provider.dart';
import 'package:webviewx_plus/webviewx_plus.dart';
import '/core/app_ux_widgets.dart';
import '/core/toury_checkout_state.dart';
import '/core/toury_firestore_cache.dart';
import '/core/toury_image.dart';
import 'demo_d_model.dart';
export 'demo_d_model.dart';

class DemoDWidget extends StatefulWidget {
  const DemoDWidget({
    super.key,
    bool? isSpeed,
  }) : isSpeed = isSpeed ?? true;

  final bool isSpeed;

  static String routeName = 'demoD';
  static String routePath = '/BookingOption';

  @override
  State<DemoDWidget> createState() => _DemoDWidgetState();
}

class _DemoDWidgetState extends State<DemoDWidget>
    with TickerProviderStateMixin {
  late DemoDModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  LatLng? currentUserLocationValue;

  bool _countrySyncInProgress = false;
  bool _countryMismatchHandled = false;
  bool _outsideCoverage = false;
  bool _outsideCoverageMessageShown = false;
  Timer? _mapGeocodeDebounce;
  LatLng? _lastGeocodedMapCenter;

  static const LatLng _defaultSaudiLocation = LatLng(24.7136, 46.6753);

  void _applyOutsideCoverageState() {
    _outsideCoverage = true;
    _model.dolh = '';
    _model.mdenh = '';
    _model.dol = null;
    _model.resolvedCountry = null;
    _model.resolvedVillage = null;
    FFAppState().naimdolh = '';
    FFAppState().dolh = null;
    FFAppState().naimvillatext = '';
    FFAppState().naimmdenh = '';
    FFAppState().villtextnow = '';
    FFAppState().villa = null;
    FFAppState().villnow = null;
    FFAppState().mdenh = null;
    FFAppState().vil = null;
    FFAppState().AllowBooking = false;
    safeSetState(() {});
  }

  String get _currentCountryLabel {
    if (_outsideCoverage) return '';
    final fromModel = _model.dolh;
    if (fromModel != null && fromModel.trim().isNotEmpty) {
      return fromModel;
    }
    final fromState = FFAppState().naimdolh;
    if (fromState.trim().isNotEmpty) {
      return fromState;
    }
    return 'dialog_location_required'.tr();
  }

  String get _currentCityLabel {
    if (_outsideCoverage) return '';
    if (widget.isSpeed) {
      final fromModel = _model.mdenh;
      if (fromModel != null && fromModel.trim().isNotEmpty) {
        return fromModel;
      }
    }
    final fromState = FFAppState().naimvillatext;
    if (fromState.trim().isNotEmpty) {
      return fromState;
    }
    if (widget.isSpeed) {
      return 'dialog_location_required'.tr();
    }
    return '';
  }

  Future<void> _syncCountryFromGps({bool redirectOnMismatch = true}) async {
    if (_countrySyncInProgress) return;
    _countrySyncInProgress = true;
    try {
      final result = await TouryLocationService.syncCountryFromGps(
        storedCountryName: FFAppState().naimdolh,
        storedCountryRef: FFAppState().dolh,
      );
      if (!mounted) return;

      if (!result.gpsResolved) {
        return;
      }

      if (result.isOutsideCoverage) {
        _applyOutsideCoverageState();
        if (!_outsideCoverageMessageShown) {
          _outsideCoverageMessageShown = true;
          await TouryDialogs.showOutsideCoverage(context);
        }
        return;
      }

      _outsideCoverage = false;
      FFAppState().AllowBooking = true;

      if (result.resolved != null &&
          (result.wasCorrected ||
              _model.dolh == null ||
              _model.dolh!.isEmpty)) {
        await _bindResolvedLocation(result.resolved!);
      }

      if (result.needsManualSelection &&
          redirectOnMismatch &&
          !_countryMismatchHandled) {
        _countryMismatchHandled = true;
        await TouryDialogs.showCountryMismatch(context);
        if (!mounted) return;
        context.pushNamed(LISTCountriesWidget.routeName);
      }
    } catch (e, st) {
      debugPrint('_syncCountryFromGps: $e\n$st');
    } finally {
      _countrySyncInProgress = false;
    }
  }

  final animationsMap = <String, AnimationInfo>{};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => DemoDModel());

    // On page load action.
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      if (FFAppState().MyserStartPay == true) {
        context.pushNamed(
          PayMoyserOKWidget.routeName,
          queryParameters: {
            'mnwebView': serializeParam(
              false,
              ParamType.bool,
            ),
          }.withoutNulls,
        );
        return;
      }
      tourySyncBookingFlags();
      unawaited(_syncCountryFromGps().whenComplete(() {
        if (mounted) safeSetState(() {});
      }));
    });

    animationsMap.addAll({
      'textOnPageLoadAnimation': AnimationInfo(
        trigger: AnimationTrigger.onPageLoad,
        effectsBuilder: () => [
          ScaleEffect(
            curve: Curves.easeInOut,
            delay: 0.0.ms,
            duration: 460.0.ms,
            begin: const Offset(0.0, 1.0),
            end: const Offset(1.0, 1.0),
          ),
        ],
      ),
    });
  }

  @override
  void dispose() {
    _mapGeocodeDebounce?.cancel();
    _model.dispose();

    super.dispose();
  }

  bool _mapMovedEnough(LatLng next) {
    final prev = _lastGeocodedMapCenter;
    if (prev == null) return true;
    final dLat = (next.latitude - prev.latitude).abs();
    final dLng = (next.longitude - prev.longitude).abs();
    return dLat > 0.00045 || dLng > 0.00045;
  }

  void _onMapCameraIdle(LatLng latLng) {
    _model.googleMapsCenter = latLng;
    _model.loceshn = LatLng(latLng.latitude, latLng.longitude);
    if (!_mapMovedEnough(latLng)) return;

    _mapGeocodeDebounce?.cancel();
    _mapGeocodeDebounce = Timer(const Duration(milliseconds: 450), () async {
      if (!mounted) return;
      _lastGeocodedMapCenter = latLng;
      await _resolveLocationBindingFrom(_model.loceshn!);
      if (mounted) safeSetState(() {});
    });
  }

  Future<bool> _bindResolvedLocation(TouryResolvedLocation resolved) async {
    if (resolved.position == null) {
      return false;
    }
    if (resolved.isOutsideCoverage) {
      _applyOutsideCoverageState();
      return false;
    }
    _outsideCoverage = false;
    FFAppState().AllowBooking = true;
    _model.loceshn = resolved.position;
    _model.dolh = resolved.country?.naim ?? resolved.countryName;
    _model.mdenh = resolved.villageName;
    _model.adress = resolved.fullAddress;
    _model.resolvedVillage = resolved.village;
    _model.resolvedCountry = resolved.country;
    _model.dol = resolved.country;
    _model.lastResolved = resolved;
    if (resolved.country != null) {
      FFAppState().dolh = resolved.country!.reference;
      FFAppState().naimdolh = resolved.country!.naim;
    } else if (resolved.countryName != null &&
        resolved.countryName!.isNotEmpty) {
      FFAppState().naimdolh = resolved.countryName!;
    }
    FFAppState().LOceshtoaddAdress = resolved.coordinatesString;
    FFAppState().IsLnstantAddress = true;
    if (resolved.village != null) {
      TouryFirestoreCache.prefetchMkanFirstPage(resolved.village!.reference);
    }
    safeSetState(() {});
    return resolved.success ||
        resolved.country != null ||
        (resolved.countryName != null && resolved.countryName!.isNotEmpty);
  }

  Future<bool> _resolveLocationBindingFrom(LatLng position) async {
    final resolved =
        await TouryLocationService.resolveFromCoordinates(position);
    if (resolved.isOutsideCoverage) {
      _applyOutsideCoverageState();
      if (mounted && !_outsideCoverageMessageShown) {
        _outsideCoverageMessageShown = true;
        await TouryDialogs.showOutsideCoverage(context);
      }
      return false;
    }
    return _bindResolvedLocation(resolved);
  }

  /// ربط الدولة والمدينة قبل الانتقال لقائمة الوجهات أو الدفع.
  Future<bool> _bindVillageCountryForNext() async {
    if (!widget.isSpeed) {
      return touryHasPersistedLocation();
    }

    _model.mdenhVill ??= _model.resolvedVillage;
    _model.dol ??= _model.resolvedCountry;

    if (_model.mdenhVill == null) {
      final coords = _model.loceshn ?? _model.googleMapsCenter;
      if (coords != null) {
        final resolved =
            await TouryLocationService.resolveFromCoordinates(coords);
        _model.mdenhVill ??= resolved.village;
        _model.dol ??= resolved.country;
        _model.dolh ??= resolved.countryName;
        _model.mdenh ??= resolved.villageName;
        _model.adress ??= resolved.fullAddress;
      }
    }

    final lookups = <Future<void>>[];
    if (_model.mdenhVill == null &&
        _model.mdenh != null &&
        _model.mdenh!.isNotEmpty) {
      lookups.add(
        TouryFirestoreCache.villageByNameOnce(_model.mdenh!).then((v) {
          _model.mdenhVill ??= v;
        }),
      );
    }
    if (_model.dol == null &&
        _model.dolh != null &&
        _model.dolh!.isNotEmpty) {
      lookups.add(
        TouryFirestoreCache.countryByNameOnce(_model.dolh!).then((c) {
          _model.dol ??= c;
        }),
      );
    }
    if (lookups.isNotEmpty) {
      await Future.wait(lookups);
    }

    if (_model.mdenhVill == null || _model.dol == null) {
      return touryHasPersistedLocation();
    }

    return _commitLocationToAppState();
  }

  bool _canSkipLocationFetch() {
    if (!widget.isSpeed) return touryHasPersistedLocation();
    if (_model.resolvedVillage != null && _model.resolvedCountry != null) {
      return true;
    }
    if (_model.mdenhVill != null && _model.dol != null) return true;
    if (FFAppState().villa != null && FFAppState().dolh != null) return true;
    return false;
  }

  bool _commitLocationToAppState() {
    if (_model.mdenhVill == null || _model.dol == null) {
      return touryHasPersistedLocation();
    }

    final villageRef = _model.mdenhVill!.reference;

    FFAppState().dolh = _model.dol?.reference;
    FFAppState().naimdolh = _model.dol!.naim;
    FFAppState().villnow = villageRef;
    FFAppState().villtextnow = _model.mdenhVill!.naim;
    FFAppState().addcart = 0;
    FFAppState().cartmkss = [];
    FFAppState().cartPriceSummary = [];
    FFAppState().saatcar = 0;
    FFAppState().totalsaatandcar = 0;
    FFAppState().srtypecar = 0;
    FFAppState().typecarRev = null;
    FFAppState().tebycar = '';
    FFAppState().notcar = '';
    FFAppState().imgDolh = _model.dol!.img;
    FFAppState().msegAi = '';
    FFAppState().textallAlmdn = '';
    FFAppState().totalApp = 0.0;
    FFAppState().TOTALmndob = 0.0;
    FFAppState().vat = _model.dol!.vat.toDouble();
    FFAppState().totalAllNew = 0.0;
    FFAppState().VatDolh = _model.dol!.vat;
    FFAppState().isVat = _model.dol!.isvat;
    FFAppState().RMZCurrency = _model.dol!.currencySymbol;
    FFAppState().totalapp2 = 0;
    FFAppState().totalAllNow2 = 0;
    FFAppState().vat2 = 0;
    FFAppState().TOTALmndob2 = 0;
    FFAppState().fulltextSchedule = '';
    FFAppState().Minimumhours = 0;
    FFAppState().mkan = [];
    FFAppState().villa = villageRef;
    FFAppState().latlngvill = _model.mdenhVill?.latLing;
    FFAppState().mdenh = _model.mdenhVill?.cities;
    FFAppState().vil = villageRef;
    FFAppState().naimmdenh = _model.mdenhVill!.naimciteText;
    FFAppState().naimvillatext = _model.mdenhVill!.naim;
    FFAppState().AdressTelet = _model.mdenh ?? '';
    FFAppState().fullAdress = _model.adress ?? '';
    FFAppState().payth = '';
    FFAppState().mkanuserorder = _model.googleMapsCenter;
    FFAppState().akrLoceshn = FFAppState().mkanuserorder;
    FFAppState().AllowBooking = true;

    FFAppState().update(() {});
    TouryFirestoreCache.prefetchMkanFirstPage(villageRef);
    return true;
  }

  Future<void> _handleNextTap() async {
    if (_model.idd == null) {
      await TouryDialogs.showAlert(
        context,
        title: 'dialog_error_title'.tr(),
        message: 'dialog_select_trip_or_location'.tr(),
        type: TouryMessageType.error,
      );
      return;
    }

    if (_model.idd == 1) {
      await _openLandmarksInstantly();
      return;
    }

    _model.mdenhVill ??= _model.resolvedVillage;
    _model.dol ??= _model.resolvedCountry;

    var locationReady = false;
    if (_canSkipLocationFetch()) {
      locationReady = _commitLocationToAppState();
    }
    if (!locationReady) {
      locationReady = await _bindVillageCountryForNext();
    }
    if (!locationReady) {
      await TouryDialogs.showLocationError(context);
      return;
    }

    FFAppState().IsLnstantAddress = widget.isSpeed;
    FFAppState().payth = '';
    FFAppState().fulltextSchedule = '';
    FFAppState().totalKM = 0.0;
    tourySyncBookingFlags();

    FFAppState().cartmkss = [];
    FFAppState().addcart = 0;
    FFAppState().mkan = [];
    FFAppState().update(() {});
    touryPrepareCheckoutState();

    if (!mounted) return;
    context.pushNamed(Checkout66Widget.routeName);
  }

  DocumentReference? _resolveVillageRefForNavigation() {
    _model.mdenhVill ??= _model.resolvedVillage;
    return _model.mdenhVill?.reference ?? FFAppState().villa ?? FFAppState().villnow;
  }

  void _pushLandmarksList(DocumentReference villageRef) {
    TouryFirestoreCache.prefetchMkanFirstPage(villageRef);
    FFAppState().villa = villageRef;
    FFAppState().vil ??= villageRef;
    FFAppState().cartmkss = [];
    FFAppState().addcart = 0;
    FFAppState().mkan = [];
    FFAppState().IsLnstantAddress = widget.isSpeed;
    FFAppState().payth = '';
    FFAppState().fulltextSchedule = '';
    FFAppState().totalKM = 0.0;

    if (!mounted) return;
    context.pushNamed(
      ListViWidget.routeName,
      queryParameters: {
        'cite': serializeParam(
          villageRef,
          ParamType.DocumentReference,
        ),
      }.withoutNulls,
    );
  }

  Future<void> _completeLocationAfterLandmarksNav() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    _model.mdenhVill ??= _model.resolvedVillage;
    _model.dol ??= _model.resolvedCountry;

    if (_canSkipLocationFetch()) {
      _commitLocationToAppState();
    } else {
      await _bindVillageCountryForNext();
    }
    tourySyncBookingFlags();
  }

  Future<void> _openLandmarksInstantly() async {
    var villageRef = _resolveVillageRefForNavigation();

    if (villageRef != null) {
      _pushLandmarksList(villageRef);
      unawaited(_completeLocationAfterLandmarksNav());
      return;
    }

    final locationReady = await _bindVillageCountryForNext();
    if (!locationReady) {
      if (!mounted) return;
      await TouryDialogs.showLocationError(context);
      return;
    }

    villageRef = _resolveVillageRefForNavigation();
    if (villageRef == null) {
      if (!mounted) return;
      await TouryDialogs.showLocationError(context);
      return;
    }

    _pushLandmarksList(villageRef);
    unawaited(_completeLocationAfterLandmarksNav());
  }

  Future<bool> _resolveCurrentLocationBinding() async {
    final resolved = await TouryLocationService.resolveCurrentLocation();
    if (resolved.success && resolved.position != null) {
      currentUserLocationValue = resolved.position;
    }
    return _bindResolvedLocation(resolved);
  }

  @override
  Widget build(BuildContext context) {
    context.select<FFAppState, int>(
      (s) => Object.hash(
        s.naimdolh,
        s.naimvillatext,
        s.naimmdenh,
        s.AllowBooking,
        s.addcart,
        s.typeHgz,
        s.mkan.length,
      ),
    );

    return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Scaffold(
            key: scaffoldKey,
            resizeToAvoidBottomInset: false,
            backgroundColor: FlutterFlowTheme.of(context).secondaryBackground,
            appBar: TouryMainAppBar(
              title: '',
              subtitle: _model.idd == null
                  ? null
                  : 'ux_step_location'.tr(),
            ),

            body: SafeArea(
              top: true,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                        padding: EdgeInsets.only(
                          bottom: TouryLayout.scrollPaddingAboveBottomButton(
                              context),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                      16.0, 0.0, 16.0, 0.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      TouryBookingStepBar(
                                        currentStep:
                                            _model.idd == null ? 1 : 2,
                                        compact: true,
                                      ),
                                      TouryHelpBanner(
                                        message:
                                            'ux_choose_trip_hint'.tr(),
                                        compact: true,
                                      ),
                                      const SizedBox(height: 4),
                                      Divider(
                                              thickness: 2.0,
                                              color:
                                                  FlutterFlowTheme.of(context)
                                                      .alternate,
                                            ),
                                            if (_model.idd != 1)
                                              Padding(
                                                padding:
                                                    const EdgeInsetsDirectional
                                                        .fromSTEB(
                                                        0.0, 7.0, 0.0, 0.0),
                                                child: InkWell(
                                                  splashColor:
                                                      Colors.transparent,
                                                  focusColor:
                                                      Colors.transparent,
                                                  hoverColor:
                                                      Colors.transparent,
                                                  highlightColor:
                                                      Colors.transparent,
                                                  onTap: () async {
                                                    LatLng? loc;
                                                    try {
                                                      loc = await TouryLocationService
                                                          .getHighAccuracyPosition();
                                                    } catch (_) {
                                                      loc = null;
                                                    }
                                                    _model.idd = 1;
                                                    _model.viewINFO = true;
                                                    safeSetState(() {});
                                                    _model.textTypePrent =
                                                        'ux_pick_location_next_hint'.tr();
                                                    safeSetState(() {});
                                                    FFAppState().typeHgz = 1;
                                                    FFAppState()
                                                            .DriverGuideState =
                                                        false;
                                                    safeSetState(() {});
                                                    if (loc == null ||
                                                        !await _resolveLocationBindingFrom(
                                                            loc)) {
                                                      FFAppState().AllowBooking =
                                                          false;
                                                      await TouryDialogs
                                                          .showLocationError(
                                                              context);
                                                    } else {
                                                      currentUserLocationValue =
                                                          loc;
                                                      await _syncCountryFromGps();
                                                    }

                                                    safeSetState(() {});
                                                  },
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    elevation: 2.0,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16.0),
                                                    ),
                                                    child: Container(
                                                      width: double.infinity,
                                                      constraints:
                                                          const BoxConstraints(
                                                        minHeight: 82.7,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(16.0),
                                                        border: Border.all(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .alternate,
                                                          width: 2.0,
                                                        ),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                          vertical: 10,
                                                        ),
                                                        child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Container(
                                                            width: 44,
                                                            height: 44,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .primary
                                                                  .withValues(
                                                                      alpha:
                                                                          0.12),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                            ),
                                                            child: Icon(
                                                              Icons.map_rounded,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .primary,
                                                              size: 22,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 12),
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                              Text(
                                                                'Select My Own Tour Route'
                                                                    .tr(),
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .titleMedium
                                                                    .override(
                                                                      fontFamily:
                                                                          'cairo',
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .primaryText,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      letterSpacing:
                                                                          0.0,
                                                                    ),
                                                              ),
                                                              Text(
                                                                'ux_custom_route_desc'
                                                                    .tr(),
                                                                style: FlutterFlowTheme.of(
                                                                        context)
                                                                    .bodySmall
                                                                    .override(
                                                                      fontFamily:
                                                                          'cairo',
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .secondaryText,
                                                                      fontSize:
                                                                          11,
                                                                    ),
                                                              ),
                                                            ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            if (_model.idd == 1)
                                              Material(
                                                color: Colors.transparent,
                                                elevation: 2.0,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          16.0),
                                                ),
                                                child: Container(
                                                  width: double.infinity,
                                                  constraints:
                                                      const BoxConstraints(
                                                    minHeight: 82.7,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .primary,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16.0),
                                                    border: Border.all(
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .alternate,
                                                      width: 2.0,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Row(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                    4.0,
                                                                    0.0,
                                                                    4.0,
                                                                    0.0),
                                                            child: Icon(
                                                              Icons.map_rounded,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              size: 18.0,
                                                            ),
                                                          ),
                                                          Text(
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                              '3um57vvt' /* Select My Own Tour Route */,
                                                            ),
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .titleMedium
                                                                .override(
                                                                  fontFamily: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleMediumFamily,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .secondaryBackground,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  useGoogleFonts:
                                                                      !FlutterFlowTheme.of(
                                                                              context)
                                                                          .titleMediumIsCustom,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            if (_model.idd != 2)
                                              InkWell(
                                                splashColor: Colors.transparent,
                                                focusColor: Colors.transparent,
                                                hoverColor: Colors.transparent,
                                                highlightColor:
                                                    Colors.transparent,
                                                onTap: () async {
                                                  LatLng? loc;
                                                  try {
                                                    loc = await TouryLocationService
                                                        .getHighAccuracyPosition();
                                                  } catch (_) {
                                                    loc = null;
                                                  }
                                                  _model.idd = 2;
                                                  _model.viewINFO = true;
                                                  safeSetState(() {});
                                                  _model.textTypePrent =
                                                      'ux_driver_guide_location_hint'.tr();
                                                  safeSetState(() {});
                                                  FFAppState().typeHgz = 2;
                                                  FFAppState()
                                                      .DriverGuideState = true;
                                                  safeSetState(() {});
                                                  if (loc == null ||
                                                      !await _resolveLocationBindingFrom(
                                                          loc)) {
                                                    FFAppState().AllowBooking =
                                                        false;
                                                    await TouryDialogs
                                                        .showLocationError(
                                                            context);
                                                  } else {
                                                    currentUserLocationValue =
                                                        loc;
                                                    await _syncCountryFromGps();
                                                  }

                                                  safeSetState(() {});
                                                },
                                                child: Material(
                                                  color: Colors.transparent,
                                                  elevation: 2.0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16.0),
                                                  ),
                                                  child: Container(
                                                    width: double.infinity,
                                                    constraints:
                                                      const BoxConstraints(
                                                    minHeight: 82.7,
                                                  ),
                                                    decoration: BoxDecoration(
                                                      color: FlutterFlowTheme
                                                              .of(context)
                                                          .secondaryBackground,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16.0),
                                                      border: Border.all(
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .alternate,
                                                        width: 2.0,
                                                      ),
                                                    ),
                                                    child: Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 12,
                                                        vertical: 10,
                                                      ),
                                                      child: Row(
                                                      children: [
                                                        Container(
                                                          width: 44,
                                                          height: 44,
                                                          decoration:
                                                              BoxDecoration(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .primary
                                                                .withValues(
                                                                    alpha: 0.12),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                          ),
                                                          child: Icon(
                                                            Icons
                                                                .drive_eta_rounded,
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .primary,
                                                            size: 22,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 12),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                            Text(
                                                              'Get Help from the Driver Guide'
                                                                  .tr(),
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .titleMedium
                                                                  .override(
                                                                    fontFamily:
                                                                        'cairo',
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .primaryText,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                  ),
                                                            ),
                                                            Text(
                                                              'ux_driver_guide_desc'
                                                                  .tr(),
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodySmall
                                                                  .override(
                                                                    fontFamily:
                                                                        'cairo',
                                                                    color: FlutterFlowTheme.of(
                                                                            context)
                                                                        .secondaryText,
                                                                    fontSize:
                                                                        11,
                                                                  ),
                                                            ),
                                                          ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            if (_model.idd == 2)
                                              Material(
                                                color: Colors.transparent,
                                                elevation: 2.0,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          16.0),
                                                ),
                                                child: Container(
                                                  width: double.infinity,
                                                  constraints:
                                                      const BoxConstraints(
                                                    minHeight: 82.7,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: FlutterFlowTheme.of(
                                                            context)
                                                        .secondary,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16.0),
                                                    border: Border.all(
                                                      color:
                                                          FlutterFlowTheme.of(
                                                                  context)
                                                              .alternate,
                                                      width: 2.0,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Row(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                    4.0,
                                                                    0.0,
                                                                    4.0,
                                                                    0.0),
                                                            child: Icon(
                                                              Icons
                                                                  .drive_eta_rounded,
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              size: 18.0,
                                                            ),
                                                          ),
                                                          Text(
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                              'vgvwdk6i' /* Get Help from the Driver Guide */,
                                                            ),
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .titleMedium
                                                                .override(
                                                                  fontFamily: FlutterFlowTheme.of(
                                                                          context)
                                                                      .titleMediumFamily,
                                                                  color: FlutterFlowTheme.of(
                                                                          context)
                                                                      .secondaryBackground,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  useGoogleFonts:
                                                                      !FlutterFlowTheme.of(
                                                                              context)
                                                                          .titleMediumIsCustom,
                                                                ),
                                                          ),
                                                          


                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            if (_model.idd != null &&
                                            (_model.textTypePrent?.isNotEmpty ??
                                                false))
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 12.0),
                                            child: TouryHelpBanner(
                                              message: _model.textTypePrent!,
                                              icon: Icons.touch_app_rounded,
                                              tone: TouryBannerTone.success,
                                            ),
                                          ),
                                          if (_model.idd != null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                top: 8.0),
                                            child: TouryText(
                                              "Outside your city prices are agreed upon with the captain"
                                                  .tr(),
                                              textAlign: TextAlign.center,
                                              maxLines: 3,
                                              fontSize: 12,
                                              lineHeight: 1.45,
                                              color: FlutterFlowTheme.of(
                                                      context)
                                                  .secondaryText,
                                            ),
                                          ),
                                        if (widget.isSpeed == true)
                                          Row(
                                            mainAxisSize: MainAxisSize.max,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              if (_model.idd != null)
                                                Expanded(
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      
                                                      Text(
                                                        valueOrDefault<String>(
                                                          _model.adress,
                                                          'dialog_location_required'.tr(),
                                                        ),
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: FlutterFlowTheme
                                                                .of(context)
                                                            .bodyLarge
                                                            .override(
                                                              fontFamily:
                                                                  'cairo',
                                                              color: const Color(
                                                                  0xFF677681),
                                                              fontSize: 11.0,
                                                              letterSpacing:
                                                                  0.0,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                      ),
                                                      Align(
                                                        alignment:
                                                            const AlignmentDirectional(
                                                                0.0, 0.0),
                                                        child: FFButtonWidget(
                                                          onPressed: () async {
                                                            LatLng? loc;
                                                            try {
                                                              loc = await TouryLocationService
                                                                  .getHighAccuracyPosition();
                                                            } catch (_) {
                                                              loc = null;
                                                            }
                                                            if (loc == null ||
                                                                !await _resolveLocationBindingFrom(
                                                                    loc)) {
                                                              await TouryDialogs
                                                                  .showLocationError(
                                                                      context);
                                                              safeSetState(() {});
                                                              return;
                                                            }
                                                            currentUserLocationValue =
                                                                loc;
                                                            await _model
                                                                .googleMapsController
                                                                .future
                                                                .then(
                                                              (c) => c
                                                                  .animateCamera(
                                                                CameraUpdate
                                                                    .newLatLng(_model
                                                                        .loceshn!
                                                                        .toGoogleMaps()),
                                                              ),
                                                            );
                                                            safeSetState(() {});
                                                          },
                                                          text: FFLocalizations
                                                                  .of(context)
                                                              .getText(
                                                            't5hg5lpf' /* My current location */,
                                                          ),
                                                          icon: const Icon(
                                                            Icons.location_on,
                                                            size: 11.0,
                                                          ),
                                                          options:
                                                              FFButtonOptions(
                                                            height: 35.8,
                                                            padding:
                                                                const EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                    16.0,
                                                                    0.0,
                                                                    16.0,
                                                                    0.0),
                                                            iconPadding:
                                                                const EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                    0.0,
                                                                    0.0,
                                                                    0.0,
                                                                    0.0),
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            textStyle:
                                                                FlutterFlowTheme.of(
                                                                        context)
                                                                    .labelMedium
                                                                    .override(
                                                                      fontFamily:
                                                                          'cairo',
                                                                      color: FlutterFlowTheme.of(
                                                                              context)
                                                                          .error,
                                                                      fontSize:
                                                                          13.0,
                                                                      letterSpacing:
                                                                          0.0,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                            elevation: 0.0,
                                                            borderSide:
                                                                BorderSide(
                                                              color: FlutterFlowTheme
                                                                      .of(context)
                                                                  .secondaryBackground,
                                                              width: 1.0,
                                                            ),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8.0),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
                                        if (_model.viewINFO == true)
                                          Column(
                                            mainAxisSize: MainAxisSize.max,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (_outsideCoverage)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          bottom: 12),
                                                  child: TouryHelpBanner(
                                                    message:
                                                        'dialog_outside_coverage_msg'
                                                            .tr(),
                                                    icon: Icons
                                                        .public_off_rounded,
                                                    tone: TouryBannerTone.warning,
                                                    compact: true,
                                                  ),
                                                ),
                                              if (widget.isSpeed == false)
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                              'xkn2qlna' /* Current Country */,
                                                            ),
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .labelMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'cairo',
                                                                  color: const Color(
                                                                      0xFF677681),
                                                                  fontSize:
                                                                      14.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                const EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                    0.0,
                                                                    4.0,
                                                                    0.0,
                                                                    0.0),
                                                            child: Text(
                                                              _currentCountryLabel,
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyLarge
                                                                  .override(
                                                                    fontFamily:
                                                                        'cairo',
                                                                    color: const Color(
                                                                        0xFF677681),
                                                                    fontSize:
                                                                        12.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    if (!_outsideCoverage &&
                                                        _currentCountryLabel
                                                            .isNotEmpty)
                                                      FFButtonWidget(
                                                      onPressed: () async {
                                                        final confirmDialogResponse =
                                                            await TouryDialogs.confirmChangeCountry(context);
                                                        if (confirmDialogResponse) {
                                                          FFAppState()
                                                                  .IsLnstantAddress =
                                                              false;
                                                          safeSetState(() {});

                                                         context.pushNamed(
                                                                LISTCountriesWidget
                                                                    .routeName);

                                                        }
                                                      },
                                                      text: FFLocalizations.of(
                                                              context)
                                                          .getText(
                                                        'ejl03dvi' /* Change */,
                                                      ),
                                                      icon: const Icon(
                                                        Icons.edit,
                                                        size: 15.0,
                                                      ),
                                                      options: FFButtonOptions(
                                                        height: 32.0,
                                                        padding:
                                                            const EdgeInsetsDirectional
                                                                .fromSTEB(16.0,
                                                                0.0, 16.0, 0.0),
                                                        iconPadding:
                                                            const EdgeInsetsDirectional
                                                                .fromSTEB(0.0,
                                                                0.0, 0.0, 0.0),
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        textStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelMedium
                                                                .override(
                                                                  font:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .normal,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .fontStyle,
                                                                  ),
                                                                  color: const Color(
                                                                      0xFFF83B46),
                                                                  fontSize:
                                                                      11.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .normal,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .labelMedium
                                                                      .fontStyle,
                                                                ),
                                                        elevation: 0.0,
                                                        borderSide: BorderSide(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          width: 1.0,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8.0),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              if (widget.isSpeed == true)
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                              'wego6yn4' /* Current Country */,
                                                            ),
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .labelMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'cairo',
                                                                  color: const Color(
                                                                      0xFF677681),
                                                                  fontSize:
                                                                      14.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                const EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                    0.0,
                                                                    4.0,
                                                                    0.0,
                                                                    0.0),
                                                            child: Text(
                                                              _currentCountryLabel,
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyLarge
                                                                  .override(
                                                                    fontFamily:
                                                                        'cairo',
                                                                    color: const Color(
                                                                        0xFF677681),
                                                                    fontSize:
                                                                        12.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    if (!_outsideCoverage &&
                                                        _currentCountryLabel !=
                                                            'dialog_location_required'.tr())
                                                      FFButtonWidget(
                                                        onPressed: () async {
                                                          final confirmDialogResponse =
                                                              await TouryDialogs.confirmChangeCountry(context);
                                                          if (confirmDialogResponse) {
                                                            FFAppState()
                                                                    .IsLnstantAddress =
                                                                false;
                                                            safeSetState(() {});

                                                           context.pushNamed(
                                                                AldolWidget
                                                                    .routeName);
                                                          }
                                                        },
                                                        text:
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                          '08rd054d' /* Change */,
                                                        ),
                                                        icon: const Icon(
                                                          Icons.edit,
                                                          size: 15.0,
                                                        ),
                                                        options:
                                                            FFButtonOptions(
                                                          height: 32.0,
                                                          padding:
                                                              const EdgeInsetsDirectional
                                                                  .fromSTEB(
                                                                  16.0,
                                                                  0.0,
                                                                  16.0,
                                                                  0.0),
                                                          iconPadding:
                                                              const EdgeInsetsDirectional
                                                                  .fromSTEB(
                                                                  0.0,
                                                                  0.0,
                                                                  0.0,
                                                                  0.0),
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          textStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelMedium
                                                                  .override(
                                                                    font: GoogleFonts
                                                                        .inter(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .normal,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .fontStyle,
                                                                    ),
                                                                    color: const Color(
                                                                        0xFFF83B46),
                                                                    fontSize:
                                                                        11.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .normal,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .fontStyle,
                                                                  ),
                                                          elevation: 0.0,
                                                          borderSide:
                                                              BorderSide(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              if (widget.isSpeed == false)
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                              'nangaxpk' /* Current City */,
                                                            ),
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .labelMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'cairo',
                                                                  color: const Color(
                                                                      0xFF677681),
                                                                  fontSize:
                                                                      14.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                const EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                    0.0,
                                                                    4.0,
                                                                    0.0,
                                                                    0.0),
                                                            child: Text(
                                                              _currentCityLabel,
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyLarge
                                                                  .override(
                                                                    fontFamily:
                                                                        'cairo',
                                                                    color: const Color(
                                                                        0xFF677681),
                                                                    fontSize:
                                                                        12.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    FFButtonWidget(
                                                      onPressed: () async {
                                                        final confirmDialogResponse =
                                                            await TouryDialogs.confirmChangeCity(context);
                                                        if (confirmDialogResponse) {
                                                          FFAppState()
                                                                  .IsLnstantAddress =
                                                              false;
                                                          safeSetState(() {});

                                                          context.pushNamed(
                                                              ListWidget
                                                                  .routeName);
                                                        }
                                                      },
                                                      text: FFLocalizations.of(
                                                              context)
                                                          .getText(
                                                        'j5yty9t7' /* Change */,
                                                      ),
                                                      icon: const Icon(
                                                        Icons.edit,
                                                        size: 15.0,
                                                      ),
                                                      options: FFButtonOptions(
                                                        height: 32.0,
                                                        padding:
                                                            const EdgeInsetsDirectional
                                                                .fromSTEB(16.0,
                                                                0.0, 16.0, 0.0),
                                                        iconPadding:
                                                            const EdgeInsetsDirectional
                                                                .fromSTEB(0.0,
                                                                0.0, 0.0, 0.0),
                                                        color: FlutterFlowTheme
                                                                .of(context)
                                                            .secondaryBackground,
                                                        textStyle:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .labelMedium
                                                                .override(
                                                                  font:
                                                                      GoogleFonts
                                                                          .inter(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .normal,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .fontStyle,
                                                                  ),
                                                                  color: const Color(
                                                                      0xFFF83B46),
                                                                  fontSize:
                                                                      11.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .normal,
                                                                  fontStyle: FlutterFlowTheme.of(
                                                                          context)
                                                                      .labelMedium
                                                                      .fontStyle,
                                                                ),
                                                        elevation: 0.0,
                                                        borderSide: BorderSide(
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          width: 1.0,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8.0),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              if (widget.isSpeed == true)
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                              '6vbaornd' /* Current City */,
                                                            ),
                                                            style: FlutterFlowTheme
                                                                    .of(context)
                                                                .labelMedium
                                                                .override(
                                                                  fontFamily:
                                                                      'cairo',
                                                                  color: const Color(
                                                                      0xFF677681),
                                                                  fontSize:
                                                                      14.0,
                                                                  letterSpacing:
                                                                      0.0,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                const EdgeInsetsDirectional
                                                                    .fromSTEB(
                                                                    0.0,
                                                                    4.0,
                                                                    0.0,
                                                                    0.0),
                                                            child: Text(
                                                              _currentCityLabel,
                                                              style: FlutterFlowTheme
                                                                      .of(context)
                                                                  .bodyLarge
                                                                  .override(
                                                                    fontFamily:
                                                                        'cairo',
                                                                    color: const Color(
                                                                        0xFF677681),
                                                                    fontSize:
                                                                        12.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    if (!_outsideCoverage &&
                                                        _currentCityLabel
                                                            .isNotEmpty &&
                                                        _currentCityLabel !=
                                                            'dialog_location_required'.tr())
                                                      FFButtonWidget(
                                                        onPressed: () async {
                                                          final confirmDialogResponse =
                                                              await TouryDialogs.confirmChangeCity(context);
                                                          if (confirmDialogResponse) {
                                                            FFAppState()
                                                                    .IsLnstantAddress =
                                                                false;
                                                            safeSetState(() {});
                                                            _model.villCITE =
                                                                await queryVillagesRecordOnce(
                                                              queryBuilder:
                                                                  (villagesRecord) =>
                                                                      villagesRecord
                                                                          .where(
                                                                'naim',
                                                                isEqualTo:
                                                                    _model
                                                                        .mdenh,
                                                              ),
                                                              singleRecord:
                                                                  true,
                                                            ).then((s) => s
                                                                    .firstOrNull);
                                                            FFAppState().mdenh =
                                                                _model.villCITE
                                                                    ?.cities;
                                                            FFAppState()
                                                                    .naimdolh =
                                                                'country_saudi'.tr();
                                                            FFAppState()
                                                                    .naimmdenh =
                                                                _model.villCITE!
                                                                    .naimciteText;
                                                            safeSetState(() {});

                                                            context.pushNamed(
                                                                ListWidget
                                                                    .routeName);
                                                          }

                                                          safeSetState(() {});
                                                        },
                                                        text:
                                                            FFLocalizations.of(
                                                                    context)
                                                                .getText(
                                                          'g0is91ak' /* Change */,
                                                        ),
                                                        icon: const Icon(
                                                          Icons.edit,
                                                          size: 15.0,
                                                        ),
                                                        options:
                                                            FFButtonOptions(
                                                          height: 32.0,
                                                          padding:
                                                              const EdgeInsetsDirectional
                                                                  .fromSTEB(
                                                                  16.0,
                                                                  0.0,
                                                                  16.0,
                                                                  0.0),
                                                          iconPadding:
                                                              const EdgeInsetsDirectional
                                                                  .fromSTEB(
                                                                  0.0,
                                                                  0.0,
                                                                  0.0,
                                                                  0.0),
                                                          color: FlutterFlowTheme
                                                                  .of(context)
                                                              .secondaryBackground,
                                                          textStyle:
                                                              FlutterFlowTheme.of(
                                                                      context)
                                                                  .labelMedium
                                                                  .override(
                                                                    font: GoogleFonts
                                                                        .inter(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .normal,
                                                                      fontStyle: FlutterFlowTheme.of(
                                                                              context)
                                                                          .labelMedium
                                                                          .fontStyle,
                                                                    ),
                                                                    color: const Color(
                                                                        0xFFF83B46),
                                                                    fontSize:
                                                                        11.0,
                                                                    letterSpacing:
                                                                        0.0,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .normal,
                                                                    fontStyle: FlutterFlowTheme.of(
                                                                            context)
                                                                        .labelMedium
                                                                        .fontStyle,
                                                                  ),
                                                          elevation: 0.0,
                                                          borderSide:
                                                              BorderSide(
                                                            color: FlutterFlowTheme
                                                                    .of(context)
                                                                .secondaryBackground,
                                                            width: 1.0,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      8.0),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                            ].divide(
                                                const SizedBox(height: 32.0)),
                                          ),
                                        if ((widget.isSpeed != false) &&
                                            (_model.viewINFO == true))
                                          Container(
                                            width: double.infinity,
                                            height: TouryLayout.mapPanelHeight(context),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  const BorderRadius.only(
                                                bottomLeft:
                                                    Radius.circular(7.0),
                                                bottomRight:
                                                    Radius.circular(7.0),
                                                topLeft: Radius.circular(7.0),
                                                topRight: Radius.circular(7.0),
                                              ),
                                            ),
                                            child: Container(
                                              width: double.infinity,
                                              height: double.infinity,
                                              decoration: BoxDecoration(
                                                color: const Color(0x40000000),
                                                borderRadius:
                                                    BorderRadius.circular(16.0),
                                              ),
                                              child: Stack(
                                                children: [
                                                  const Stack(
                                                    children: [],
                                                  ),
                                                  FlutterFlowGoogleMap(
                                                    controller: _model
                                                        .googleMapsController,
                                                    onCameraIdle: _onMapCameraIdle,

                                                   initialLocation: _model.googleMapsCenter ??
    _model.loceshn ??
    _defaultSaudiLocation,

                                                    markerColor:
                                                        GoogleMarkerColor
                                                            .violet,
                                                    mapType: MapType.normal,
                                                    style:
                                                        GoogleMapStyle.standard,
                                                    initialZoom: 16.0,
                                                    allowInteraction: true,
                                                    allowZoom: true,
                                                    showZoomControls: false,
                                                    showLocation: false,
                                                    showCompass: false,
                                                    showMapToolbar: false,
                                                    showTraffic: false,
                                                    centerMapOnMarkerTap: false,
                                                    mapTakesGesturePreference:
                                                        false,
                                                  ),
                                                  Align(
                                                    alignment:
                                                        const AlignmentDirectional(
                                                            0.0, 0.0),
                                                    child: PointerInterceptor(
                                                      intercepting: isWeb,
                                                      child: Icon(
                                                        Icons.location_on,
                                                        color:
                                                            FlutterFlowTheme.of(
                                                                    context)
                                                                .error,
                                                        size: 38.0,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                      ]
                                          .divide(const SizedBox(height: 24.0))
                                          .addToStart(
                                              const SizedBox(height: 16.0))
                                          .addToEnd(SizedBox(
                                            height: _model.idd != null
                                                ? 100.0
                                                : 24.0,
                                          )),
                                    ),
                                  ),
                              ],
                            ),
                            Divider(
                              thickness: 2.0,
                              color: FlutterFlowTheme.of(context).alternate,
                            ),
                            if ((_model.idd != null) &&
                                (currentUserEmail == 'xs'))
                              const Padding(
                                padding: EdgeInsetsDirectional.fromSTEB(
                                    0.0, 11.0, 0.0, 11.0),
                                child: Row(
                                  mainAxisSize: MainAxisSize.max,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                             
                                                          
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    left: 12.0,
                    right: 12.0,
                    bottom: TouryLayout.bottomActionGap(context),
                    child: Container(
                        width: double.infinity,
                        height: TouryLayout.primaryActionBarHeight(context),
                        decoration: BoxDecoration(
                          color: FlutterFlowTheme.of(context).secondary,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(22.0),
                            bottomRight: Radius.circular(22.0),
                            topLeft: Radius.circular(22.0),
                            topRight: Radius.circular(22.0),
                          ),
                          shape: BoxShape.rectangle,
                          border: Border.all(
                            color: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                          ),
                        ),
                        child: InkWell(
                          splashColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () async {
                            await _handleNextTap();
                          },
                          child: Stack(
                            children: [
                              Align(
                                alignment: const AlignmentDirectional(0.0, 0.0),
                                child: Text(
                                  FFLocalizations.of(context).getText(
                                    'eokg9a9c' /* Next */,
                                  ),
                                  style: FlutterFlowTheme.of(context)
                                      .bodyMedium
                                      .override(
                                        fontFamily: FlutterFlowTheme.of(context)
                                            .bodyMediumFamily,
                                        color: FlutterFlowTheme.of(context)
                                            .secondaryBackground,
                                        fontSize: 22.0,
                                        letterSpacing: 0.0,
                                        useGoogleFonts:
                                            !FlutterFlowTheme.of(context)
                                                .bodyMediumIsCustom,
                                      ),
                                ),
                              ),
                              Align(
                                alignment:
                                    const AlignmentDirectional(-1.0, 0.0),
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                      9.0, 0.0, 9.0, 0.0),
                                  child: Icon(
                                    Icons.arrow_back_ios,
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryBackground,
                                    size: 24.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ),
                ],
              ),
            ),
          ),
        );
  }
}
