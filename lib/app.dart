import 'package:flutter/material.dart';

import 'package:high_performance_cpr/core/clock.dart';
import 'package:high_performance_cpr/core/vibrator.dart';
import 'package:high_performance_cpr/core/vibrator_factory.dart';
import 'package:high_performance_cpr/core/wake_lock.dart';
import 'package:high_performance_cpr/features/installation/data/app_installer_factory.dart';
import 'package:high_performance_cpr/features/installation/domain/app_installer.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_session.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_store.dart';
import 'package:high_performance_cpr/features/reanimationsfall/presentation/start_page.dart';
import 'package:high_performance_cpr/features/settings/data/disclaimer_store.dart';
import 'package:high_performance_cpr/features/settings/domain/app_settings.dart';
import 'package:high_performance_cpr/features/tutorial/data/tutorial_store.dart';
import 'package:high_performance_cpr/features/tutorial/presentation/demo_start_request.dart';
import 'package:high_performance_cpr/features/update/data/app_updater_factory.dart';
import 'package:high_performance_cpr/features/update/domain/app_updater.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/navigation/app_routes.dart';
import 'package:high_performance_cpr/ui/theme/app_font.dart';
import 'package:high_performance_cpr/ui/theme/due_colors.dart';

class HpCprApp extends StatefulWidget {
  const HpCprApp({
    super.key,
    this.clock,
    this.settings,
    this.wakeLock,
    this.vibrator,
    this.store,
    this.disclaimerStore,
    this.tutorialStore,
    this.appInstaller,
    this.appUpdater,
    this.showFirstStartDialogs = true,
  });

  /// Injectable for tests; defaults to the monotonic system clock.
  final AppClock? clock;

  /// Injectable for tests; defaults to app-wide settings.
  final AppSettings? settings;

  /// Injectable for tests; defaults to the platform wake lock.
  final WakeLock? wakeLock;

  /// Injectable for tests; defaults to the platform vibrator.
  final Vibrator? vibrator;

  /// Injectable for tests; defaults to the local preferences store.
  final ReanimationsfallStore? store;

  /// Injectable for tests; defaults to the local preferences store.
  final DisclaimerStore? disclaimerStore;
  final TutorialStore? tutorialStore;

  /// Injectable for tests; defaults to the browser install prompt on the web.
  final AppInstaller? appInstaller;

  /// Injectable for tests; defaults to the service worker update on the web.
  final AppUpdater? appUpdater;

  /// Whether the Rechtlicher Hinweis and the Anleitung open automatically on
  /// the first start. `main` turns this off in debug builds.
  final bool showFirstStartDialogs;

  @override
  State<HpCprApp> createState() => _HpCprAppState();
}

class _HpCprAppState extends State<HpCprApp> {
  late final AppClock _clock = widget.clock ?? SystemClock();
  late final WakeLock _wakeLock =
      widget.wakeLock ?? const WakelockPlusWakeLock();
  late final Vibrator _vibrator = widget.vibrator ?? createVibrator();
  late final AppSettings _settings = widget.settings ?? AppSettings();
  late final bool _ownsSettings = widget.settings == null;
  late final ReanimationsfallStore _store =
      widget.store ?? const SharedPreferencesReanimationsfallStore();
  late final DisclaimerStore _disclaimerStore =
      widget.disclaimerStore ?? const SharedPreferencesDisclaimerStore();
  late final TutorialStore _tutorialStore =
      widget.tutorialStore ?? const SharedPreferencesTutorialStore();
  late final AppInstaller _appInstaller =
      widget.appInstaller ?? createAppInstaller();
  late final bool _ownsAppInstaller = widget.appInstaller == null;
  late final AppUpdater _appUpdater = widget.appUpdater ?? createAppUpdater();
  late final bool _ownsAppUpdater = widget.appUpdater == null;
  final DemoStartRequest _demoStartRequest = DemoStartRequest();
  late final ReanimationsfallSession _session = ReanimationsfallSession(
    store: _store,
    clock: _clock,
  );
  late final AppRoutes _routes = AppRoutes(
    settings: _settings,
    clock: _clock,
    vibrator: _vibrator,
    session: _session,
    tutorialStore: _tutorialStore,
    demoStartRequest: _demoStartRequest,
    appInstaller: _appInstaller,
  );

  @override
  void dispose() {
    if (_ownsSettings) _settings.dispose();
    _demoStartRequest.dispose();
    if (_ownsAppInstaller) _appInstaller.dispose();
    if (_ownsAppUpdater) _appUpdater.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const inputDecorationTheme = InputDecorationTheme(
      border: OutlineInputBorder(),
    );
    // A calm blue keeps primary emphasis apart from the error red, which is
    // reserved for overdue states. "Due" uses [DueColors] (amber).
    const seedColor = Color(0xFF1565C0);

    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appLongTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
        extensions: const [DueColors.light],
        useMaterial3: true,
        fontFamily: appFontFamily,
        inputDecorationTheme: inputDecorationTheme,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
        extensions: const [DueColors.dark],
        useMaterial3: true,
        fontFamily: appFontFamily,
        inputDecorationTheme: inputDecorationTheme,
      ),
      locale: const Locale('de'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: StartPage(
        clock: _clock,
        routes: _routes,
        wakeLock: _wakeLock,
        vibrator: _vibrator,
        session: _session,
        disclaimerStore: _disclaimerStore,
        appUpdater: _appUpdater,
        showFirstStartDialogs: widget.showFirstStartDialogs,
      ),
    );
  }
}
