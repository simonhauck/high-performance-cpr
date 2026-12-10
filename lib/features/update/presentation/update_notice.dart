import 'package:flutter/material.dart';

import 'package:high_performance_cpr/features/update/domain/app_updater.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';

/// Offers to restart the app with the waiting new version.
///
/// The notice stays until it is used or closed. Callers decide when it may
/// appear; it must never cover a running Reanimationsfall.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showUpdateNotice(
  BuildContext context,
  AppUpdater updater,
) {
  final l10n = AppLocalizations.of(context);
  return ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(l10n.updateNoticeMessage),
      persist: true,
      showCloseIcon: true,
      action: SnackBarAction(
        label: l10n.updateNoticeAction,
        onPressed: updater.applyUpdate,
      ),
    ),
  );
}
