import 'package:flutter/material.dart';

import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';
import 'package:high_performance_cpr/features/installation/presentation/install_dialogs.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/layout/page_layout.dart';
import 'package:high_performance_cpr/ui/wrapping_button_label.dart';

/// How the tutorial was left.
enum TutorialOutcome { closed, startDemo }

/// Opens the tutorial and resolves how it was left.
Future<TutorialOutcome> showTutorial(
  BuildContext context, {
  required bool canStartDemo,
  required AppInstaller appInstaller,
}) async {
  final outcome = await Navigator.of(context).push<TutorialOutcome>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          TutorialPage(canStartDemo: canStartDemo, appInstaller: appInstaller),
    ),
  );
  return outcome ?? TutorialOutcome.closed;
}

/// A short swipeable introduction to the app.
class TutorialPage extends StatefulWidget {
  const TutorialPage({
    super.key,
    required this.canStartDemo,
    required this.appInstaller,
  });

  /// Whether the last page offers to start a Reanimationsfall in Demo-Modus.
  /// It is false while another Reanimationsfall is active.
  final bool canStartDemo;

  /// Decides whether the install page is part of the tutorial.
  final AppInstaller appInstaller;

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  final PageController _controller = PageController();
  int _page = 0;

  /// Fixed when the tutorial opens, so pages do not shift under the reader.
  late final bool _offersInstall =
      widget.appInstaller.action != InstallAction.none;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close([TutorialOutcome outcome = TutorialOutcome.closed]) {
    Navigator.of(context).pop(outcome);
  }

  void _next() {
    _controller.nextPage(
      duration: PageLayout.tutorialPageDuration,
      curve: Curves.easeOutCubic,
    );
  }

  List<_Slide> _slides(AppLocalizations l10n) => [
    _Slide(
      Icons.favorite_outline,
      l10n.tutorialWelcomeTitle,
      l10n.tutorialWelcomeBody,
    ),
    _Slide(
      Icons.play_circle_outline,
      l10n.tutorialStartTitle,
      l10n.tutorialStartBody,
    ),
    _Slide(
      Icons.history,
      l10n.tutorialVorbehandlungTitle,
      l10n.tutorialVorbehandlungBody,
    ),
    _Slide(
      Icons.timer_outlined,
      l10n.tutorialDruckphaseTitle,
      l10n.tutorialDruckphaseBody,
    ),
    _Slide(
      Icons.medication_outlined,
      l10n.tutorialMedikamenteTitle,
      l10n.tutorialMedikamenteBody,
    ),
    _Slide(
      Icons.edit_note,
      l10n.tutorialAktionenTitle,
      l10n.tutorialAktionenBody,
    ),
    _Slide(Icons.flag_outlined, l10n.tutorialEndTitle, l10n.tutorialEndBody),
    if (_offersInstall) _installSlide(l10n),
    _Slide(
      Icons.science_outlined,
      l10n.tutorialDemoTitle,
      widget.canStartDemo
          ? l10n.tutorialDemoBody
          : l10n.tutorialDemoActiveCaseBody,
    ),
  ];

  /// The install button is left out while a Reanimationsfall is active, like
  /// the Demo-Fall button.
  _Slide _installSlide(AppLocalizations l10n) => _Slide(
    Icons.install_mobile_outlined,
    l10n.tutorialInstallTitle,
    widget.canStartDemo
        ? l10n.tutorialInstallBody
        : l10n.tutorialInstallActiveCaseBody,
    action: widget.canStartDemo ? _installButton : null,
  );

  Widget _installButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.appInstaller,
      builder: (context, _) {
        if (widget.appInstaller.action == InstallAction.none) {
          return const SizedBox.shrink();
        }
        return FilledButton.tonalIcon(
          onPressed: () => runInstall(context, widget.appInstaller),
          icon: const Icon(Icons.install_mobile_outlined),
          label: Text(l10n.installButton),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slides = _slides(l10n);
    final isLast = _page == slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = PageLayout.from(constraints);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: PageLayout.activeCaseMaxWidth,
                ),
                child: Padding(
                  padding: layout.pagePadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.tutorialTitle,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    letterSpacing:
                                        PageLayout.appTitleLetterSpacing,
                                  ),
                            ),
                          ),
                          Visibility(
                            visible: !isLast,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: TextButton(
                              onPressed: _close,
                              child: Text(l10n.tutorialSkip),
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: PageView(
                          controller: _controller,
                          onPageChanged: (page) => setState(() => _page = page),
                          children: [
                            for (final slide in slides)
                              _TutorialSlide(slide: slide, layout: layout),
                          ],
                        ),
                      ),
                      SizedBox(height: layout.sectionGap),
                      _PageDots(count: slides.length, current: _page),
                      SizedBox(height: layout.sectionGap),
                      ..._actions(context, l10n, layout, isLast),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _actions(
    BuildContext context,
    AppLocalizations l10n,
    PageLayout layout,
    bool isLast,
  ) {
    final buttonStyle = FilledButton.styleFrom(
      minimumSize: Size.fromHeight(layout.actionHeight),
      textStyle: Theme.of(context).textTheme.titleMedium,
    );

    if (!isLast) {
      return [
        FilledButton(
          onPressed: _next,
          style: buttonStyle,
          child: Text(l10n.tutorialNext),
        ),
      ];
    }

    if (!widget.canStartDemo) {
      return [
        FilledButton(
          onPressed: _close,
          style: buttonStyle,
          child: Text(l10n.tutorialDone),
        ),
      ];
    }

    return [
      FilledButton.icon(
        onPressed: () => _close(TutorialOutcome.startDemo),
        style: buttonStyle,
        icon: const Icon(Icons.play_arrow),
        label: WrappingButtonLabel(l10n.tutorialStartDemoButton),
      ),
      SizedBox(height: layout.compactActionGap),
      TextButton(
        onPressed: _close,
        style: TextButton.styleFrom(
          minimumSize: Size.fromHeight(layout.touchTarget),
        ),
        child: Text(l10n.tutorialLater),
      ),
    ];
  }
}

class _Slide {
  const _Slide(this.icon, this.title, this.body, {this.action});

  final IconData icon;
  final String title;
  final String body;

  /// An optional button below the text.
  final WidgetBuilder? action;
}

class _TutorialSlide extends StatelessWidget {
  const _TutorialSlide({required this.slide, required this.layout});

  final _Slide slide;
  final PageLayout layout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (layout.showsTutorialIcon) ...[
              Icon(
                slide.icon,
                size: PageLayout.tutorialIconSize,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: PageLayout.space24),
            ],
            Text(
              slide.title,
              textAlign: TextAlign.center,
              style:
                  (layout.isCompact
                          ? theme.textTheme.titleLarge
                          : theme.textTheme.headlineSmall)
                      ?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: layout.hintGap),
            Text(
              slide.body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (slide.action case final action?) ...[
              SizedBox(height: layout.sectionGap),
              action(context),
            ],
          ],
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Semantics(
      label: l10n.tutorialPageIndicator(current + 1, count),
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: PageLayout.tutorialPageDuration,
                margin: const EdgeInsets.symmetric(
                  horizontal: PageLayout.space4,
                ),
                width: i == current
                    ? PageLayout.tutorialActiveDotWidth
                    : PageLayout.tutorialDotSize,
                height: PageLayout.tutorialDotSize,
                decoration: BoxDecoration(
                  color: i == current ? colors.primary : colors.outlineVariant,
                  borderRadius: BorderRadius.circular(
                    PageLayout.tutorialDotSize,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
