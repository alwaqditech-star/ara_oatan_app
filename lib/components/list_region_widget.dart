import '/backend/backend.dart';
import '/core/toury_geo_content_i18n.dart';
import '/core/toury_firestore_cache.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import 'list_region_model.dart';
export 'list_region_model.dart';

class ListRegionWidget extends StatefulWidget {
  const ListRegionWidget({super.key});

  @override
  State<ListRegionWidget> createState() => _ListRegionWidgetState();
}

class _ListRegionWidgetState extends State<ListRegionWidget> {
  late ListRegionModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ListRegionModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final countryRef = context.select<FFAppState, DocumentReference?>(
      (s) => s.ShrekNCountry,
    );
    if (countryRef == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<List<CitiesRecord>>(
      stream: TouryFirestoreCache.citiesStream(
        cacheKey: 'country:${countryRef.path}',
        queryBuilder: (citiesRecord) => citiesRecord
            .where(
              'dolh',
              isEqualTo: countryRef,
            )
            .orderBy('naim'),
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
        List<CitiesRecord> columnCitiesRecordList = snapshot.data!;

        return Column(
          mainAxisSize: MainAxisSize.max,
          children: List.generate(columnCitiesRecordList.length, (columnIndex) {
            final columnCitiesRecord = columnCitiesRecordList[columnIndex];
            return InkWell(
              splashColor: Colors.transparent,
              focusColor: Colors.transparent,
              hoverColor: Colors.transparent,
              highlightColor: Colors.transparent,
              onTap: () async {
                FFAppState().ShrekNRegionText =
                    touryCityName(context, columnCitiesRecord);
                FFAppState().ShrekNRegionRev = columnCitiesRecord.reference;
                safeSetState(() {});
                Navigator.pop(context);
              },
              child: Material(
                color: Colors.transparent,
                child: ListTile(
                  title: Text(
                    touryCityName(context, columnCitiesRecord),
                    style: FlutterFlowTheme.of(context).titleLarge.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).titleLargeFamily,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).titleLargeIsCustom,
                        ),
                  ),
                  subtitle: Text(
                    FFLocalizations.of(context).getText(
                      'wdg29lkf' /* Select  */,
                    ),
                    style: FlutterFlowTheme.of(context).labelMedium.override(
                          fontFamily:
                              FlutterFlowTheme.of(context).labelMediumFamily,
                          letterSpacing: 0.0,
                          useGoogleFonts:
                              !FlutterFlowTheme.of(context).labelMediumIsCustom,
                        ),
                  ),
                  trailing: Icon(
                    Icons.select_all,
                    color: FlutterFlowTheme.of(context).secondaryText,
                    size: 24.0,
                  ),
                  tileColor: FlutterFlowTheme.of(context).secondaryBackground,
                  dense: false,
                  contentPadding: const EdgeInsetsDirectional.fromSTEB(
                      12.0, 0.0, 12.0, 0.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
