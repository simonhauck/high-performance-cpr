import 'dart:async';

import 'package:flutter/material.dart';

import 'package:high_performance_cpr/core/vibrator.dart';
import 'package:high_performance_cpr/core/wake_lock.dart';
import 'package:high_performance_cpr/features/leitlinienprofil/domain/leitlinienprofil.dart';
import 'package:high_performance_cpr/features/messwerte/presentation/messwerte_page.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_session.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/rhythmusanalyse.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/signal_detector.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/actions_sheet.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/adrenalin_panel.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/amiodaron_panel.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/end_reanimationsfall_dialog.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/leave_reanimationsfall_dialog.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/phase_action_bar.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/phase_strip.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/protokoll_corrections_mixin.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/protokoll_format.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/protokoll_page.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/reanimationsfall_summary_page.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/rhythmusanalyse_dialog.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/schock_count_chip.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/timer_format.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/top_notice_banner.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/dialogs/destructive_confirm_dialog.dart';
import 'package:high_performance_cpr/ui/dialogs/notiz_erfassen_dialog.dart';
import 'package:high_performance_cpr/ui/layout/page_layout.dart';
import 'package:high_performance_cpr/ui/theme/due_colors.dart';
import 'package:high_performance_cpr/ui/theme/panel_tone.dart';
import 'package:high_performance_cpr/ui/layout/page_scaffold.dart';
import 'package:high_performance_cpr/ui/navigation/app_drawer.dart';
import 'package:high_performance_cpr/ui/navigation/app_routes.dart';
import 'package:high_performance_cpr/ui/wrapping_button_label.dart';

/// The running Reanimationsfall in its current Reanimationsphase.
class ReanimationsfallPage extends StatefulWidget {
  const ReanimationsfallPage({
    super.key,
    required this.reanimationsfall,
    required this.wakeLock,
    required this.vibrator,
    required this.routes,
    required this.session,
  });

  final Reanimationsfall reanimationsfall;
  final WakeLock wakeLock;
  final Vibrator vibrator;
  final AppRoutes routes;
  final ReanimationsfallSession session;

  @override
  State<ReanimationsfallPage> createState() => _ReanimationsfallPageState();
}

