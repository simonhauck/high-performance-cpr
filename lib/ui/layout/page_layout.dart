import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The device class used for page layout decisions.
///
/// Phones are classified by their shortest side so that rotating a phone does
/// not turn it into a tablet. Tablets and desktops are classified by width,
/// because that is what changes the amount of horizontal room.
enum WindowSizeClass { smallPhone, largePhone, tablet, desktop }

/// The layout decisions and shared design tokens for the app.
///
/// Orientation, device class, and compact height are separate axes:
/// a tablet can be landscape, and a phone can be short. Compact remains a
/// height heuristic for short viewports, not a phone/tablet device class.
///
/// Spacing, radii, icon sizes, touch targets, and the timer-page font sizes
/// live here. Feature widgets must not introduce their own pixel offsets or
/// breakpoint checks; use the shared tokens or a semantic getter.
@immutable
class PageLayout {
  const PageLayout._({
    required this.windowSize,
    required this.isLandscape,
    required this.isCompact,
  });

  factory PageLayout.from(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final shortestSide = math.min(width, height);
    final windowSize = switch (shortestSide) {
      < smallPhoneMaxWidth => WindowSizeClass.smallPhone,
      < largePhoneMaxWidth => WindowSizeClass.largePhone,
      _ when width >= desktopMinWidth => WindowSizeClass.desktop,
      _ => WindowSizeClass.tablet,
    };

    return PageLayout._(
      windowSize: windowSize,
      isLandscape: width > height,
      isCompact: height < compactHeight,
    );
  }

  /// The maximum width of a small phone in portrait.
  static const double smallPhoneMaxWidth = 390;

  /// The maximum width of a large phone in portrait.
  static const double largePhoneMaxWidth = 600;

  /// The width from which the desktop layout is used.
  static const double desktopMinWidth = 1200;

  /// The viewport height below which the compact density is used.
  static const double compactHeight = 400;

  /// The phase timer size on phones.
  static const double phonePhaseTimerFontSize = 64;

  /// The Reanimationsdauer size on phones.
  static const double phoneElapsedTimerFontSize = 38;

  /// The Reanimationsdauer size on tablets and desktops.
  static const double wideElapsedTimerFontSize = 45;

  /// The Druckphase timer size on tablets and desktops.
  static const double wideDruckphaseTimerFontSize = 150;

  /// The Analysephase timer size on tablets and desktops.
  static const double wideAnalysephaseTimerFontSize = 84;

  /// The shared maximum content width for the timer pages.
  static const double maxContentWidth = 1200;

  // Spacing scale. These are the only spacing values used by layout code.
  static const double space0 = 0;
  static const double space2 = 2;
  static const double space4 = 4;
  static const double space6 = 6;
  static const double space8 = 8;
  static const double space10 = 10;
  static const double space12 = 12;
  static const double space14 = 14;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space40 = 40;

  // Corner radii.
  static const double radius2 = 2;
  static const double radius4 = 4;
  static const double radius16 = 16;
  static const double radius28 = 28;

  // Icon and control sizes.
  static const double iconSmall = 18;
  static const double iconLarge = 36;
  static const double brandIconSize = 40;
  static const double brandIconRadius = 9;
  static const double brandIconSizeSmall = 28;
  static const double brandIconRadiusSmall = 6;
  static const double activeCaseMaxWidth = 520;
  static const double dividerHeight = 1;
  static const double timelineTimeWidth = 64;
  static const double dialogActionWidth = 200;
  static const double dialogActionHeight = 56;
  static const double dialogOptionHeight = 52;
  static const double settingsContentWidth = 720;
  static const EdgeInsets contentPagePadding = EdgeInsets.fromLTRB(
    space20,
    space16,
    space20,
    space24,
  );
  static const double touchTargetSize = 48;

  // The tutorial.
  static const double tutorialIconSize = 72;
  static const double tutorialDotSize = 8;
  static const double tutorialActiveDotWidth = 24;
  static const Duration tutorialPageDuration = Duration(milliseconds: 300);

  // The Adrenalin Zeitfenster bar.
  static const double barHeight = 8;
  static const double barTickWidth = 2;
  static const double barMarkerWidth = 4;
  static const double barOverhang = 2;

