import 'dart:async';

import 'package:flutter/material.dart';

import 'package:high_performance_cpr/core/vibrator.dart';
import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/layout/content_page_scaffold.dart';
import 'package:high_performance_cpr/ui/layout/page_layout.dart';
import 'package:high_performance_cpr/ui/navigation/app_destination.dart';
import 'package:high_performance_cpr/ui/navigation/app_routes.dart';

/// The app-wide settings for the Leitlinienprofil and alert signals.
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.settings,
    required this.vibrator,
    required this.routes,
  });

  final AppSettings settings;
  final Vibrator vibrator;
  final AppRoutes routes;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  /// Null while unknown.
  bool? _vibrationSupported;

  @override
  void initState() {
    super.initState();
    unawaited(_checkVibrationSupport());
  }

  Future<void> _checkVibrationSupport() async {
    final supported = await widget.vibrator.isSupported();
    if (mounted) setState(() => _vibrationSupported = supported);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = widget.settings;

    return ContentPageScaffold.builder(
      title: l10n.settingsTitle,
      routes: widget.routes,
      currentDestination: AppDestination.einstellungen,
      bodyBuilder: (context) => AnimatedBuilder(
        animation: settings,
        builder: (context, _) => ListView(
          padding: PageLayout.contentPagePadding,
          children: [
            Text(
              l10n.settingsLeitlinienprofilSection,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: PageLayout.space4),
            Text(
              l10n.settingsLeitlinienprofilDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: PageLayout.space16),
            SegmentedButton<Leitlinienprofil>(
              segments: [
                ButtonSegment(
                  value: Leitlinienprofil.erc2025,
                  label: Text(l10n.guidelineErc2025),
                ),
                ButtonSegment(
                  value: Leitlinienprofil.aha2025,
                  label: Text(l10n.guidelineAha2025),
                ),
              ],
              selected: {settings.leitlinienprofil},
              onSelectionChanged: (selection) {
                settings.leitlinienprofil = selection.single;
              },
            ),
            const Divider(height: PageLayout.space40),
            Text(
              l10n.settingsAlertsSection,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsVibration),
              subtitle: Text(l10n.settingsVibrationDescription),
              value: settings.vibrationEnabled,
              onChanged: (value) => settings.vibrationEnabled = value,
            ),
            if (settings.vibrationEnabled && _vibrationSupported == false)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: PageLayout.iconSmall,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: PageLayout.space8),
                  Expanded(
                    child: Text(
                      l10n.settingsVibrationUnsupported,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
