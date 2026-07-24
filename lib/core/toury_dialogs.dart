import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webviewx_plus/webviewx_plus.dart';
import '/core/app_design_system.dart';
import '/flutter_flow/flutter_flow_theme.dart';

/// أنواع الرسائل المنبثقة.
enum TouryMessageType {
  success,
  error,
  warning,
  info,
}

/// نظام موحّد للرسائل المنبثقة — حوارات، تأكيدات، وإشعارات سفلية.
abstract final class TouryDialogs {
  static _Style _style(TouryMessageType type) => switch (type) {
        TouryMessageType.success => _Style(
              icon: Icons.check_circle_rounded,
              color: TouryBrand.success,
              bg: const Color(0xFFE8F8F5),
            ),
        TouryMessageType.error => _Style(
              icon: Icons.error_rounded,
              color: TouryBrand.error,
              bg: const Color(0xFFFFF0F1),
            ),
        TouryMessageType.warning => _Style(
              icon: Icons.warning_amber_rounded,
              color: const Color(0xFFB8860B),
              bg: const Color(0xFFFFF8E6),
            ),
        TouryMessageType.info => _Style(
              icon: Icons.info_rounded,
              color: TouryBrand.tealDark,
              bg: TouryBrand.tealLight,
            ),
      };

  /// رسالة تنبيه بزر واحد.
  static Future<void> showAlert(
    BuildContext context, {
    required String title,
    required String message,
    TouryMessageType type = TouryMessageType.info,
    String? confirmLabel,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogContext) => WebViewAware(
        child: _TouryDialogShell(
          type: type,
          title: title,
          message: message,
          actions: [
            _TouryDialogButton(
              label: confirmLabel ?? 'dialog_ok'.tr(),
              filled: true,
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        ),
      ),
    );
  }

  /// حوار تأكيد بزرّين — يُرجع true عند الموافقة.
  static Future<bool> showConfirm(
    BuildContext context, {
    required String title,
    required String message,
    TouryMessageType type = TouryMessageType.warning,
    String? confirmLabel,
    String? cancelLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (dialogContext) => WebViewAware(
        child: _TouryDialogShell(
          type: type,
          title: title,
          message: message,
          actions: [
            _TouryDialogButton(
              label: cancelLabel ?? 'dialog_cancel'.tr(),
              filled: false,
              onPressed: () => Navigator.pop(dialogContext, false),
            ),
            _TouryDialogButton(
              label: confirmLabel ?? 'dialog_confirm'.tr(),
              filled: true,
              destructive: destructive,
              onPressed: () => Navigator.pop(dialogContext, true),
            ),
          ],
        ),
      ),
    );
    return result ?? false;
  }

  /// إشعار سفلي منبثق.
  static void showSnackBar(
    BuildContext context,
    String message, {
    TouryMessageType type = TouryMessageType.info,
    bool loading = false,
    int durationSeconds = 4,
  }) {
    final style = _style(type);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: loading
            ? const Duration(days: 1)
            : Duration(seconds: durationSeconds),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: style.color,
            borderRadius: TouryBrand.borderRadiusMd,
            boxShadow: TouryBrand.cardShadow(elevated: true),
          ),
          child: Row(
            children: [
              if (loading)
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: 12),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Icon(style.icon, color: Colors.white, size: 24),
                ),
              Expanded(
                child: Text(
                  message,
                  softWrap: true,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'cairo',
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) =>
      showSnackBar(context, message, type: TouryMessageType.success);

  static void showError(BuildContext context, String message) =>
      showSnackBar(context, message, type: TouryMessageType.error);

  static void showWarning(BuildContext context, String message) =>
      showSnackBar(context, message, type: TouryMessageType.warning);

  /// رسائل شائعة جاهزة.
  static Future<void> showLocationError(BuildContext context) =>
      showAlert(
        context,
        title: 'dialog_error_title'.tr(),
        message: 'dialog_location_error'.tr(),
        type: TouryMessageType.error,
      );

  static Future<void> showCountryMismatch(BuildContext context) =>
      showAlert(
        context,
        title: 'dialog_country_mismatch_title'.tr(),
        message: 'dialog_country_mismatch_msg'.tr(),
        type: TouryMessageType.error,
      );

  static Future<void> showOutsideCoverage(BuildContext context) =>
      showAlert(
        context,
        title: 'dialog_outside_coverage_title'.tr(),
        message: 'dialog_outside_coverage_msg'.tr(),
        type: TouryMessageType.warning,
      );

  static Future<bool> confirmChangeCountry(BuildContext context) =>
      showConfirm(
        context,
        title: 'dialog_change_country_title'.tr(),
        message: 'dialog_change_country_msg'.tr(),
        type: TouryMessageType.warning,
        confirmLabel: 'dialog_yes'.tr(),
        cancelLabel: 'dialog_no'.tr(),
      );

  static Future<bool> confirmChangeCity(BuildContext context) =>
      showConfirm(
        context,
        title: 'dialog_change_city_title'.tr(),
        message: 'dialog_change_city_msg'.tr(),
        type: TouryMessageType.warning,
        confirmLabel: 'dialog_yes'.tr(),
        cancelLabel: 'dialog_no'.tr(),
      );

  static Future<bool> confirmUpdateLocation(BuildContext context) =>
      showConfirm(
        context,
        title: 'dialog_update_location_title'.tr(),
        message: 'dialog_update_location_msg'.tr(),
        type: TouryMessageType.warning,
        confirmLabel: 'dialog_yes'.tr(),
        cancelLabel: 'dialog_no'.tr(),
      );

  static Future<void> showSelectAllOptions(BuildContext context) =>
      showAlert(
        context,
        title: 'dialog_error_title'.tr(),
        message: 'dialog_select_all_options'.tr(),
        type: TouryMessageType.error,
      );
}

class _Style {
  const _Style({
    required this.icon,
    required this.color,
    required this.bg,
  });
  final IconData icon;
  final Color color;
  final Color bg;
}

class _TouryDialogShell extends StatelessWidget {
  const _TouryDialogShell({
    required this.type,
    required this.title,
    required this.message,
    required this.actions,
  });

  final TouryMessageType type;
  final String title;
  final String message;
  final List<_TouryDialogButton> actions;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final style = TouryDialogs._style(type);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.85, end: 1),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          decoration: BoxDecoration(
            color: theme.secondaryBackground,
            borderRadius: TouryBrand.borderRadiusLg,
            boxShadow: TouryBrand.cardShadow(elevated: true),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 24),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: style.bg,
                  shape: BoxShape.circle,
                ),
                child: Icon(style.icon, color: style.color, size: 34),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.headlineSmall.override(
                    fontFamily: 'cairo',
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    color: theme.tertiary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.bodyMedium.override(
                    fontFamily: 'cairo',
                    color: theme.secondaryText,
                    fontSize: 15,
                    lineHeight: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: actions.length == 1
                    ? SizedBox(
                        width: double.infinity,
                        child: actions.first,
                      )
                    : Row(
                        children: [
                          Expanded(child: actions.first),
                          const SizedBox(width: 10),
                          Expanded(child: actions.last),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TouryDialogButton extends StatelessWidget {
  const _TouryDialogButton({
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);
    final bg = destructive
        ? TouryBrand.error
        : filled
            ? null
            : Colors.transparent;
    final gradient = destructive || !filled
        ? null
        : TouryBrand.primaryGradient;
    final fg = filled ? Colors.white : theme.tertiary;
    final border = filled
        ? null
        : Border.all(color: theme.alternate, width: 1.5);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: TouryBrand.borderRadiusMd,
        child: Ink(
          height: 48,
          decoration: BoxDecoration(
            color: bg,
            gradient: gradient,
            borderRadius: TouryBrand.borderRadiusMd,
            border: border,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'cairo',
                color: fg,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