class _ReanimationsfallPageState extends State<ReanimationsfallPage>
    with
        WidgetsBindingObserver,
        ProtokollCorrectionsMixin<ReanimationsfallPage> {
  Timer? _ticker;
  final _signalDetector = SignalDetector();
  Timer? _noticeTimer;

  /// The text of the top notice, and the entries it offers to undo; a notice
  /// without entries only confirms.
  ({List<ProtokollEintragRef> refs, String text})? _notice;

  @override
  Reanimationsfall get protokollFall => widget.reanimationsfall;

  @override
  ReanimationsfallSession get protokollSession => widget.session;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(widget.wakeLock.enable());
    // Seeds the detector so a case that is already due does not signal.
    _signalDetector.update(widget.reanimationsfall.snapshot());
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted) return;
      setState(() {});
      _signalDueActions();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _noticeTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(widget.wakeLock.disable());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      widget.reanimationsfall.reconcileWithWallClock();
      setState(() {});
      _signalDueActions();
    }
  }

  /// Vibrates once for every action that became due since the last check.
  void _signalDueActions() {
    final anlaesse = _signalDetector.update(widget.reanimationsfall.snapshot());
    if (anlaesse.isNotEmpty) unawaited(widget.vibrator.vibrate());
  }

  void _mutate(VoidCallback action) {
    setState(action);
    _signalDueActions();
    unawaited(widget.session.persist(widget.reanimationsfall));
  }

  /// How long the undo SnackBar after a one-tap entry stays visible.
  static const _undoDuration = Duration(seconds: 6);

  /// Runs a one-tap command and offers to undo the entries it recorded.
  void _mutateWithUndo(List<ProtokollEintragRef> Function() action) {
    var refs = const <ProtokollEintragRef>[];
    _mutate(() => refs = action());
    _offerUndo(refs);
  }

  /// Shows the undo notice for [refs], replacing any previous one.
  void _offerUndo(List<ProtokollEintragRef> refs) {
    if (refs.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final eintraege = widget.reanimationsfall.snapshot().protokoll.eintraege;
    final text = [
      for (final ref in refs)
        for (final eintrag in eintraege)
          if (eintrag.ref == ref)
            protokollDatenText(l10n, eintrag.daten, nummer: eintrag.nummer),
    ].join(' · ');

    _showNotice(l10n.undoRecordedNotice(text), refs: refs);
  }

  /// Shows [text] as the top notice, replacing any previous one.
  void _showNotice(String text, {List<ProtokollEintragRef> refs = const []}) {
    _noticeTimer?.cancel();
    _noticeTimer = Timer(_undoDuration, _dismissNotice);
    setState(() => _notice = (refs: refs, text: text));
  }

  /// Shows correction notices at the top like the undo notice.
  @override
  void showProtokollNotice(String text) => _showNotice(text);

  void _dismissNotice() {
    _noticeTimer?.cancel();
    _noticeTimer = null;
    if (!mounted || _notice == null) return;
    setState(() => _notice = null);
  }

  /// Removes the entries of the last one-tap command as append-only
  /// Korrekturen, so the Änderungsverlauf keeps them.
  void _undo(List<ProtokollEintragRef> refs) {
    _dismissNotice();
    if (!mounted) return;
    for (final ref in refs) {
      if (!applyProtokollKorrektur(ProtokollEintragEntfernt(ziel: ref))) {
        return;
      }
    }
  }

  /// Enters the Analysephase without an undo notice: the phase change is
  /// self-evident, and the result entry that follows offers its own undo.
  void _enterAnalysephase() {
    _mutate(widget.reanimationsfall.enterAnalysephase);
  }

  void _recordSchock() {
    _mutateWithUndo(() => [widget.reanimationsfall.recordSchock()]);
  }

  void _recordAdrenalin() {
    _mutateWithUndo(() => [widget.reanimationsfall.recordAdrenalin()]);
  }

  void _recordAmiodaron() {
    _mutateWithUndo(() => [widget.reanimationsfall.recordAmiodaron()]);
  }

  void _resumeResuscitation() {
    _mutate(widget.reanimationsfall.resumeResuscitation);
  }

  Future<void> _openActions() async {
    final snapshot = widget.reanimationsfall.snapshot();
    await showActionsSheet(
      context,
      onOpenMesswerte: _openMesswerte,
      onOpenProtokoll: _openProtokoll,
      onRecordNotiz: _recordNotiz,
      onRecordVorbehandlung: openVorbehandlung,
      onEndCase: _endReanimationsfall,
      onRecordSchock: snapshot.istLaufend ? _recordSchock : null,
      onRestartDruckphase: snapshot.kannDruckphaseNeuStarten
          ? _restartDruckphase
          : null,
    );
  }

  void _restartDruckphase() {
    _mutateWithUndo(() => [widget.reanimationsfall.restartDruckphase()]);
  }

  void _advanceDemoTime() {
    _mutate(
      () =>
          widget.reanimationsfall.advanceDemoTime(const Duration(seconds: 30)),
    );
  }

  Future<void> _recordNotiz() async {
    final text = await showNotizErfassenDialog(context);
    if (text == null || !mounted) return;

    _mutate(() => widget.reanimationsfall.recordNotiz(text));
  }

  void _openMesswerte() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MesswertePage(
          routes: widget.routes,
          reanimationsfall: widget.reanimationsfall,
          session: widget.session,
        ),
      ),
    );
  }

  Future<void> _openProtokoll() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProtokollPage(
          reanimationsfall: widget.reanimationsfall,
          session: widget.session,
          routes: widget.routes,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _endReanimationsfall() async {
    final choice = await showDialog<ReanimationsfallEndChoice>(
      context: context,
      builder: (_) => const EndReanimationsfallDialog(),
    );
    if (choice == null || !mounted) return;

    switch (choice) {
      case EndWithReason(:final grund):
        setState(() => widget.reanimationsfall.endReanimationsfall(grund));
        await widget.session.persist(widget.reanimationsfall);
        if (!mounted) return;

        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ReanimationsfallSummaryPage(
              reanimationsfall: widget.reanimationsfall,
              session: widget.session,
              routes: widget.routes,
            ),
          ),
        );
      case DiscardReanimationsfall():
        await _discardReanimationsfall();
    }
  }

  /// Asks before a running (or ROSC) case is left via back.
  Future<void> _requestLeave() async {
    final choice = await showLeaveReanimationsfallDialog(context);
    if (choice == null || !mounted) return;

    switch (choice) {
      case LeaveReanimationsfallChoice.stay:
        return;
      case LeaveReanimationsfallChoice.endCase:
        await _endReanimationsfall();
      case LeaveReanimationsfallChoice.leave:
        Navigator.of(context).pop();
    }
  }

  Future<void> _discardReanimationsfall() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDestructiveConfirmDialog(
      context,
      title: l10n.discardCaseTitle,
      description: l10n.discardCaseDescription,
      confirmLabel: l10n.discardCaseConfirm,
    );
    if (!confirmed || !mounted) return;

    setState(widget.reanimationsfall.discardReanimationsfall);
    await widget.session.persist(widget.reanimationsfall);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _recordRhythmusanalyse(
    RhythmusanalyseKategorie kategorie,
  ) async {
    final abschluss = await showDialog<RhythmusanalyseAbschluss>(
      context: context,
      builder: (_) => RhythmusanalyseDialog(initialKategorie: kategorie),
    );
    if (abschluss == null || !mounted) return;

    _mutateWithUndo(
      () => widget.reanimationsfall.completeRhythmusanalyse(
        abschluss.ergebnis,
        schockAbgegeben: abschluss.schockAbgegeben,
      ),
    );
  }

  Future<void> _recordRosc() async {
    final confirmed = await showRoscConfirmDialog(context);
    if (confirmed != true || !mounted) return;

    _mutateWithUndo(
      () => widget.reanimationsfall.completeRhythmusanalyse(
        RhythmusanalyseErgebnis.rosc,
      ),
    );
  }

  void _recordUnklar() {
    _mutateWithUndo(
      () => widget.reanimationsfall.completeRhythmusanalyse(
        RhythmusanalyseErgebnis.unklar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.reanimationsfall.snapshot();

    final isRunning = snapshot.istLaufend || snapshot.istRosc;

    return PopScope(
      canPop: !isRunning,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        unawaited(_requestLeave());
      },
      child: Stack(children: [_buildScaffold(snapshot), _buildNotice()]),
    );
  }

  Widget _buildNotice() {
    final notice = _notice;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: PageLayout.activeCaseMaxWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.all(PageLayout.space8),
            child: AnimatedSwitcher(
              duration: kThemeAnimationDuration,
              child: notice == null
                  ? const SizedBox.shrink()
                  : TopNoticeBanner(
                      key: ObjectKey(notice),
                      text: notice.text,
                      actionLabel: AppLocalizations.of(context).undoAction,
                      onUndo: notice.refs.isEmpty
                          ? null
                          : () => _undo(notice.refs),
                      onDismissed: _dismissNotice,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScaffold(ReanimationsfallSnapshot snapshot) {
    return PageScaffold(
      maxWidth: PageLayout.maxContentWidth,
      endDrawer: AppDrawer(routes: widget.routes),
      header: (context, layout) => _ReanimationsfallHeader(
        snapshot: snapshot,
        layout: layout,
        onBack: _requestLeave,
      ),
      content: (context, layout) {
        final reanimationsdauerPanel = _ReanimationsdauerPanel(
          snapshot: snapshot,
          layout: layout,
        );
        final timer = _PhaseTimerPanel(
          snapshot: snapshot,
          layout: layout,
          onEnterAnalysephase: _enterAnalysephase,
          onRecordRhythmusanalyse: _recordRhythmusanalyse,
          onRecordRosc: _recordRosc,
          onRecordUnklar: _recordUnklar,
        );

        final adrenalinPanel = AdrenalinPanel(
          snapshot: snapshot,
          layout: layout,
          onRecordAdrenalin: _recordAdrenalin,
        );
        final amiodaronPanel = AmiodaronPanel(
          snapshot: snapshot,
          layout: layout,
          onRecordAmiodaron: _recordAmiodaron,
        );
        // No medication is given during ROSC, so the cards are hidden.
        final showsMedikamente = !snapshot.istRosc;

        if (layout.placesMedicationBeside) {
          final phaseColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              reanimationsdauerPanel,
              SizedBox(height: layout.contentGap),
              Expanded(child: timer),
            ],
          );
          if (!showsMedikamente) return phaseColumn;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: PageLayout.phaseColumnFlex, child: phaseColumn),
              SizedBox(width: layout.panelGap),
              Expanded(
                flex: PageLayout.medicationColumnFlex,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    adrenalinPanel,
                    SizedBox(height: layout.panelGap),
                    amiodaronPanel,
                  ],
                ),
              ),
            ],
          );
        }

        final main = layout.isLandscape
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: PageLayout.elapsedPanelFlex,
                    child: reanimationsdauerPanel,
                  ),
                  SizedBox(width: layout.panelGap),
                  Expanded(flex: PageLayout.timerPanelFlex, child: timer),
                ],
              )
            : Column(
                children: [
                  reanimationsdauerPanel,
                  SizedBox(height: layout.panelGap),
                  Expanded(child: timer),
                ],
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: main),
            if (showsMedikamente) ...[
              SizedBox(height: layout.contentGap),
              adrenalinPanel,
              SizedBox(height: layout.contentGap),
              amiodaronPanel,
            ],
          ],
        );
      },
      footer: (context, layout) {
        final recordVorbehandlung = snapshot.zeigeVorbehandlungErfassen
            ? () => unawaited(openVorbehandlung())
            : null;
        return snapshot.istRosc
            ? _RoscActionBar(
                layout: layout,
                onResumeResuscitation: _resumeResuscitation,
                onEndCase: _endReanimationsfall,
                onOpenActions: _openActions,
                onRecordVorbehandlung: recordVorbehandlung,
                onAdvanceDemoTime: snapshot.demoMode ? _advanceDemoTime : null,
              )
            : PhaseActionBar(
                layout: layout,
                onOpenActions: _openActions,
                onRecordVorbehandlung: recordVorbehandlung,
                onAdvanceDemoTime: snapshot.demoMode ? _advanceDemoTime : null,
              );
      },
    );
  }
}

