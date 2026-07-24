import 'package:easy_localization/easy_localization.dart';

import '/backend/backend.dart';
import '/backend/gemini/gemini.dart';
import '/core/app_design_system.dart';
import '/core/toury_firestore_cache.dart';
import '/core/toury_car_i18n.dart';
import '/core/app_ux_widgets.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import 'car_model.dart';
export 'car_model.dart';

class CarWidget extends StatefulWidget {
  const CarWidget({super.key});

  static String routeName = 'car';
  static String routePath = '/car';

  @override
  State<CarWidget> createState() => _CarWidgetState();
}

class _CarWidgetState extends State<CarWidget> with TickerProviderStateMixin {
  late CarModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CarModel());
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  String _minHoursLabel(int hours) {
    if (hours == 1) return 'ساعة واحدة';
    if (hours == 2) return 'ساعتان';
    return '$hours ساعات';
  }

  Future<void> _selectCar(TypeCarRecord record) async {
    final localizedName = touryTypeCarName(context, record);
    if (record.ishafelh == true) {
      FFAppState().tebycar = localizedName;
      FFAppState().typecarRev = record.reference;
      FFAppState().srtypecar = record.sr;
      FFAppState().totalsaatandcar = functions.total(record.sr, 8.0)!;
      FFAppState().notcar = touryTypeCarNote(context, record);
      FFAppState().saatcar = record.aglSaat;
      FFAppState().onsaahcar = record.sr;
      FFAppState().totalsaat = record.aglSaat;
      FFAppState().addhors = 0;
      FFAppState().TOTALmndob2 = 0;
      FFAppState().totalapp2 = 0;
      FFAppState().vat2 = 0;
      FFAppState().totalAllNow2 = 0;
      FFAppState().update(() {});
      FFAppState().TOTALmndob2 = functions.total(
        FFAppState().srtypecar,
        FFAppState().totalsaat.toDouble(),
      )!;
      FFAppState().totalapp2 = functions.vat(
        15.0,
        functions.total(
          FFAppState().srtypecar,
          FFAppState().totalsaat.toDouble(),
        ),
      )!;
      FFAppState().vat2 = functions.vat(
        15.0,
        functions.vat(
          15.0,
          functions.total(
            FFAppState().srtypecar,
            FFAppState().totalsaat.toDouble(),
          ),
        ),
      )!;
      FFAppState().totalAllNow2 =
          FFAppState().TOTALmndob2 + FFAppState().totalapp2 + FFAppState().vat2;
      safeSetState(() {});
      if (!mounted) return;
      touryOnCarSelected(context);
    } else {
      FFAppState().tebycar = localizedName;
      FFAppState().typecarRev = record.reference;
      FFAppState().srtypecar = record.sr;
      FFAppState().totalsaatandcar = functions.total(
        record.sr,
        FFAppState().cartPriceSummary.length.toDouble(),
      )!;
      FFAppState().saatcar = record.aglSaat;
      FFAppState().onsaahcar = record.sr;
      FFAppState().totalsaat = record.aglSaat;
      FFAppState().addhors = 0;
      safeSetState(() {});
      geminiGenerateText(
        context,
        'هل من المنطقي ان ينتقل السائح بسيارة بسرعة معقولة  من  ${FFAppState().villtextnow}إلى المدن${FFAppState().textallAlmdn}بـ${FFAppState().totalsaat.toString()}ساعاتإذا كانت  الرحلة اساسا تستغرق 0 ساعات ولايوجد سفر  أكتب فقط(  لايوجد ملاحظات على )الرحلة نتمنى لكم رحلة موفقة وسعيدة واذا كان الرحلة تتطلب السفر  اقترح على المستخدم ساعات معينة اكتب مختصر وواضح بالعربية والإنجليزية',
      ).then((generatedText) {
        if (!mounted || generatedText == null) return;
        safeSetState(() => _model.msegai2 = generatedText);
        FFAppState().msegAi = generatedText;
        FFAppState().update(() {});
      });

      if (!mounted) return;
      touryOnCarSelected(context);
    }
    safeSetState(() {});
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
        backgroundColor: TouryBrand.surface,
        appBar: AppBar(
          backgroundColor: TouryBrand.tealDark,
          automaticallyImplyLeading: false,
          leading: FlutterFlowIconButton(
            borderColor: Colors.transparent,
            borderRadius: 30.0,
            borderWidth: 1.0,
            buttonSize: 48.0,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 24.0,
            ),
            onPressed: () => context.pop(),
          ),
          title: Text(
            FFLocalizations.of(context).getText(
              '3ve8qodr' /* Choose the type of car. */,
            ),
            style: const TextStyle(
              fontFamily: 'cairo',
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: StreamBuilder<List<TypeCarRecord>>(
          stream: TouryFirestoreCache.typeCarStream(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return TouryEmptyState(
                title: 'ux_car_list_error_title'.tr(),
                message: 'ux_car_list_error_msg'.tr(),
                icon: Icons.cloud_off_outlined,
                actionLabel: 'ux_retry'.tr(),
                onAction: () {
                  TouryFirestoreCache.invalidateTypeCar();
                  safeSetState(() {});
                },
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return Center(
                child: SpinKitChasingDots(
                  color: TouryBrand.teal,
                  size: 48.0,
                ),
              );
            }

            if (!snapshot.hasData) {
              return Center(
                child: SpinKitChasingDots(
                  color: TouryBrand.teal,
                  size: 48.0,
                ),
              );
            }

            final cars = snapshot.data!;
            if (cars.isEmpty) {
              return TouryEmptyState(
                title: 'ux_car_list_empty_title'.tr(),
                message: 'ux_car_list_empty_msg'.tr(),
                icon: Icons.directions_car_outlined,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              cacheExtent: 480,
              addRepaintBoundaries: true,
              addAutomaticKeepAlives: false,
              itemCount: cars.length + 1,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? 12 : 14),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return TouryHelpBanner(
                    message: 'ux_car_list_hint'.tr(),
                    icon: Icons.directions_car_filled_outlined,
                  );
                }

                final car = cars[index - 1];
                final price = formatNumber(
                  car.sr,
                  formatType: FormatType.decimal,
                  decimalType: DecimalType.automatic,
                  currency: 'ر.س ',
                );

                return TouryCarOptionCard(
                  title: touryTypeCarName(context, car),
                  imageUrl: car.img,
                  priceLabel: '$price / ${'ux_per_hour'.tr()}',
                  minHoursLabel:
                      '${'ux_min_hours'.tr()}: ${_minHoursLabel(car.aglSaat)}',
                  showArrowOnly: true,
                  onTap: () => _selectCar(car),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
