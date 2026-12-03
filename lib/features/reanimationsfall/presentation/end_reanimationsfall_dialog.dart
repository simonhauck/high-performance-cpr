import 'package:flutter/material.dart';

import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/layout/page_layout.dart';

/// The German label for a Beendigungsgrund.
String beendigungsgrundLabel(AppLocalizations l10n, Beendigungsgrund grund) {
  return switch (grund) {
    Beendigungsgrund.uebergabe => l10n.endReasonHandover,
    Beendigungsgrund.abbruch => l10n.endReasonAbort,
    Beendigungsgrund.sonstiges => l10n.endReasonOther,
    Beendigungsgrund.nichtAbgeschlossen => l10n.endReasonIncomplete,
  };
}

/// The choice made in the end dialog.
sealed class ReanimationsfallEndChoice {
  const ReanimationsfallEndChoice();
}

/// End the case with a reason.
class EndWithReason extends ReanimationsfallEndChoice {
  const EndWithReason(this.grund);

  final Beendigungsgrund grund;
}

/// Mark the case as Verworfen instead of ending it.
class DiscardReanimationsfall extends ReanimationsfallEndChoice {
  const DiscardReanimationsfall();
}

/// Asks for the reason before the Reanimationsfall is closed.
class EndReanimationsfallDialog extends StatelessWidget {
  const EndReanimationsfallDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final gruende = Beendigungsgrund.values.where((g) => g.istWaehlbar);

    return AlertDialog(
      scrollable: true,
      title: Text(l10n.endCaseTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.endCaseReasonLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: PageLayout.space8),
          for (final grund in gruende) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).pop(EndWithReason(grund)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    PageLayout.dialogOptionHeight,
                  ),
                ),
                child: Text(beendigungsgrundLabel(l10n, grund)),
              ),
            ),
            if (grund != gruende.last)
              const SizedBox(height: PageLayout.space8),
          ],
          const SizedBox(height: PageLayout.space8),
          const Divider(),
          const SizedBox(height: PageLayout.space8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).pop(const DiscardReanimationsfall()),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  PageLayout.dialogOptionHeight,
                ),
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error),
              ),
              child: Text(l10n.discardCaseButton),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
      ],
    );
  }
}