class _ReanimationsfallHeader extends StatelessWidget {
  const _ReanimationsfallHeader({
    required this.snapshot,
    required this.layout,
    required this.onBack,
  });

  final ReanimationsfallSnapshot snapshot;
  final PageLayout layout;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BackButton(onPressed: onBack),
        const Spacer(),
        const SizedBox(width: PageLayout.space12),
        SchockCountChip(count: snapshot.schockAnzahl, layout: layout),
        const SizedBox(width: PageLayout.space8),
        const AppMenuButton(),
      ],
    );
  }
}

class _ReanimationsdauerPanel extends StatelessWidget {
  const _ReanimationsdauerPanel({required this.snapshot, required this.layout});

  final ReanimationsfallSnapshot snapshot;
  final PageLayout layout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    // Beside the medication column, one line leaves the height to the phase.
    if (layout.placesMedicationBeside) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              l10n.elapsedTimeLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: PageLayout.space8),
            Text(
              formatReanimationsdauer(snapshot.reanimationsdauer),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: PageLayout.space12),
            Text(
              l10n.startzeitValue(formatWallTime(snapshot.startzeit)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.elapsedTimeLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              formatReanimationsdauer(snapshot.reanimationsdauer),
              style: theme.textTheme.displayMedium?.copyWith(
                fontSize: layout.elapsedTimerFontSize,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: PageLayout.space4),
            Text(
              l10n.startzeitValue(formatWallTime(snapshot.startzeit)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhaseTimerPanel extends StatelessWidget {
  const _PhaseTimerPanel({
    required this.snapshot,
    required this.layout,
    required this.onEnterAnalysephase,
    required this.onRecordRhythmusanalyse,
    required this.onRecordRosc,
    required this.onRecordUnklar,
  });

  final ReanimationsfallSnapshot snapshot;
  final PageLayout layout;
  final VoidCallback onEnterAnalysephase;
  final ValueChanged<RhythmusanalyseKategorie> onRecordRhythmusanalyse;
  final VoidCallback onRecordRosc;
  final VoidCallback onRecordUnklar;

  @override
  Widget build(BuildContext context) {
    if (snapshot.istRosc) {
      return _RoscPanel(snapshot: snapshot, layout: layout);
    }

    return switch (snapshot.phase) {
      Reanimationsphase.druckphase => _DruckphaseTimerPanel(
        snapshot: snapshot,
        layout: layout,
        onEnterAnalysephase: onEnterAnalysephase,
      ),
      Reanimationsphase.analysephase => _AnalysephaseTimerPanel(
        snapshot: snapshot,
        layout: layout,
        onRecordRhythmusanalyse: onRecordRhythmusanalyse,
        onRecordRosc: onRecordRosc,
        onRecordUnklar: onRecordUnklar,
      ),
    };
  }
}

class _RoscPanel extends StatelessWidget {
  const _RoscPanel({required this.snapshot, required this.layout});

  final ReanimationsfallSnapshot snapshot;
  final PageLayout layout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return _PhasePanel(
      tone: PanelTone.neutral,
      layout: layout,
      snapshot: snapshot,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.favorite,
                  size: PageLayout.iconLarge,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: PageLayout.space8),
                Text(
                  l10n.rhythmusanalyseRosc,
                  style:
                      (layout.isCompact
                              ? theme.textTheme.headlineMedium
                              : theme.textTheme.displaySmall)
                          ?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                ),
              ],
            ),
          ),
          const SizedBox(height: PageLayout.space8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.roscDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoscActionBar extends StatelessWidget {
  const _RoscActionBar({
    required this.layout,
    required this.onResumeResuscitation,
    required this.onEndCase,
    required this.onOpenActions,
    this.onRecordVorbehandlung,
    this.onAdvanceDemoTime,
  });

  final PageLayout layout;
  final VoidCallback onResumeResuscitation;
  final VoidCallback onEndCase;
  final VoidCallback onOpenActions;
  final VoidCallback? onRecordVorbehandlung;
  final VoidCallback? onAdvanceDemoTime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resume = PhaseActionButton(
      layout: layout,
      label: l10n.resumeResuscitationButton,
      icon: Icons.replay,
      onPressed: onResumeResuscitation,
    );
    final end = PhaseActionButton(
      layout: layout,
      label: l10n.endCaseButton,
      icon: Icons.stop_circle_outlined,
      onPressed: onEndCase,
      emphasis: PhaseActionEmphasis.outlined,
    );
    final advanceDemoTime = onAdvanceDemoTime;
    final recordVorbehandlung = onRecordVorbehandlung;

    return PhaseActionRow(
      layout: layout,
      buttons: [
        resume,
        end,
        if (advanceDemoTime != null)
          DemoAdvanceButton(layout: layout, onPressed: advanceDemoTime),
        if (recordVorbehandlung != null)
          VorbehandlungButton(layout: layout, onPressed: recordVorbehandlung),
      ],
      actionsButton: ActionsButton(layout: layout, onPressed: onOpenActions),
    );
  }
}

/// How strongly a phase panel signals: neutral, due now, or overdue.
class _PhasePanel extends StatelessWidget {
  const _PhasePanel({
    required this.tone,
    required this.snapshot,
    required this.layout,
    required this.child,
  });

  final PanelTone tone;
  final ReanimationsfallSnapshot snapshot;
  final PageLayout layout;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = tone.colors(context);

    return Container(
      padding: layout.phasePanelPadding,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(layout.phasePanelRadius),
        border: Border.all(
          color: colors.border,
          width: tone.isEmphasized
              ? layout.alertBorderWidth
              : layout.panelBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PhaseStrip(snapshot: snapshot),
          SizedBox(height: layout.phaseStripGap),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _DruckphaseTimerPanel extends StatelessWidget {
  const _DruckphaseTimerPanel({
    required this.snapshot,
    required this.layout,
    required this.onEnterAnalysephase,
  });

  final ReanimationsfallSnapshot snapshot;
  final PageLayout layout;
  final VoidCallback onEnterAnalysephase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDue = snapshot.isRhythmusanalyseDue;
    final foreground = isDue
        ? DueColors.of(context).onDueContainer
        : theme.colorScheme.onSurface;
    final label = isDue ? l10n.analysisDue : l10n.nextAnalysisLabel;
    final timerText = isDue
        ? l10n.overdueTimer(formatElapsed(snapshot.rhythmusanalyseOverdue))
        : formatCountdown(snapshot.compressionRemaining);
    final action = PhaseActionButton(
      layout: layout,
      label: l10n.analyseButton,
      icon: Icons.monitor_heart_outlined,
      onPressed: onEnterAnalysephase,
      emphasis: isDue
          ? PhaseActionEmphasis.filled
          : PhaseActionEmphasis.outlined,
    );

    if (layout.isCompact) {
      return _PhasePanel(
        tone: isDue ? PanelTone.due : PanelTone.neutral,
        layout: layout,
        snapshot: snapshot,
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isDue) ...[
                          Icon(Icons.priority_high_rounded, color: foreground),
                          const SizedBox(width: PageLayout.space4),
                        ],
                        Text(
                          label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: foreground,
                            fontWeight: isDue
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PageLayout.space2),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        timerText,
                        style: TextStyle(
                          fontSize: layout.druckphaseTimerFontSize,
                          height: PageLayout.timerLineHeight,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: foreground,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: layout.sectionGap),
            Expanded(flex: 4, child: action),
          ],
        ),
      );
    }

    return _PhasePanel(
      tone: isDue ? PanelTone.due : PanelTone.neutral,
      layout: layout,
      snapshot: snapshot,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isDue) ...[
                  Icon(Icons.priority_high_rounded, color: foreground),
                  const SizedBox(width: PageLayout.space4),
                ],
                Text(
                  label,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: foreground,
                    fontWeight: isDue ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: PageLayout.space4),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                timerText,
                style: TextStyle(
                  fontSize: layout.druckphaseTimerFontSize,
                  height: PageLayout.timerLineHeight,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: foreground,
                ),
              ),
            ),
          ),
          SizedBox(height: layout.sectionGap),
          action,
        ],
      ),
    );
  }
}

