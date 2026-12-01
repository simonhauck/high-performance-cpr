import 'dart:async';

import 'package:flutter/material.dart';

import 'package:high_performance_cpr/core/clock.dart';
import 'package:high_performance_cpr/core/vibrator.dart';
import 'package:high_performance_cpr/core/wake_lock.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_session.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/reanimationsfall_page.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/start_card.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/timer_format.dart';
import 'package:high_performance_cpr/features/leitlinienprofil/presentation/leitlinienprofil_chip.dart';
import 'package:high_performance_cpr/features/settings/data/disclaimer_store.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/features/tutorial/presentation/tutorial_page.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/dialogs/rechtlicher_hinweis_dialog.dart';
import 'package:high_performance_cpr/ui/layout/page_layout.dart';
import 'package:high_performance_cpr/ui/layout/page_scaffold.dart';
import 'package:high_performance_cpr/ui/navigation/app_destination.dart';
import 'package:high_performance_cpr/ui/navigation/app_drawer.dart';
import 'package:high_performance_cpr/ui/navigation/app_routes.dart';

/// Starts a new Reanimationsfall or resumes the stored active one.
class StartPage extends StatefulWidget {
  const StartPage({
    super.key,
    required this.clock,
    required this.routes,
    required this.wakeLock,
    required this.vibrator,
    required this.session,
    required this.disclaimerStore,
  });

  final AppClock clock;
  final AppRoutes routes;
  final WakeLock wakeLock;
  final Vibrator vibrator;
  final ReanimationsfallSession session;
  final DisclaimerStore disclaimerStore;

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  Reanimationsfall? _activeFall;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    widget.routes.demoStartRequest.addListener(_startDemoReanimationsfall);
    _loadActive().then((_) => _showFirstStartDialogs());
  }

  /// The Rechtlicher Hinweis comes before the Anleitung on the first start.
  Future<void> _showFirstStartDialogs() async {
    await _showDisclaimerOnFirstStart();
    await _showTutorialOnFirstLaunch();
  }

  @override
  void dispose() {
    widget.routes.demoStartRequest.removeListener(_startDemoReanimationsfall);
    super.dispose();
  }

  /// Shows the Rechtlicher Hinweis once, never while a Reanimationsfall is
  /// active, so an emergency is not delayed.
  Future<void> _showDisclaimerOnFirstStart() async {
    if (!mounted || _activeFall != null) return;
    if (await widget.disclaimerStore.isAcknowledged()) return;
    if (!mounted) return;
    await showRechtlicherHinweisDialog(context);
    await widget.disclaimerStore.acknowledge();
  }

  Future<void> _showTutorialOnFirstLaunch() async {
    final store = widget.routes.tutorialStore;
    if (!mounted || await store.hasSeen()) return;
    await store.markSeen();
    if (!mounted) return;

    final outcome = await showTutorial(
      context,
      canStartDemo: _activeFall == null,
    );
    if (outcome == TutorialOutcome.startDemo) {
      await _startDemoReanimationsfall();
    }
  }

  Future<void> _startDemoReanimationsfall() async {
    // A demo case must never replace the active one.
    if (!mounted || _loading || _activeFall != null) return;
    await _startReanimationsfall(demoMode: true);
  }

  Future<void> _loadActive() async {
    final fall = await widget.session.loadActive();
    if (!mounted) return;
    setState(() {
      _activeFall = fall;
      _loading = false;
    });
  }

  Future<void> _openReanimationsfall(Reanimationsfall reanimationsfall) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReanimationsfallPage(
          reanimationsfall: reanimationsfall,
          wakeLock: widget.wakeLock,
          vibrator: widget.vibrator,
          routes: widget.routes,
          session: widget.session,
        ),
      ),
    );
    if (!mounted) return;
    await _loadActive();
  }

  /// Starts a Reanimationsfall; [demoMode] forces Demo-Modus for this case
  /// without changing the setting.
  Future<void> _startReanimationsfall({bool demoMode = false}) async {
    final settings = widget.routes.settings;
    final reanimationsfall = Reanimationsfall.start(
      clock: widget.clock,
      leitlinienprofil: settings.leitlinienprofil,
      vibrationEnabled: settings.vibrationEnabled,
      demoMode: settings.demoMode || demoMode,
    );

    await widget.session.persist(reanimationsfall);
    if (!mounted) return;
    await _openReanimationsfall(reanimationsfall);
  }

  Future<void> _resumeActive() async {
    final fall = _activeFall;
    if (fall == null) return;
    await _openReanimationsfall(fall);
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      maxWidth: PageLayout.maxContentWidth,
      endDrawer: AppDrawer(routes: widget.routes),
      footer: !_loading && _activeFall == null
          ? (context, layout) => _DemoModusToggle(
              settings: widget.routes.settings,
              layout: layout,
            )
          : null,
      header: (context, layout) => _StartHeader(
        layout: layout,
        settings: widget.routes.settings,
        hasActiveFall: _activeFall != null,
        onOpenSettings: () => _openSettings(context),
      ),
      content: (context, layout) {
        if (_loading) {
          return const Center(child: CircularProgressIndicator());
        }

        final activeFall = _activeFall;
        if (activeFall != null) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PageLayout.activeCaseMaxWidth,
              ),
              child: _ActiveReanimationsfallCard(
                layout: layout,
                reanimationsfall: activeFall,
                onResume: _resumeActive,
              ),
            ),
          );
        }

        // A resuscitation that was already running is captured afterwards in
        // the Vorbehandlung form, so the start page asks nothing up front.
        return Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PageLayout.activeCaseMaxWidth,
              ),
              child: _StartNowCard(
                layout: layout,
                onStart: _startReanimationsfall,
              ),
            ),
          ),
        );
      },
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => widget.routes.page(AppDestination.einstellungen),
      ),
    );
  }
}