  // Timer typography.
  static const double appTitleLetterSpacing = 1.2;
  static const double timerLineHeight = 1;

  // The landscape split between the elapsed panel and the timer panel.
  static const int elapsedPanelFlex = 4;
  static const int timerPanelFlex = 6;

  // The landscape phone split between the phase and the medication column.
  static const int phaseColumnFlex = 3;
  static const int medicationColumnFlex = 2;

  /// The largest share of a medication title row the "Gabe erfassen" button
  /// takes before its label scales down.
  static const double medicationActionMaxWidthFactor = 0.45;

  final WindowSizeClass windowSize;
  final bool isLandscape;
  final bool isCompact;

  bool get isSmallPhone => windowSize == WindowSizeClass.smallPhone;

  bool get isLargePhone => windowSize == WindowSizeClass.largePhone;

  bool get isPhone => isSmallPhone || isLargePhone;

  /// Whether phase action buttons use the dense, icon-less style that lets
  /// several of them share one row: on phones and height-limited layouts.
  bool get usesDensePhaseActions => isCompact || isPhone;

  bool get isTablet => windowSize == WindowSizeClass.tablet;

  bool get isDesktop => windowSize == WindowSizeClass.desktop;

  /// The Druckphase timer is smaller on phones and uses the full size only
  /// when there is enough horizontal room.
  double get druckphaseTimerFontSize =>
      isPhone ? phonePhaseTimerFontSize : wideDruckphaseTimerFontSize;

  /// The Analysephase timer follows the Druckphase timer on phones.
  double get analysephaseTimerFontSize =>
      isPhone ? phonePhaseTimerFontSize : wideAnalysephaseTimerFontSize;

  /// The elapsed Reanimationsdauer is secondary to the phase timer.
  double get elapsedTimerFontSize =>
      isPhone ? phoneElapsedTimerFontSize : wideElapsedTimerFontSize;

  /// Whether the medication cards put the "Gabe erfassen" button into the
  /// title row on portrait phones.
  bool get stacksMedicationPanel => isPhone && !isLandscape;

  /// Whether landscape phones show the medication cards in a column beside
  /// the Reanimationsdauer and the phase, which keeps the short viewport free
  /// for the phase timer.
  bool get placesMedicationBeside => isPhone && isLandscape;

  /// The start page app icon, smaller on small phones so the app name still
  /// wraps into two lines next to the chip and menu.
  double get brandIconExtent =>
      isSmallPhone ? brandIconSizeSmall : brandIconSize;

  /// Whether the start page app name uses the smaller title style, so it
  /// still wraps into two lines next to the chip and menu.
  bool get usesSmallBrandName => isSmallPhone;

  /// The corner radius of the start page app icon, about 22% of its size.
  double get brandIconCorner =>
      isSmallPhone ? brandIconRadiusSmall : brandIconRadius;

  /// Whether the header uses the compact Schock count chip.
  bool get usesCompactHeaderChip => isPhone;

  /// The padding inside the Schock count chip.
  EdgeInsets get schockChipPadding => EdgeInsets.symmetric(
    horizontal: usesCompactHeaderChip ? space8 : space10,
    vertical: usesCompactHeaderChip ? space2 : space4,
  );

  EdgeInsets get pagePadding => isCompact
      ? const EdgeInsets.fromLTRB(space16, space4, space16, space8)
      : const EdgeInsets.fromLTRB(space16, space8, space16, space16);

  double get sectionGap => isCompact || isPhone ? space8 : space12;

  /// The gap between the two main panels in landscape.
  double get panelGap => isCompact ? space12 : space16;

  /// Whether the tutorial slides show their large icon.
  bool get showsTutorialIcon => !isCompact;

  /// Whether settings descriptions fit alongside their control.
  bool get showSettingDescriptions => !isCompact;

  /// The density of the Demo-Modus toggle on the start screen.
  VisualDensity get demoModeToggleDensity =>
      isCompact ? VisualDensity.compact : VisualDensity.standard;

  EdgeInsets get cardPadding => EdgeInsets.all(isCompact ? space6 : space16);