class _AnalysephaseTimerPanel extends StatelessWidget {
  const _AnalysephaseTimerPanel({
    required this.snapshot,
    required this.layout,
    required this.onRecordRhythmusanalyse,
    required this.onRecordRosc,
    required this.onRecordUnklar,
  });

  final ReanimationsfallSnapshot snapshot;
  final PageLayout layout;
  final ValueChanged<RhythmusanalyseKategorie> onRecordRhythmusanalyse;
  final VoidCallback onRecordRosc;
  final VoidCallback onRecordUnklar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isOverdue = snapshot.isPauseOverdue;
    final foreground = isOverdue
        ? theme.colorScheme.onErrorContainer
        : theme.colorScheme.onSurface;
    final choices = <Widget>[
      _RhythmusanalyseChoiceButton(
        layout: layout,
        icon: Icons.bolt,
        label: l10n.rhythmusanalyseSchockbar,
        onPressed: () =>
            onRecordRhythmusanalyse(RhythmusanalyseKategorie.schockbar),
      ),
      _RhythmusanalyseChoiceButton(
        layout: layout,
        icon: Icons.flash_off,
        label: l10n.rhythmusanalyseNichtSchockbar,
        onPressed: () =>
            onRecordRhythmusanalyse(RhythmusanalyseKategorie.nichtSchockbar),
      ),
      _RhythmusanalyseChoiceButton(
        layout: layout,
        icon: Icons.favorite,
        label: l10n.rhythmusanalyseRosc,
        onPressed: onRecordRosc,
        emphasis: PhaseActionEmphasis.outlined,
      ),
      _RhythmusanalyseChoiceButton(
        layout: layout,
        icon: Icons.question_mark,
        label: l10n.rhythmusanalyseUnklar,
        onPressed: onRecordUnklar,
        emphasis: PhaseActionEmphasis.outlined,
      ),
    ];

