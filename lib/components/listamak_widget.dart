import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/core/app_design_system.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'listamak_model.dart';
export 'listamak_model.dart';

/// قائمة الاماكن المضافة
class ListamakWidget extends StatefulWidget {
  const ListamakWidget({super.key});

  @override
  State<ListamakWidget> createState() => _ListamakWidgetState();
}

class _ListamakWidgetState extends State<ListamakWidget> {
  late ListamakModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ListamakModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FFAppState>();

    return Stack(
      children: [
        Stack(
          children: [
            Builder(
              builder: (context) {
                final mkss = FFAppState().cartmkss.toList();

                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: List.generate(mkss.length, (mkssIndex) {
                      final mkssItem = mkss[mkssIndex];
                      return ListView(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        scrollDirection: Axis.vertical,
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                                12.0, 6.0, 12.0, 6.0),
                            child: Container(
                              decoration: TouryBrand.cardDecoration(
                                context: context,
                                elevated: true,
                              ),
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                  12.0, 10.0, 8.0, 10.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: TouryBrand.teal.withValues(
                                        alpha: TouryBrand.isDark(context)
                                            ? 0.20
                                            : 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.place_rounded,
                                      color: FlutterFlowTheme.of(context)
                                          .primary,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      mkssItem.naim,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: FlutterFlowTheme.of(context)
                                          .labelLarge
                                          .override(
                                            fontFamily:
                                                FlutterFlowTheme.of(context)
                                                    .labelLargeFamily,
                                            color: TouryBrand.textPrimaryFor(
                                                context),
                                            fontSize: 16.0,
                                            letterSpacing: 0.0,
                                            useGoogleFonts:
                                                !FlutterFlowTheme.of(context)
                                                    .labelLargeIsCustom,
                                          ),
                                    ),
                                  ),
                                  FlutterFlowIconButton(
                                    borderColor:
                                        FlutterFlowTheme.of(context).error,
                                    borderRadius: 8.0,
                                    borderWidth: 1.0,
                                    buttonSize: 38.0,
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color:
                                          FlutterFlowTheme.of(context).error,
                                      size: 20.0,
                                    ),
                                    onPressed: () async {
                                      FFAppState()
                                          .removeFromCartmkss(mkssItem);
                                      FFAppState().addcart =
                                          FFAppState().addcart + -1;
                                      safeSetState(() {});
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                );
              },
            ),
          ],
        ),
        Align(
          alignment: const AlignmentDirectional(0.07, 1.0),
          child: FFButtonWidget(
            onPressed: () async {
              context.pushNamed(DemoDWidget.routeName);
            },
            text: FFLocalizations.of(context).getText(
              'uakk50nl' /* Book now */,
            ),
            icon: const Icon(
              Icons.done,
              size: 15.0,
            ),
            options: FFButtonOptions(
              height: 40.0,
              padding:
                  const EdgeInsetsDirectional.fromSTEB(16.0, 0.0, 16.0, 0.0),
              iconPadding:
                  const EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
              color: FlutterFlowTheme.of(context).primary,
              textStyle: FlutterFlowTheme.of(context).titleSmall.override(
                    fontFamily: FlutterFlowTheme.of(context).titleSmallFamily,
                    color: Colors.white,
                    letterSpacing: 0.0,
                    useGoogleFonts:
                        !FlutterFlowTheme.of(context).titleSmallIsCustom,
                  ),
              elevation: 0.0,
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ),
      ],
    );
  }
}
