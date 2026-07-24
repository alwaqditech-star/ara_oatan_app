import 'package:easy_localization/easy_localization.dart';

import '/backend/backend.dart';
import '/core/app_design_system.dart';
import '/core/app_ux_widgets.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import '/core/toury_navigation.dart';
import '/core/toury_dialogs.dart';
import '/core/toury_firestore_cache.dart';
import '/core/toury_car_i18n.dart';
import 'list_car_model.dart';
export 'list_car_model.dart';

class ListCarWidget extends StatefulWidget {
  const ListCarWidget({super.key});

  static String routeName = 'ListCar';
  static String routePath = '/listCar';

  @override
  State<ListCarWidget> createState() => _ListCarWidgetState();
}

class _ListCarWidgetState extends State<ListCarWidget> {
  late ListCarModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ListCarModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  String _minHoursLabel(int hours) {
    if (hours == 1) return 'ux_one_hour'.tr();
    if (hours == 2) return 'ux_two_hours'.tr();
    return 'ux_hours_count'.tr(namedArgs: {'count': '$hours'});
  }

  Future<void> _selectCar(TypeCarRecord record) async {
    try {
      final isHafelh = record.ishafelh == true;
      final appVatPercent = isHafelh ? 10.0 : 15.0;
      final sr = record.sr;
      final hours = record.aglSaat.toDouble();
      if (sr == null) {
        throw StateError('missing car price');
      }

      int lineTotal(int? price, double h) =>
          functions.total(price, h) ?? 0;

      int lineVat(double percent, int sum) {
        if (sum <= 0) return 0;
        return functions.vat(percent, sum) ?? 0;
      }

      final countryVatPercent = FFAppState().VatDolh > 0
          ? FFAppState().VatDolh.toDouble()
          : appVatPercent;
      final hoursTotal = lineTotal(sr, hours);
      final serviceVat = lineVat(appVatPercent, hoursTotal);
      final countryVat = lineVat(countryVatPercent, hoursTotal);

      FFAppState().tebycar = touryTypeCarName(context, record);
      FFAppState().typecarRev = record.reference;
      FFAppState().srtypecar = record.sr;
      FFAppState().totalsaatandcar = lineTotal(sr, 8.0);
      FFAppState().notcar = touryTypeCarNote(context, record);
      FFAppState().saatcar = record.aglSaat;
      FFAppState().onsaahcar = record.sr;
      FFAppState().totalsaat = record.aglSaat;
      FFAppState().addhors = 0;
      FFAppState().TOTALmndob2 = 0;
      FFAppState().totalapp2 = 0;
      FFAppState().vat2 = 0;
      FFAppState().totalAllNow2 = 0;
      FFAppState().totalKsm = 0;
      FFAppState().UbKsm = record.totalKsmUb;
      FFAppState().NsbhKsm = record.nesbahkKsm;
      FFAppState().totalKsm2 = 0.0;
      FFAppState().totalmndob3 = lineTotal(FFAppState().srtypecar, hours).toDouble();

      FFAppState().TOTALmndob2 = hoursTotal;
      FFAppState().totalapp2 = serviceVat;
      FFAppState().vat2 = countryVat;
      FFAppState().totalAllNow2 =
          FFAppState().TOTALmndob2 + FFAppState().totalapp2 + FFAppState().vat2;

      FFAppState().TOTALmndob2 =
          FFAppState().TOTALmndob2 - FFAppState().totalapp2 - FFAppState().vat2;
      FFAppState().totalAllNow2 =
          FFAppState().TOTALmndob2 + FFAppState().totalapp2 + FFAppState().vat2;

      if (!isHafelh) {
        FFAppState().totalmndob3 = FFAppState().totalmndob3 -
            FFAppState().totalapp2 -
            FFAppState().vat2;
        FFAppState().totalAllnow3 = FFAppState().totalmndob3 +
            FFAppState().totalapp2 +
            FFAppState().vat2;
      } else {
        FFAppState().totalmndob3 = FFAppState().totalmndob3 +
            FFAppState().totalapp2 +
            FFAppState().vat2;
      }

      FFAppState().update(() {});

      if (!mounted) return;
      touryOnCarSelected(context);
    } catch (e, st) {
      debugPrint('_selectCar: $e\n$st');
      if (!mounted) return;
      TouryDialogs.showSnackBar(
        context,
        'ux_car_select_failed'.tr(),
        type: TouryMessageType.error,
      );
    }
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
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 22.0,
            ),
            onPressed: () => context.pop(),
          ),
          title: Text(
            FFLocalizations.of(context).getText('xkofy828' /* List of cars */),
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
          initialData: TouryFirestoreCache.peekTypeCars(),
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

            final sortedList = snapshot.data!;

            if (sortedList.isEmpty) {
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
              itemCount: sortedList.length + 1,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? 12 : 14),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TouryHelpBanner(
                        message: 'ux_car_list_hint'.tr(),
                        icon: Icons.directions_car_filled_outlined,
                      ),
                      const SizedBox(height: 4),
                      TouryText(
                        '${sortedList.length} ${'ux_car_available'.tr()}',
                        textAlign: TextAlign.center,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: TouryBrand.textSecondary,
                      ),
                    ],
                  );
                }

                final car = sortedList[index - 1];
                final price = formatNumber(
                  car.sr,
                  formatType: FormatType.decimal,
                  decimalType: DecimalType.automatic,
                  currency: '${FFAppState().RMZCurrency} ',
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
