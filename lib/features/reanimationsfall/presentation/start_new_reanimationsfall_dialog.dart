import 'package:flutter/material.dart';

import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/format/wall_time_format.dart';

/// Asks whether the open Reanimationsfall may be ended as Nicht abgeschlossen
/// so a new one can start.
///
/// Shows the Startzeit and the time of the last Protokolleintrag of the open
/// case. Returns `true` only when the Zeitnehmer confirms.
Future<bool> showStartNewReanimationsfallDialog(
  BuildContext context, {
  required DateTime startzeit,
  required DateTime letzterEintrag,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext);
      return AlertDialog(
        title: Text(l10n.startNewCaseTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.startNewCaseStartzeit(formatWallTime(startzeit))),
            Text(l10n.startNewCaseLastEntry(formatWallTime(letzterEintrag))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.startNewCaseConfirm),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