class _ActiveReanimationsfallCard extends StatelessWidget {
  const _ActiveReanimationsfallCard({
    required this.layout,
    required this.reanimationsfall,
    required this.onResume,
  });

  final PageLayout layout;
  final Reanimationsfall reanimationsfall;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return StartCard(
      layout: layout,
      children: [
        Text(
          l10n.activeCaseDescription,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: layout.cardLabelGap),
        LeitlinienprofilChip(
          leitlinienprofil: reanimationsfall.leitlinienprofil,
          compact: layout.isCompact,
        ),
        SizedBox(height: layout.cardLabelGap),
        Text(
          l10n.startzeitValue(formatWallTime(reanimationsfall.startzeit)),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: layout.cardActionGap),
        FilledButton.icon(
          onPressed: onResume,
          icon: const Icon(Icons.play_arrow),
          label: Text(l10n.resumeCaseButton),
          style: FilledButton.styleFrom(
            minimumSize: Size.fromHeight(layout.primaryActionHeight),
            textStyle: theme.textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}

/// The small app icon, followed by the app name when there is room for it.
///
/// The name is never ellipsized or scaled: when it does not fit completely
/// next to the other header controls, the icon is shown alone.
class _BrandLabel extends StatelessWidget {
  const _BrandLabel({
    required this.name,
    required this.style,
    required this.showName,
  });

  final String name;
  final TextStyle? style;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final icon = Image.asset(
      'assets/branding/app_icon.png',
      width: PageLayout.brandIconSize,
      height: PageLayout.brandIconSize,
      excludeFromSemantics: true,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: name, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final fits =
            PageLayout.brandIconSize + PageLayout.space8 + painter.width <=
            constraints.maxWidth;
        painter.dispose();

        if (!showName || !fits) {
          return Align(
            alignment: Alignment.centerLeft,
            child: Semantics(label: name, child: icon),
          );
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: PageLayout.space8),
            Text(name, style: style),
          ],
        );
      },
    );
  }
}

class _StartHeader extends StatelessWidget {
  const _StartHeader({
    required this.layout,
    required this.settings,
    required this.hasActiveFall,
    required this.onOpenSettings,
  });

  final PageLayout layout;
  final AppSettings settings;
  final bool hasActiveFall;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final appTitleStyle =
        (layout.isCompact
                ? theme.textTheme.labelSmall
                : theme.textTheme.labelLarge)
            ?.copyWith(color: theme.colorScheme.primary);
    final titleStyle =
        (layout.isCompact
                ? theme.textTheme.titleMedium
                : theme.textTheme.headlineSmall)
            ?.copyWith(fontWeight: FontWeight.w700);
    final title = hasActiveFall ? l10n.activeCaseTitle : l10n.newCaseTitle;

    final chip = AnimatedBuilder(
      animation: settings,
      builder: (context, _) => LeitlinienprofilChip(
        leitlinienprofil: settings.leitlinienprofil,
        compact: layout.isCompact,
        onPressed: onOpenSettings,
      ),
    );

    final branding = _BrandLabel(
      name: l10n.appLongTitle,
      style: appTitleStyle,
      showName: !layout.isCompact,
    );

    if (layout.stacksStartHeader) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: branding),
              chip,
              const SizedBox(width: PageLayout.space8),
              const AppMenuButton(),
            ],
          ),
          const SizedBox(height: PageLayout.space4),
          Text(title, style: titleStyle),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              branding,
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(title, style: titleStyle),
              ),
            ],
          ),
        ),
        chip,
        const SizedBox(width: PageLayout.space8),
        const AppMenuButton(),
      ],
    );
  }
}

class _DemoModusToggle extends StatelessWidget {
  const _DemoModusToggle({required this.settings, required this.layout});

  final AppSettings settings;
  final PageLayout layout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: PageLayout.activeCaseMaxWidth,
            ),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              visualDensity: layout.demoModeToggleDensity,
              title: Text(l10n.demoModusToggleLabel),
              subtitle: layout.showSettingDescriptions
                  ? Text(l10n.demoModusToggleDescription)
                  : null,
              value: settings.demoMode,
              onChanged: (value) => settings.demoMode = value,
            ),
          ),
        );
      },
    );
  }
}

class _StartNowCard extends StatelessWidget {
  const _StartNowCard({required this.layout, required this.onStart});

  final PageLayout layout;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return StartCard(
      layout: layout,
      children: [
        StartCardTitle(l10n.startNowTitle, layout: layout),
        if (!layout.isCompact) ...[
          const SizedBox(height: PageLayout.space4),
          Text(
            l10n.startNowDescription,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: PageLayout.space16),
        ] else
          const SizedBox(height: PageLayout.space8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.startNowButton),
            style: FilledButton.styleFrom(
              minimumSize: Size.fromHeight(layout.primaryActionHeight),
              textStyle: theme.textTheme.titleMedium,
            ),
          ),
        ),
      ],
    );
  }
}