  double get primaryActionHeight => isCompact ? 52 : 60;

  double get actionHeight => isCompact ? 48 : 54;

  double get secondaryActionHeight => isCompact ? 48 : 52;

  /// The height of the "Gabe erfassen" button on the medication cards. Both
  /// cards always show it, so it stays low to leave room for the phase panel.
  double get medicationActionHeight => 40;

  /// The gap between a card title and its subtitle.
  double get cardTitleGap => isCompact ? space2 : space4;

  /// The gap between a card subtitle and its controls.
  double get cardLabelGap => isCompact ? space2 : space8;

  /// The gap between a card's controls and its primary action.
  double get cardActionGap => isCompact ? space0 : space12;

  /// The gap between the main content and a full-width status strip.
  double get contentGap => isCompact
      ? space4
      : isPhone
      ? space8
      : space10;

  /// The gap between the phase strip and the timer content.
  double get phaseStripGap => isCompact
      ? space2
      : isPhone
      ? space4
      : space8;

  /// The gap after the Rhythmusanalyse result summary.
  double get resultSummaryGap => isCompact ? space2 : space10;

  /// The gap after the required-result hint.
  double get hintGap => isCompact ? space4 : space8;

  /// The horizontal gap between compact action buttons.
  double get compactActionGap => space8;

  /// The spacing between wrapped action buttons.
  double get actionWrapSpacing => space12;

  /// The run spacing between wrapped action buttons.
  double get actionWrapRunSpacing => space8;

  /// The minimum width of a phase action button.
  double get phaseActionMinWidth => isCompact ? 0 : 180;

  /// The most lines a button label wraps onto before it scales down.
  static const int buttonLabelMaxLines = 2;

  /// The horizontal padding of a dense phase action button.
  static const EdgeInsets densePhaseActionPadding = EdgeInsets.symmetric(
    horizontal: space14,
  );

  /// The horizontal padding of a compact phase action button.
  EdgeInsets? get phaseActionPadding =>
      isCompact ? densePhaseActionPadding : null;

  /// The horizontal padding of the secondary actions button.
  EdgeInsets get actionsButtonPadding =>
      EdgeInsets.symmetric(horizontal: isCompact ? space8 : space12);

  /// The horizontal padding of the inlined Rhythmusanalyse choices.
  EdgeInsets get rhythmusanalyseChoicePadding =>
      EdgeInsets.symmetric(horizontal: isCompact ? space4 : space12);

  /// The spacing between the inlined Rhythmusanalyse choices.
  double get rhythmusanalyseChoiceSpacing => space4;

  /// The padding inside a phase timer panel.
  EdgeInsets get phasePanelPadding => EdgeInsets.all(
    isCompact
        ? space4
        : isPhone
        ? space12
        : space20,
  );

  /// The padding inside the medication panels.
  EdgeInsets get medicationPanelPadding => EdgeInsets.symmetric(
    horizontal: isCompact ? space10 : space14,
    vertical: isCompact ? space0 : space6,
  );

  /// The padding inside the rhythm-analysis result summary.
  EdgeInsets get resultSummaryPadding => EdgeInsets.symmetric(
    horizontal: isCompact ? space10 : space14,
    vertical: isCompact ? space0 : space10,
  );

  /// The minimum touch target for secondary actions.
  double get touchTarget => touchTargetSize;

  /// The corner radius for status and medication cards.
  double get cardRadius => radius16;

  /// The corner radius for a phase timer panel.
  double get phasePanelRadius => radius28;

  /// The border width of an alerting phase panel.
  double get alertBorderWidth => 3;

  /// The border width of a normal phase panel.
  double get panelBorderWidth => 1;

  /// The outline around a due or overdue medication card. It is painted
  /// outside the card so the card keeps its size when the state changes.
  double get medicationOutlineWidth => 2;

  /// The padding inside a filled status badge.
  EdgeInsets get statusBadgePadding => EdgeInsets.symmetric(
    horizontal: space6,
    vertical: isCompact ? space0 : space2,
  );

  /// The corner radius of a filled status badge.
  double get statusBadgeRadius => radius4;
}
