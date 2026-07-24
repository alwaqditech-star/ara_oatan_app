import '/backend/backend.dart';
import '/core/toury_geo_content_i18n.dart';
import '/core/toury_firestore_cache.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import 'list_vill_model.dart';
export 'list_vill_model.dart';

class ListVillWidget extends StatefulWidget {
  const ListVillWidget({super.key});

  @override
  State<ListVillWidget> createState() => _ListVillWidgetState();
}

class _ListVillWidgetState extends State<ListVillWidget> {
  late ListVillModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ListVillModel());
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final regionRef = context.select<FFAppState, DocumentReference?>(
      (s) => s.ShrekNRegionRev,
    );
    if (regionRef == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<List<VillagesRecord>>(
            stream: TouryFirestoreCache.villagesStream(
              cacheKey: 'city:${regionRef.path}',
              queryBuilder: (villagesRecord) => villagesRecord
                  .where(
                    'acctev',
                    isEqualTo: true,
                  )
                  .where(
                    'cities',
                    isEqualTo: regionRef,
                  )
                  .orderBy('naim'),
            ),
            builder: (context, snapshot) {
              // Customize what your widget looks like when it's loading.
              if (!snapshot.hasData) {
                return const Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              List<VillagesRecord> listViewVillagesRecordList = snapshot.data!;

              return ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                scrollDirection: Axis.vertical,
                itemCount: listViewVillagesRecordList.length,
                itemBuilder: (context, listViewIndex) {
                  final listViewVillagesRecord =
                      listViewVillagesRecordList[listViewIndex];
                  return InkWell(
                    splashColor: Colors.transparent,
                    focusColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    onTap: () async {
                      FFAppState().ShrekNCite =
                          listViewVillagesRecord.reference;
                      FFAppState().ShrekNCiteText =
                          touryVillageName(context, listViewVillagesRecord);
                      safeSetState(() {});
                      Navigator.pop(context);
                    },
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        title: Text(
                          touryVillageName(context, listViewVillagesRecord),
                          style: FlutterFlowTheme.of(context)
                              .titleLarge
                              .override(
                                fontFamily: FlutterFlowTheme.of(context)
                                    .titleLargeFamily,
                                letterSpacing: 0.0,
                                useGoogleFonts: !FlutterFlowTheme.of(context)
                                    .titleLargeIsCustom,
                              ),
                        ),
                        subtitle: Text(
                          FFLocalizations.of(context).getText(
                            'wgbjmhxo' /* Select  */,
                          ),
                          style:
                              FlutterFlowTheme.of(context).labelMedium.override(
                                    fontFamily: 'cairo',
                                    letterSpacing: 0.0,
                                  ),
                        ),
                        trailing: Icon(
                          Icons.select_all,
                          color: FlutterFlowTheme.of(context).secondaryText,
                          size: 24.0,
                        ),
                        tileColor:
                            FlutterFlowTheme.of(context).secondaryBackground,
                        dense: false,
                        contentPadding: const EdgeInsetsDirectional.fromSTEB(
                            12.0, 0.0, 12.0, 0.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
  }
}
