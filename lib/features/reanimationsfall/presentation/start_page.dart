import 'dart:async';

import 'package:flutter/material.dart';

import 'package:high_performance_cpr/core/clock.dart';
import 'package:high_performance_cpr/core/vibrator.dart';
import 'package:high_performance_cpr/core/wake_lock.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_session.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/reanimationsfall_page.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/start_card.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/start_new_reanimationsfall_dialog.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/timer_format.dart';
import 'package:high_performance_cpr/features/leitlinienprofil/presentation/leitlinienprofil_chip.dart';
import 'package:high_performance_cpr/features/settings/data/disclaimer_store.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/features/tutorial/presentation/tutorial_page.dart';
import 'package:high_performance_cpr/features/update/domain/app_updater.dart';
import 'package:high_performance_cpr/features/update/presentation/update_notice.dart';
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
    required this.appUpdater,
    required this.showFirstStartDialogs,
  });

  final AppClock clock;
  final AppRoutes routes;
  final WakeLock wakeLock;
  final Vibrator vibrator;
  final ReanimationsfallSession session;
  final DisclaimerStore disclaimerStore;

  /// Reports a waiting new version of the web app.
  final AppUpdater appUpdater;

  /// Whether the Rechtlicher Hinweis and the Anleitung open automatically on
  /// the first start.
  final bool showFirstStartDialogs;

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> with WidgetsBindingObserver {
  Reanimationsfall? _activeFall;
  bool _loading = true;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _updateNotice;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.routes.demoStartRequest.addListener(_startDemoReanimationsfall);
    widget.appUpdater.addListener(_syncUpdateNotice);
    _loadActive().then((_) {
      if (widget.showFirstStartDialogs) return _showFirstStartDialogs();
    });
  }

  /// Runs again whenever the start page becomes the visible route, e.g. after
  /// a case ended on its summary page.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) ?? false) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncUpdateNotice());
    }
  }

  /// The Rechtlicher Hinweis comes before the Anleitung on the first start.
  Future<void> _showFirstStartDialogs() async {
    await _showDisclaimerOnFirstStart();
    await _showTutorialOnFirstLaunch();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.routes.demoStartRequest.removeListener(_startDemoReanimationsfall);
    widget.appUpdater.removeListener(_syncUpdateNotice);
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
      appInstaller: widget.routes.appInstaller,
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

  /// Reloads the active case when the app returns while the start page is
  /// the visible route; never while a case screen or a dialog is on top.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (!mounted || _loading) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _loadActive();
  }

  /// Loads the active case; a case left inactive for too long is ended as
  /// Nicht abgeschlossen first, without a notice.
  Future<void> _loadActive() async {
    final fall = await widget.session.loadActiveForStart();
    if (!mounted) return;
    setState(() {
      _activeFall = fall;
      _loading = false;
    });
    _syncUpdateNotice();
  }

  /// Offers a waiting new version on the visible start page. Restarting would
  /// interrupt a Reanimationsfall, so the notice never shows while one is
  /// active; it comes back on every start and resume until the update.
  void _syncUpdateNotice() {
    if (!mounted) return;
    final allowed =
        !_loading && _activeFall == null && widget.appUpdater.isUpdateReady;
    if (!allowed) return _hideUpdateNotice();
    if (_updateNotice != null) return;
    if (!(ModalRoute.isCurrentOf(context) ?? true)) return;

    final notice = showUpdateNotice(context, widget.appUpdater);
    _updateNotice = notice;
    notice.closed.then((_) {
      if (identical(_updateNotice, notice)) _updateNotice = null;
    });
  }

  void _hideUpdateNotice() {
    if (_updateNotice == null) return;
    _updateNotice = null;
    // Clears queued SnackBars too; closing a queued one directly would fail.
    ScaffoldMessenger.of(context).clearSnackBars();
  }

  Future<void> _openReanimationsfall(Reanimationsfall reanimationsfall) async {
    _hideUpdateNotice();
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

  /// Ends the open case as Nicht abgeschlossen after confirmation and starts
  /// a new one.
  Future<void> _startNewOverActive() async {
    final fall = _activeFall;
    if (fall == null) return;
    final confirmed = await showStartNewReanimationsfallDialog(
      context,
      startzeit: fall.startzeit,
      letzterEintrag: fall.letzterEintragZeitpunkt,
    );
    if (!confirmed || !mounted) return;

    await widget.session.endNichtAbgeschlossen(fall);
    if (!mounted) return;
    setState(() => _activeFall = null);
    await _startReanimationsfall();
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
        onOpenSettings: () => _openSettings(context),
      ),
      content: (context, layout) {
        if (_loading) {
          return const Center(child: CircularProgressIndicator());
        }

        final activeFall = _activeFall;
        if (activeFall != null) {
          return Center(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: PageLayout.activeCaseMaxWidth,
                ),
                child: _ActiveReanimationsfallCard(
                  layout: layout,
                  reanimationsfall: activeFall,
                  onResume: _resumeActive,
                  onStartNew: _startNewOverActive,
                ),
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
    required this.onStartNew,
  });

  final PageLayout layout;
  final Reanimationsfall reanimationsfall;
  final VoidCallback onResume;
  final VoidCallback onStartNew;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return StartCard(
      layout: layout,
      children: [
        StartCardTitle(l10n.activeCaseTitle, layout: layout),
        SizedBox(height: layout.cardTitleGap),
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
        const SizedBox(height: PageLayout.space8),
        OutlinedButton(
          onPressed: onStartNew,
          style: OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(layout.secondaryActionHeight),
          ),
          child: Text(l10n.startNewCaseButton),
        ),
      ],
    );
  }
}

class _StartHeader extends StatelessWidget {
  const _StartHeader({
    required this.layout,
    required this.settings,
    required this.onOpenSettings,
  });

  final PageLayout layout;
  final AppSettings settings;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final nameStyle =
        (layout.usesSmallBrandName
                ? theme.textTheme.titleSmall
                : theme.textTheme.titleMedium)
            ?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            );

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(layout.brandIconCorner),
                child: Image.asset(
                  'assets/branding/app_icon.png',
                  width: layout.brandIconExtent,
                  height: layout.brandIconExtent,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: PageLayout.space8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l10n.appLongTitle, style: nameStyle),
                ),
              ),
            ],
          ),
        ),
        AnimatedBuilder(
          animation: settings,
          builder: (context, _) => LeitlinienprofilChip(
            leitlinienprofil: settings.leitlinienprofil,
            compact: layout.isCompact,
            onPressed: onOpenSettings,
          ),
        ),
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
