import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:provider/provider.dart';

import '/core/app_design_system.dart';
import '/core/app_ux_widgets.dart';
import '/core/toury_custom_place_cart.dart';
import '/core/toury_dialogs.dart';
import '/core/toury_location_service.dart';
import '/core/toury_maps_config.dart';
import '/core/toury_navigation.dart';
import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_place_picker.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'toury_custom_place_model.dart';

export 'toury_custom_place_model.dart';

/// اختيار موقع مخصص غير موجود في قائمة المعالم — يُحسب ضمن السلة بنفس آلية المعالم.
class TouryCustomPlaceWidget extends StatefulWidget {
  const TouryCustomPlaceWidget({super.key});

  static String routeName = 'TouryCustomPlace';
  static String routePath = '/touryCustomPlace';

  @override
  State<TouryCustomPlaceWidget> createState() => _TouryCustomPlaceWidgetState();
}

class _TouryCustomPlaceWidgetState extends State<TouryCustomPlaceWidget> {
  late TouryCustomPlaceModel _model;
  bool _locating = false;

  static const _defaultCenter = TouryMapsConfig.mapShellCenter;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => TouryCustomPlaceModel());
    _model.googleMapsCenter = _initialMapCenter();
  }

  LatLng _initialMapCenter() {
    final app = FFAppState();
    return app.latlngvill ??
        app.mkanuserorder ??
        app.akrLoceshn ??
        _defaultCenter;
  }

  String get _resolvedAddress {
    final place = _model.placePickerValue;
    if (place.address.isNotEmpty) return place.address;
    if (place.name.isNotEmpty) return place.name;
    final center = _model.googleMapsCenter;
    if (center == null) return '';
    return '${center.latitude.toStringAsFixed(5)}, ${center.longitude.toStringAsFixed(5)}';
  }

  Future<void> _moveMapTo(LatLng target, {double zoom = 14}) async {
    _model.googleMapsCenter = target;
    safeSetState(() {});
    try {
      final controller = await _model.googleMapsController.future;
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(target.toGoogleMaps(), zoom),
      );
    } catch (_) {}
  }

  Future<void> _onPlaceSelected(FFPlace place) async {
    _model.placePickerValue = place;
    if (place.name.isNotEmpty) {
      _model.nameController.text = place.name;
    }
    if (place.latLng.latitude != 0 || place.latLng.longitude != 0) {
      await _moveMapTo(place.latLng);
    }
    safeSetState(() {});
  }

  Future<void> _goToMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final position = await TouryLocationService.getHighAccuracyPosition();
      if (position == null || !mounted) return;
      await _moveMapTo(position, zoom: 15);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _confirmAdd() {
    final center = _model.googleMapsCenter;
    if (center == null) {
      TouryDialogs.showSnackBar(
        context,
        'custom_place_move_map_hint'.tr(),
        type: TouryMessageType.warning,
      );
      return;
    }

    final name = _model.nameController.text.trim().isNotEmpty
        ? _model.nameController.text.trim()
        : (_model.placePickerValue.name.isNotEmpty
            ? _model.placePickerValue.name
            : 'custom_place_title'.tr());

    final added = touryAddCustomPlaceToCart(
      context: context,
      name: name,
      location: center,
      address: _resolvedAddress,
    );
    if (added && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();
    final theme = FlutterFlowTheme.of(context);
    final cartCount = FFAppState().addcart;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: theme.primaryBackground,
        appBar: AppBar(
          backgroundColor: TouryBrand.tealDark,
          elevation: 0,
          leading: FlutterFlowIconButton(
            borderRadius: 30,
            buttonSize: 48,
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 22),
            onPressed: () => context.pop(),
          ),
          title: Text(
            'custom_place_title'.tr(),
            style: theme.titleMedium.override(
              fontFamily: 'cairo',
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            if (cartCount > 0)
              TextButton(
                onPressed: () => touryOpenCheckout(context),
                child: Text(
                  'my_trip_count'.tr(namedArgs: {'count': '$cartCount'}),
                  style: const TextStyle(color: Colors.white, fontFamily: 'cairo'),
                ),
              ),
          ],
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: FlutterFlowGoogleMap(
                controller: _model.googleMapsController,
                onCameraIdle: (latLng) =>
                    safeSetState(() => _model.googleMapsCenter = latLng),
                initialLocation: _model.googleMapsCenter ??= _initialMapCenter(),
                markerColor: GoogleMarkerColor.red,
                mapType: MapType.normal,
                style: GoogleMapStyle.standard,
                initialZoom: 12,
                allowInteraction: true,
                allowZoom: true,
                showZoomControls: false,
                showLocation: true,
                showCompass: false,
                showMapToolbar: false,
                showTraffic: false,
                centerMapOnMarkerTap: false,
              ),
            ),
            const Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 36),
                child: Icon(Icons.location_on, color: TouryBrand.partnerRed, size: 42),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: PointerInterceptor(
                intercepting: isWeb,
                child: Material(
                  elevation: 4,
                  borderRadius: TouryBrand.borderRadiusMd,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: FlutterFlowPlacePicker(
                      iOSGoogleMapsApiKey: TouryMapsConfig.googleMapsApiKey,
                      androidGoogleMapsApiKey: TouryMapsConfig.googleMapsApiKey,
                      webGoogleMapsApiKey: TouryMapsConfig.googleMapsApiKey,
                      onSelect: _onPlaceSelected,
                      defaultText: 'custom_place_search_hint'.tr(),
                      icon: Icon(Icons.search, color: theme.primary, size: 20),
                      buttonOptions: FFButtonOptions(
                        width: double.infinity,
                        height: 44,
                        color: theme.secondaryBackground,
                        textStyle: theme.bodyMedium.override(
                          fontFamily: 'cairo',
                          color: theme.primaryText,
                        ),
                        elevation: 0,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 220,
              child: FloatingActionButton.small(
                heroTag: 'custom_place_gps',
                backgroundColor: theme.secondaryBackground,
                onPressed: _locating ? null : _goToMyLocation,
                child: _locating
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.primary,
                        ),
                      )
                    : Icon(Icons.my_location, color: theme.primary),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: PointerInterceptor(
                intercepting: isWeb,
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.secondaryBackground,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    boxShadow: TouryBrand.cardShadow(elevated: true),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TouryHelpBanner(
                        message: 'custom_place_map_hint'.tr(),
                        icon: Icons.info_outline_rounded,
                        compact: true,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _model.nameController,
                        focusNode: _model.nameFocusNode,
                        decoration: InputDecoration(
                          labelText: 'custom_place_name_label'.tr(),
                          hintText: 'custom_place_name_hint'.tr(),
                          filled: true,
                          fillColor: theme.primaryBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        style: theme.bodyMedium.override(fontFamily: 'cairo'),
                      ),
                      if (_resolvedAddress.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          _resolvedAddress,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.bodySmall.override(
                            fontFamily: 'cairo',
                            color: theme.secondaryText,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      FFButtonWidget(
                        onPressed: _confirmAdd,
                        text: 'custom_place_add_to_trip'.tr(),
                        icon: const Icon(Icons.add_location_alt_rounded, size: 20),
                        options: FFButtonOptions(
                          width: double.infinity,
                          height: 48,
                          color: TouryBrand.tealDark,
                          textStyle: theme.titleSmall.override(
                            fontFamily: 'cairo',
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          borderRadius: BorderRadius.circular(14),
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
    );
  }
}
