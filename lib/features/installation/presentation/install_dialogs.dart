import 'package:flutter/material.dart';

import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/layout/page_layout.dart';

/// Runs the install action of [installer]: the native dialog, or the matching
/// instruction dialog.
Future<void> runInstall(BuildContext context, AppInstaller installer) {
  return switch (installer.action) {
    InstallAction.none => Future<void>.value(),
    InstallAction.nativePrompt => installer.promptInstall(),
    InstallAction.chromiumSteps => _showSteps(context, _chromiumSteps),
    InstallAction.iosSteps => _showSteps(context, _iosSteps),
  };
}

class _Steps {
  const _Steps(this.title, this.intro, this.steps);

  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) intro;
  final List<String Function(AppLocalizations)> steps;
}

final _chromiumSteps = _Steps(
  (l10n) => l10n.installChromiumTitle,
  (l10n) => l10n.installChromiumIntro,
  [
    (l10n) => l10n.installChromiumStepComputer,
    (l10n) => l10n.installChromiumStepAndroid,
  ],
);

final _iosSteps = _Steps(
  (l10n) => l10n.installIosTitle,
  (l10n) => l10n.installIosIntro,
  [
    (l10n) => l10n.installIosStepShare,
    (l10n) => l10n.installIosStepAdd,
    (l10n) => l10n.installIosStepConfirm,
  ],
);

Future<void> _showSteps(BuildContext context, _Steps steps) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(steps.title(l10n)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(steps.intro(l10n)),
            for (final step in steps.steps) ...[
              const SizedBox(height: PageLayout.space12),
              Text(step(l10n)),
            ],
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          style: FilledButton.styleFrom(
            minimumSize: const Size(
              PageLayout.dialogActionWidth,
              PageLayout.dialogActionHeight,
            ),
          ),
          child: Text(l10n.installDialogClose),
        ),
      ],
    ),
  );
}
