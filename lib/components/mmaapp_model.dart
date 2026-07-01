import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;

import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'mmaapp_widget.dart' show MmaappWidget;
import 'package:flutter/material.dart';
import 'dart:async';
import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_model.dart';
import 'mmaapp_widget.dart';

class MmaappModel extends FlutterFlowModel<MmaappWidget> {
  
  
  
   List<LatLng> routePoints = [];
  List<LatLng> polylinePoints = [];
  
  void updatePolyline(String encodedPolyline) {
    polylinePoints = _decodePolyline(encodedPolyline);
  }
  
  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;
    
    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;
      
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;
      
      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }
  /// State fields for Google Map
  LatLng? googleMapsCenter;
  final googleMapsController = Completer<GoogleMapController>();

  /// 🗺️ نقاط المسار (Polyline)

  @override
  void initState(BuildContext context) {
    routePoints = [];
  }

 maps.GoogleMapController? mapController;
  
  @override
  void dispose() {
    mapController?.dispose();
  }
}