    return _PhasePanel(
      tone: isOverdue ? PanelTone.overdue : PanelTone.neutral,
      layout: layout,
      snapshot: snapshot,
      child: layout.isCompact
          ? _buildCompactContent(
              l10n: l10n,
              theme: theme,
              isOverdue: isOverdue,
              foreground: foreground,
              choices: choices,
            )
          : _buildRegularContent(
              l10n: l10n,
              theme: theme,
              isOverdue: isOverdue,
              foreground: foreground,
              choices: choices,
            ),
    );
  }

  Widget _buildRegularContent({
    required AppLocalizations l10n,
    required ThemeData theme,
    required bool isOverdue,
    required Color foreground,
    required List<Widget> choices,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n.pauseLabel,
          style: theme.textTheme.titleMedium?.copyWith(
            color: isOverdue ? foreground : theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: PageLayout.space4),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _timerText(theme, isOverdue, foreground),
          ),
        ),
        if (isOverdue) ...[
          const SizedBox(height: PageLayout.space8),
          _overdueHint(l10n, theme, foreground),
        ],
        const SizedBox(height: PageLayout.space6),
        _choiceGrid(choices),
      ],
    );
  }

  Widget _choiceGrid(List<Widget> choices) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: choices[0]),
            SizedBox(width: layout.actionWrapSpacing),
            Expanded(child: choices[1]),
          ],
        ),
        SizedBox(height: layout.actionWrapRunSpacing),
        Row(
          children: [
            Expanded(child: choices[2]),
            SizedBox(width: layout.actionWrapSpacing),
            Expanded(child: choices[3]),
          ],
        ),
      ],
    );
  }

  Widget _buildCompactContent({
    required AppLocalizations l10n,
    required ThemeData theme,
    required bool isOverdue,
    required Color foreground,
    required List<Widget> choices,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isOverdue)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _pauseOverdueHint(l10n, snapshot.leitlinienprofil),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              else
                Text(
                  l10n.pauseLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const SizedBox(width: PageLayout.space8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _timerText(theme, isOverdue, foreground),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PageLayout.space4),
        Row(
          children: [
            for (var i = 0; i < choices.length; i++) ...[
              if (i > 0) SizedBox(width: layout.rhythmusanalyseChoiceSpacing),
              Expanded(child: choices[i]),
            ],
          ],
        ),
      ],
    );
  }

  Widget _timerText(ThemeData theme, bool isOverdue, Color foreground) {
    return Text(
      formatElapsed(snapshot.pauseDuration),
      style: TextStyle(
        fontSize: layout.analysephaseTimerFontSize,
        height: PageLayout.timerLineHeight,
        fontWeight: isOverdue ? FontWeight.w700 : FontWeight.w500,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: isOverdue ? foreground : theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _overdueHint(
    AppLocalizations l10n,
    ThemeData theme,
    Color foreground,
  ) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded, color: foreground),
          const SizedBox(width: PageLayout.space6),
          Text(
            _pauseOverdueHint(l10n, snapshot.leitlinienprofil),
            style: theme.textTheme.titleMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RhythmusanalyseChoiceButton extends StatelessWidget {
  const _RhythmusanalyseChoiceButton({
    required this.layout,
    required this.label,
    required this.onPressed,
    this.icon,
    this.emphasis = PhaseActionEmphasis.filled,
  });

  final PageLayout layout;
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final PhaseActionEmphasis emphasis;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final minimumSize = Size(PageLayout.space0, layout.actionHeight);
    final padding = layout.rhythmusanalyseChoicePadding;
    final textStyle = layout.isCompact
        ? theme.textTheme.labelMedium
        : theme.textTheme.titleSmall;

    return switch (emphasis) {
      PhaseActionEmphasis.filled => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: minimumSize,
          padding: padding,
          textStyle: textStyle,
        ),
        child: _content(),
      ),
      PhaseActionEmphasis.outlined => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: minimumSize,
          padding: padding,
          textStyle: textStyle,
        ),
        child: _content(),
      ),
    };
  }

  Widget _content() {
    final icon = this.icon;
    if (icon == null || layout.isCompact) {
      return WrappingButtonLabel(label);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: PageLayout.iconSmall),
        const SizedBox(width: PageLayout.space8),
        Flexible(child: WrappingButtonLabel(label)),
      ],
    );
  }
}

String _pauseOverdueHint(AppLocalizations l10n, Leitlinienprofil profil) {
  final seconds = profil.pauseTarget.inSeconds;
  return switch (profil) {
    Leitlinienprofil.erc2025 => l10n.pauseOverdueErc(seconds),
    Leitlinienprofil.aha2025 => l10n.pauseOverdueAha(seconds),
  };
}
