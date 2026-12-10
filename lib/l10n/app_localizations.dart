import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de')];

  /// Kurzname der App
  ///
  /// In de, this message translates to:
  /// **'HP-CPR'**
  String get appTitle;

  /// Ausgeschriebener Name der App für Browser-Tab und App-Umschalter
  ///
  /// In de, this message translates to:
  /// **'High-Performance CPR'**
  String get appLongTitle;

  /// Beschriftung des Leitlinien-Chips
  ///
  /// In de, this message translates to:
  /// **'Leitlinie'**
  String get guidelineLabel;

  /// Name des ERC-2025-Leitlinienprofils
  ///
  /// In de, this message translates to:
  /// **'ERC 2025'**
  String get guidelineErc2025;

  /// Name des AHA-2025-Leitlinienprofils
  ///
  /// In de, this message translates to:
  /// **'AHA 2025'**
  String get guidelineAha2025;

  /// Überschrift der Sofort-Start-Karte
  ///
  /// In de, this message translates to:
  /// **'Reanimation startet jetzt'**
  String get startNowTitle;

  /// Erklärung der Sofort-Start-Karte
  ///
  /// In de, this message translates to:
  /// **'Die erste Thoraxkompression ist die Startzeit.'**
  String get startNowDescription;

  /// Schaltfläche zum sofortigen Start
  ///
  /// In de, this message translates to:
  /// **'Jetzt starten'**
  String get startNowButton;

  /// Beschriftung des Minutenfelds
  ///
  /// In de, this message translates to:
  /// **'Minuten'**
  String get minutesLabel;

  /// Beschriftung des Sekundenfelds
  ///
  /// In de, this message translates to:
  /// **'Sekunden'**
  String get secondsLabel;

  /// Schaltfläche zum Abbrechen eines Dialogs
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancelButton;

  /// Fehlermeldung bei einem ungültigen Sekundenwert
  ///
  /// In de, this message translates to:
  /// **'Sekunden müssen zwischen 0 und 59 liegen.'**
  String get invalidSecondsMessage;

  /// Beschriftung der Anzeige der Fall-Dauer
  ///
  /// In de, this message translates to:
  /// **'Reanimationsdauer'**
  String get elapsedTimeLabel;

  /// Anzeige der Startzeit mit Uhrzeit
  ///
  /// In de, this message translates to:
  /// **'Startzeit {time} Uhr'**
  String startzeitValue(String time);

  /// Beschriftung des Demo-Modus-Schalters auf der Startseite
  ///
  /// In de, this message translates to:
  /// **'Demo-Modus'**
  String get demoModusToggleLabel;

  /// Erklärung des Demo-Modus-Schalters auf der Startseite
  ///
  /// In de, this message translates to:
  /// **'Zeit im Fall zum Testen vorspulen.'**
  String get demoModusToggleDescription;

  /// Kurzstatus für einen Reanimationsfall im Demo-Modus
  ///
  /// In de, this message translates to:
  /// **'Demo'**
  String get demoModusLabel;

  /// Tooltip für die Demo-Modus-Kennzeichnung
  ///
  /// In de, this message translates to:
  /// **'Demo-Modus: Die Zeit dieses Falls kann manuell vorgespult werden.'**
  String get demoModusTooltip;

  /// Schaltfläche zum Vorspulen der Fallzeit im Demo-Modus
  ///
  /// In de, this message translates to:
  /// **'+30 s'**
  String get demoModusAdvanceButton;

  /// Tooltip der Demo-Modus-Vorspulschaltfläche
  ///
  /// In de, this message translates to:
  /// **'30 Sekunden vorspulen'**
  String get demoModusAdvanceTooltip;

  /// Beschriftung des Kompressionstimers vor Ablauf
  ///
  /// In de, this message translates to:
  /// **'Nächste Analyse'**
  String get nextAnalysisLabel;

  /// Hinweis, dass die Rhythmusanalyse jetzt fällig ist
  ///
  /// In de, this message translates to:
  /// **'Analyse fällig'**
  String get analysisDue;

  /// Anzeige der überfälligen Zeit seit dem Analysezeitpunkt
  ///
  /// In de, this message translates to:
  /// **'+{time}'**
  String overdueTimer(String time);

  /// Schaltfläche zum Starten der Analysephase
  ///
  /// In de, this message translates to:
  /// **'Analyse starten'**
  String get analyseButton;

  /// Aktuelle Aufgabe in der Druckphase
  ///
  /// In de, this message translates to:
  /// **'Druckphase · Jetzt 2 Minuten komprimieren'**
  String get phaseStripDruckphase;

  /// Aktuelle Aufgabe, wenn die Rhythmusanalyse fällig ist
  ///
  /// In de, this message translates to:
  /// **'Druckphase · Analyse jetzt starten'**
  String get phaseStripDruckphaseDue;

  /// Aktuelle Aufgabe in der Analysephase
  ///
  /// In de, this message translates to:
  /// **'Analysephase · Jetzt Rhythmus prüfen'**
  String get phaseStripAnalysephase;

  /// Statuszeile im ROSC-Zustand
  ///
  /// In de, this message translates to:
  /// **'ROSC · Reanimation pausiert'**
  String get phaseStripRosc;

  /// Kompakte Anzeige der Schockanzahl
  ///
  /// In de, this message translates to:
  /// **'Schocks: {count}'**
  String schockCountChip(int count);

  /// Sekundäre Schaltfläche für weitere Fallaktionen
  ///
  /// In de, this message translates to:
  /// **'Aktionen'**
  String get actionsButton;

  /// Titel des Sheets für weitere Fallaktionen
  ///
  /// In de, this message translates to:
  /// **'Weitere Aktionen'**
  String get actionsTitle;

  /// Aktion zum manuellen Erfassen eines Schocks
  ///
  /// In de, this message translates to:
  /// **'Schock erfassen'**
  String get actionsSchock;

  /// Aktion zum Erfassen einer freien Notiz
  ///
  /// In de, this message translates to:
  /// **'Notiz'**
  String get actionsNotiz;

  /// Aktion zum manuellen Neustart der Druckphase
  ///
  /// In de, this message translates to:
  /// **'Druckphase neu starten'**
  String get actionsRestartDruckphase;

  /// Aktion zum Öffnen des laufenden Protokolls
  ///
  /// In de, this message translates to:
  /// **'Protokoll'**
  String get actionsProtokoll;

  /// Abschnittsüberschrift im Aktionen-Sheet für Erfassungsaktionen
  ///
  /// In de, this message translates to:
  /// **'Erfassen'**
  String get actionsSectionRecord;

  /// Abschnittsüberschrift im Aktionen-Sheet für Ansichten
  ///
  /// In de, this message translates to:
  /// **'Ansehen'**
  String get actionsSectionView;

  /// Titel des Protokolls und seiner Zusammenfassungssektion
  ///
  /// In de, this message translates to:
  /// **'Protokoll'**
  String get protokollTitle;

  /// Schalter zum Anzeigen korrigierter und entfernter Einträge
  ///
  /// In de, this message translates to:
  /// **'Änderungsverlauf'**
  String get protokollAuditToggle;

  /// Aktion zum Bearbeiten eines Protokolleintrags
  ///
  /// In de, this message translates to:
  /// **'Bearbeiten'**
  String get protokollEdit;

  /// Aktion zum Entfernen eines Protokolleintrags
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get protokollRemove;

  /// Aktion zum Wiederherstellen eines entfernten Protokolleintrags
  ///
  /// In de, this message translates to:
  /// **'Wiederherstellen'**
  String get protokollRestore;

  /// Status eines korrigierten Protokolleintrags
  ///
  /// In de, this message translates to:
  /// **'Korrigiert'**
  String get protokollCorrected;

  /// Status eines entfernten Protokolleintrags
  ///
  /// In de, this message translates to:
  /// **'Entfernt'**
  String get protokollRemoved;

  /// Titel des Dialogs für den korrigierten Zeitpunkt
  ///
  /// In de, this message translates to:
  /// **'Zeitpunkt korrigieren'**
  String get protokollTimeTitle;

  /// Beschriftung der fallrelativen Zeit
  ///
  /// In de, this message translates to:
  /// **'Zeitpunkt (seit Start)'**
  String get protokollCaseTime;

  /// Vorschau der Wanduhrzeit eines korrigierten Zeitpunkts
  ///
  /// In de, this message translates to:
  /// **'{time} Uhr'**
  String protokollWallTime(String time);

  /// Titel des Dialogs für eine korrigierte Medikamentendosis
  ///
  /// In de, this message translates to:
  /// **'Dosis korrigieren'**
  String get protokollDoseTitle;

  /// Beschriftung des Dosisfelds
  ///
  /// In de, this message translates to:
  /// **'Dosis (mg)'**
  String get protokollDoseLabel;

  /// Titel des Dialogs zum Bearbeiten eines Schocks
  ///
  /// In de, this message translates to:
  /// **'Schock bearbeiten'**
  String get protokollEditSchockTitle;

  /// Titel des Dialogs zum Bearbeiten eines Messwerts
  ///
  /// In de, this message translates to:
  /// **'Messwert bearbeiten'**
  String get protokollEditMesswertTitle;

  /// Titel des Dialogs zum Bearbeiten einer Notiz
  ///
  /// In de, this message translates to:
  /// **'Notiz bearbeiten'**
  String get protokollEditNotizTitle;

  /// Titel des Dialogs zum Bearbeiten eines Rhythmusanalyse-Ergebnisses
  ///
  /// In de, this message translates to:
  /// **'Rhythmusanalyse bearbeiten'**
  String get protokollEditRhythmusanalyseTitle;

  /// Bestätigung nach dem Entfernen eines Protokolleintrags
  ///
  /// In de, this message translates to:
  /// **'Eintrag entfernt'**
  String get protokollRemovedSnackbar;

  /// Bestätigung nach dem Wiederherstellen eines Protokolleintrags
  ///
  /// In de, this message translates to:
  /// **'Eintrag wiederhergestellt'**
  String get protokollRestoredSnackbar;

  /// Fehlermeldung bei einem Zeitpunkt außerhalb des Falls
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Zeitpunkt innerhalb des Falls eingeben.'**
  String get protokollTimeInvalid;

  /// Fehlermeldung, wenn die Domäne eine Korrektur ablehnt
  ///
  /// In de, this message translates to:
  /// **'Korrektur konnte nicht gespeichert werden.'**
  String get protokollCorrectionFailed;

  /// Fehlermeldung bei einer ungültigen Dosis
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Dosis größer als 0 eingeben.'**
  String get protokollDoseInvalid;

  /// Beschriftung des optionalen Energiefelds
  ///
  /// In de, this message translates to:
  /// **'Energie (J, optional)'**
  String get protokollEnergyLabel;

  /// Fehlermeldung bei einer ungültigen Schockenergie
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Energie größer als 0 eingeben.'**
  String get protokollEnergyInvalid;

  /// Schockeintrag ohne laufende Nummer im Änderungsverlauf
  ///
  /// In de, this message translates to:
  /// **'Schock'**
  String get protokollSchockPlain;

  /// Schockeintrag ohne laufende Nummer, aber mit Energie
  ///
  /// In de, this message translates to:
  /// **'Schock · {energie} J'**
  String protokollSchockWithEnergyPlain(int energie);

  /// Beschriftung des Pausenzählers in der Analysephase
  ///
  /// In de, this message translates to:
  /// **'Pause'**
  String get pauseLabel;

  /// Überfälligkeitshinweis in der Analysephase für AHA 2025
  ///
  /// In de, this message translates to:
  /// **'Pulskontrolle über {seconds} s – CPR fortsetzen'**
  String pauseOverdueAha(int seconds);

  /// Überfälligkeitshinweis in der Analysephase für ERC 2025
  ///
  /// In de, this message translates to:
  /// **'Pause über {seconds} s – CPR fortsetzen'**
  String pauseOverdueErc(int seconds);

  /// Titel des Dialogs für das Rhythmusanalyse-Ergebnis
  ///
  /// In de, this message translates to:
  /// **'Rhythmusanalyse'**
  String get rhythmusanalyseTitle;

  /// Erste Ergebnisstufe: schockbarer Rhythmus
  ///
  /// In de, this message translates to:
  /// **'Schockbar'**
  String get rhythmusanalyseSchockbar;

  /// Erste Ergebnisstufe: nicht schockbarer Rhythmus
  ///
  /// In de, this message translates to:
  /// **'Nicht schockbar'**
  String get rhythmusanalyseNichtSchockbar;

  /// Ergebnis: Wiedererlangung eines Spontankreislaufs
  ///
  /// In de, this message translates to:
  /// **'ROSC'**
  String get rhythmusanalyseRosc;

  /// Ergebnis: Rhythmus unklar
  ///
  /// In de, this message translates to:
  /// **'Unklar'**
  String get rhythmusanalyseUnklar;

  /// Zweiter Schritt der geführten Rhythmusanalyse
  ///
  /// In de, this message translates to:
  /// **'Rhythmus'**
  String get rhythmusanalyseStepRhythmus;

  /// Frage, ob nach einem schockbaren Rhythmus ein Schock abgegeben wurde
  ///
  /// In de, this message translates to:
  /// **'Schock abgegeben?'**
  String get rhythmusanalyseSchockQuestion;

  /// Bestätigung im Schock-Schritt
  ///
  /// In de, this message translates to:
  /// **'Ja'**
  String get rhythmusanalyseYes;

  /// Verneinung im Schock-Schritt
  ///
  /// In de, this message translates to:
  /// **'Nein'**
  String get rhythmusanalyseNo;

  /// Titel der ROSC-Bestätigung
  ///
  /// In de, this message translates to:
  /// **'ROSC bestätigen?'**
  String get roscConfirmTitle;

  /// Beschreibung der ROSC-Bestätigung
  ///
  /// In de, this message translates to:
  /// **'Kreislauf zurückgekehrt? ROSC erfassen.'**
  String get roscConfirmDescription;

  /// Bestätigungsschaltfläche für ROSC
  ///
  /// In de, this message translates to:
  /// **'ROSC bestätigen'**
  String get roscConfirmButton;

  /// Schockbarer Rhythmus: Kammerflimmern
  ///
  /// In de, this message translates to:
  /// **'Kammerflimmern (VF)'**
  String get rhythmusanalyseKammerflimmern;

  /// Schockbarer Rhythmus: pulslose Kammertachykardie
  ///
  /// In de, this message translates to:
  /// **'Pulslose Kammertachykardie (pVT)'**
  String get rhythmusanalysePvt;

  /// Nicht schockbarer Rhythmus: Asystolie
  ///
  /// In de, this message translates to:
  /// **'Asystolie'**
  String get rhythmusanalyseAsystolie;

  /// Nicht schockbarer Rhythmus: elektrische Aktivität ohne Puls
  ///
  /// In de, this message translates to:
  /// **'PEA'**
  String get rhythmusanalysePea;

  /// Rhythmus unbekannt, Ergebnis stammt aus einer AED-Empfehlung
  ///
  /// In de, this message translates to:
  /// **'Unbekannt (AED)'**
  String get rhythmusanalyseUnbekanntAed;

  /// Beschriftung des Adrenalin-Zeitfensters
  ///
  /// In de, this message translates to:
  /// **'Adrenalin'**
  String get adrenalinLabel;

  /// Schaltfläche zum Erfassen einer Medikamenten-Gabe (Adrenalin, Amiodaron)
  ///
  /// In de, this message translates to:
  /// **'Gabe erfassen'**
  String get medikamentGabeButton;

  /// Hinweis, dass die erste Adrenalin-Gabe jetzt fällig ist
  ///
  /// In de, this message translates to:
  /// **'Erste Gabe fällig'**
  String get adrenalinFirstDoseDue;

  /// Hinweis, dass die erste Adrenalin-Gabe noch nicht fällig ist
  ///
  /// In de, this message translates to:
  /// **'Noch nicht fällig'**
  String get adrenalinNotDue;

  /// Zustand des Adrenalin-Zeitfensters vor 3 Minuten
  ///
  /// In de, this message translates to:
  /// **'wartet'**
  String get adrenalinStateWaiting;

  /// Zustand des Adrenalin-Zeitfensters zwischen 3 und 5 Minuten
  ///
  /// In de, this message translates to:
  /// **'fällig'**
  String get adrenalinStateDue;

  /// Zustand des Adrenalin-Zeitfensters nach 5 Minuten
  ///
  /// In de, this message translates to:
  /// **'überfällig'**
  String get adrenalinStateOverdue;

  /// Uhrzeit und verstrichene Zeit seit der letzten Medikamenten-Gabe
  ///
  /// In de, this message translates to:
  /// **'Letzte Gabe: {time} Uhr, vor {since}'**
  String medikamentLetzteGabe(String time, String since);

  /// Schaltfläche zum Speichern eines Dialogs
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get saveButton;

  /// Schaltfläche zum nächsten Schritt eines mehrstufigen Dialogs
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get nextButton;

  /// Schaltfläche zum Zurückgehen in einem Dialog
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get backButton;

  /// Titel des Einstellungsbildschirms
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settingsTitle;

  /// Tooltip des Leitlinien-Chips auf der Startseite
  ///
  /// In de, this message translates to:
  /// **'Einstellungen öffnen'**
  String get settingsOpenTooltip;

  /// Überschrift der Leitlinienprofil-Einstellung
  ///
  /// In de, this message translates to:
  /// **'Leitlinienprofil'**
  String get settingsLeitlinienprofilSection;

  /// Erklärung, dass das Leitlinienprofil pro Fall gespeichert wird
  ///
  /// In de, this message translates to:
  /// **'Gilt für neue Reanimationsfälle. Laufende Fälle behalten ihr Profil.'**
  String get settingsLeitlinienprofilDescription;

  /// Überschrift der Signal-Einstellungen
  ///
  /// In de, this message translates to:
  /// **'Signale'**
  String get settingsAlertsSection;

  /// Einstellung für Vibrationssignale
  ///
  /// In de, this message translates to:
  /// **'Vibration'**
  String get settingsVibration;

  /// Erklärung der Vibrationseinstellung
  ///
  /// In de, this message translates to:
  /// **'Vibration bei fälligen Aktionen'**
  String get settingsVibrationDescription;

  /// Hinweis, wenn die Vibration in der App an, das haptische Feedback des Geräts aber aus ist
  ///
  /// In de, this message translates to:
  /// **'Das haptische Feedback ist in den Systemeinstellungen des Geräts ausgeschaltet. Solange es aus ist, vibriert die App nicht.'**
  String get settingsVibrationSystemHapticsOff;

  /// Tooltip der Menü-Schaltfläche
  ///
  /// In de, this message translates to:
  /// **'Menü öffnen'**
  String get menuOpenTooltip;

  /// Copyright-Hinweis auf der Lizenzseite
  ///
  /// In de, this message translates to:
  /// **'MIT-Lizenz · © 2026 Simon Hauck'**
  String get licensesLegalese;

  /// Titel der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'Über'**
  String get aboutTitle;

  /// Anzeige der installierten Version
  ///
  /// In de, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// Kurzbeschreibung der App auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'Begleit-App für den High-Performance-CPR-Standard'**
  String get aboutDescription;

  /// Copyright-Hinweis auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'© 2026 Simon Hauck'**
  String get aboutCopyright;

  /// Titel des GitHub-Eintrags auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'GitHub'**
  String get aboutGithubTitle;

  /// Untertitel des GitHub-Eintrags auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'Quellcode und Issues'**
  String get aboutGithubDescription;

  /// Eintrag zu den Lizenztexten auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'Lizenzen'**
  String get aboutLicensesTile;

  /// Erklärung des Lizenzen-Eintrags auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'Lizenztexte der App und ihrer Bibliotheken'**
  String get aboutLicensesDescription;

  /// Eintrag zur Datenschutzerklärung auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'Datenschutz'**
  String get aboutDatenschutzTile;

  /// Erklärung des Datenschutz-Eintrags auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'Datenschutzerklärung der App'**
  String get aboutDatenschutzDescription;

  /// Eintrag zum Impressum auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'Impressum'**
  String get aboutImpressumTile;

  /// Erklärung des Impressum-Eintrags auf der Über-Seite
  ///
  /// In de, this message translates to:
  /// **'Anbieterkennzeichnung und Kontakt'**
  String get aboutImpressumDescription;

  /// Titel der Impressum-Seite
  ///
  /// In de, this message translates to:
  /// **'Impressum'**
  String get impressumTitle;

  /// Fehlermeldung, wenn der Text des Impressums nicht geladen werden kann
  ///
  /// In de, this message translates to:
  /// **'Das Impressum konnte nicht geladen werden.'**
  String get impressumLoadError;

  /// Titel der Seite mit der Datenschutzerklärung
  ///
  /// In de, this message translates to:
  /// **'Datenschutz'**
  String get datenschutzTitle;

  /// Fehlermeldung, wenn der Text der Datenschutzerklärung nicht geladen werden kann
  ///
  /// In de, this message translates to:
  /// **'Die Datenschutzerklärung konnte nicht geladen werden.'**
  String get datenschutzLoadError;

  /// Titel des Rechtlichen Hinweises (Dialog und Über-Seite)
  ///
  /// In de, this message translates to:
  /// **'Rechtlicher Hinweis'**
  String get legalNoticeTitle;

  /// Text des Rechtlichen Hinweises, auch für den Store-Eintrag
  ///
  /// In de, this message translates to:
  /// **'HP-CPR ist eine Zeit- und Dokumentationshilfe für geschulte Reanimationsteams. Die App trifft keine Behandlungsentscheidungen und ersetzt weder Ausbildung noch aktuelle Leitlinien, lokale SOPs oder die Beurteilung durch das Team. Prüfe alle Zeiten und Hinweise eigenverantwortlich.'**
  String get legalNoticeText;

  /// Bestätigung des Rechtlichen Hinweises beim ersten Start
  ///
  /// In de, this message translates to:
  /// **'Verstanden'**
  String get legalNoticeConfirm;

  /// Beschriftung des Amiodaron-Hinweises
  ///
  /// In de, this message translates to:
  /// **'Amiodaron'**
  String get amiodaronLabel;

  /// Status des Amiodaron-Hinweises, wenn eine Gabe erwogen werden sollte
  ///
  /// In de, this message translates to:
  /// **'erwägen'**
  String get amiodaronStateConsider;

  /// Status des Amiodaron-Hinweises, wenn keine Gabe empfohlen ist
  ///
  /// In de, this message translates to:
  /// **'nicht empfohlen'**
  String get amiodaronStateNotRecommended;

  /// Vorgeschlagene Amiodaron-Dosis
  ///
  /// In de, this message translates to:
  /// **'{dosis} mg'**
  String amiodaronDose(int dosis);

  /// Erklärung des ROSC-Zustands auf dem laufenden Fall
  ///
  /// In de, this message translates to:
  /// **'Kreislauf zurückgekehrt'**
  String get roscDescription;

  /// Schaltfläche zum Start eines neuen Reanimationsabschnitts nach ROSC
  ///
  /// In de, this message translates to:
  /// **'Reanimation wieder aufnehmen'**
  String get resumeResuscitationButton;

  /// Schaltfläche zum Beenden des Reanimationsfalls
  ///
  /// In de, this message translates to:
  /// **'Fall beenden'**
  String get endCaseButton;

  /// Titel des Dialogs zum Beenden des Reanimationsfalls
  ///
  /// In de, this message translates to:
  /// **'Fall beenden'**
  String get endCaseTitle;

  /// Beschriftung der Grundauswahl beim Beenden
  ///
  /// In de, this message translates to:
  /// **'Grund'**
  String get endCaseReasonLabel;

  /// Grund für das Beenden: Übergabe
  ///
  /// In de, this message translates to:
  /// **'Übergabe'**
  String get endReasonHandover;

  /// Grund für das Beenden: Abbruch
  ///
  /// In de, this message translates to:
  /// **'Abbruch'**
  String get endReasonAbort;

  /// Sonstiger Grund für das Beenden
  ///
  /// In de, this message translates to:
  /// **'Sonstiges'**
  String get endReasonOther;

  /// Grund für das Beenden: der Fall wurde nie bewusst beendet
  ///
  /// In de, this message translates to:
  /// **'Nicht abgeschlossen'**
  String get endReasonIncomplete;

  /// Titel der Zusammenfassung eines beendeten Reanimationsfalls
  ///
  /// In de, this message translates to:
  /// **'Zusammenfassung'**
  String get summaryTitle;

  /// Überschrift der Zusammenfassung
  ///
  /// In de, this message translates to:
  /// **'Reanimationsfall beendet'**
  String get summaryCaseEnded;

  /// Beschriftung der gesamten CPR-Dauer
  ///
  /// In de, this message translates to:
  /// **'CPR-Dauer (ohne ROSC)'**
  String get summaryCprDuration;

  /// Beschriftung der Gesamtdauer von Startzeit bis Ende
  ///
  /// In de, this message translates to:
  /// **'Reanimationsdauer (gesamt)'**
  String get summaryReanimationsdauer;

  /// Uhrzeit mit Einheit, z. B. 12:03:45 Uhr
  ///
  /// In de, this message translates to:
  /// **'{time} Uhr'**
  String wallTimeValue(String time);

  /// Beschriftung der Startzeit in der Zusammenfassung
  ///
  /// In de, this message translates to:
  /// **'Startzeit'**
  String get summaryStartzeit;

  /// Beschriftung der Übernahme in der Zusammenfassung
  ///
  /// In de, this message translates to:
  /// **'Übernahme'**
  String get summaryUebernahme;

  /// Beschriftung der Endzeit in der Zusammenfassung
  ///
  /// In de, this message translates to:
  /// **'Endzeit'**
  String get summaryEndzeit;

  /// Beschriftung des Beendigungsgrunds
  ///
  /// In de, this message translates to:
  /// **'Grund'**
  String get summaryEndReason;

  /// Beschriftung der Schockanzahl in der Zusammenfassung
  ///
  /// In de, this message translates to:
  /// **'Schocks'**
  String get summaryShocks;

  /// Anteil der Vorbehandlung hinter einer Gesamtanzahl in der Zusammenfassung
  ///
  /// In de, this message translates to:
  /// **'(davon {anzahl} vor Übernahme)'**
  String summaryVorbehandlungDavon(int anzahl);

  /// Überschrift der Ereignisliste in der Zusammenfassung
  ///
  /// In de, this message translates to:
  /// **'Ereignisse'**
  String get summaryEvents;

  /// Ereignis: Beginn des Reanimationsfalls
  ///
  /// In de, this message translates to:
  /// **'Reanimationsfall gestartet'**
  String get eventCaseStart;

  /// Ereignis: Schock ohne Energie
  ///
  /// In de, this message translates to:
  /// **'Schock {count}'**
  String eventSchock(int count);

  /// Ereignis: Schock mit Energie
  ///
  /// In de, this message translates to:
  /// **'Schock {count} · {energie} J'**
  String eventSchockWithEnergy(int count, int energie);

  /// Ereignis: Adrenalin-Gabe
  ///
  /// In de, this message translates to:
  /// **'Adrenalin {dosis} mg'**
  String eventAdrenalin(int dosis);

  /// Ereignis: Amiodaron-Gabe
  ///
  /// In de, this message translates to:
  /// **'Amiodaron {dosis} mg'**
  String eventAmiodaron(int dosis);

  /// Ereignis: Ergebnis einer Rhythmusanalyse
  ///
  /// In de, this message translates to:
  /// **'Rhythmusanalyse: {ergebnis}'**
  String eventRhythmusanalyse(String ergebnis);

  /// Hinweis oben im laufenden Fall nach einer Ein-Tipp-Erfassung; nennt den erfassten Eintrag
  ///
  /// In de, this message translates to:
  /// **'Erfasst: {eintrag}'**
  String undoRecordedNotice(String eintrag);

  /// Aktion im Hinweis, die die letzte Ein-Tipp-Erfassung entfernt
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get undoAction;

  /// Ereignis: Rhythmusanalyse übersprungen
  ///
  /// In de, this message translates to:
  /// **'Rhythmusanalyse übersprungen'**
  String get eventRhythmusanalyseSkipped;

  /// Ereignis: Beginn der Analysephase
  ///
  /// In de, this message translates to:
  /// **'Analyse begonnen'**
  String get eventAnalysephaseStarted;

  /// Ereignis: Manueller Neustart der Druckphase
  ///
  /// In de, this message translates to:
  /// **'Druckphase neu gestartet'**
  String get eventDruckphaseRestarted;

  /// Ereignis: Wiedererlangung eines Spontankreislaufs
  ///
  /// In de, this message translates to:
  /// **'ROSC'**
  String get eventRosc;

  /// Ereignis: Wiederbeginn der Reanimation nach ROSC
  ///
  /// In de, this message translates to:
  /// **'Reanimationswiederbeginn'**
  String get eventResuscitationResumed;

  /// Ereignis: Ende des Reanimationsfalls mit Grund
  ///
  /// In de, this message translates to:
  /// **'Fall beendet: {grund}'**
  String eventCaseEnded(String grund);

  /// Ereignis: Reanimationsfall als Verworfen markiert
  ///
  /// In de, this message translates to:
  /// **'Fall verworfen'**
  String get eventCaseDiscarded;

  /// Status eines verworfenen Reanimationsfalls
  ///
  /// In de, this message translates to:
  /// **'Verworfen'**
  String get verworfenLabel;

  /// Überschrift der Zusammenfassung eines verworfenen Reanimationsfalls
  ///
  /// In de, this message translates to:
  /// **'Reanimationsfall verworfen'**
  String get summaryCaseDiscarded;

  /// Überschrift der Karte für einen gespeicherten aktiven Fall
  ///
  /// In de, this message translates to:
  /// **'Aktiver Reanimationsfall'**
  String get activeCaseTitle;

  /// Erklärung der Fortsetzen-Karte
  ///
  /// In de, this message translates to:
  /// **'Der Reanimationsfall läuft noch und kann fortgesetzt werden.'**
  String get activeCaseDescription;

  /// Schaltfläche zum Fortsetzen des gespeicherten aktiven Falls
  ///
  /// In de, this message translates to:
  /// **'Fortsetzen'**
  String get resumeCaseButton;

  /// Schaltfläche der Fortsetzen-Karte, um den offenen Fall zu beenden und einen neuen zu starten
  ///
  /// In de, this message translates to:
  /// **'Neuen Fall starten'**
  String get startNewCaseButton;

  /// Titel der Bestätigung vor dem Beenden des offenen Falls
  ///
  /// In de, this message translates to:
  /// **'Laufenden Fall beenden und neuen Fall starten?'**
  String get startNewCaseTitle;

  /// Startzeit des offenen Falls in der Bestätigung
  ///
  /// In de, this message translates to:
  /// **'Startzeit {time} Uhr'**
  String startNewCaseStartzeit(String time);

  /// Zeit des letzten Protokolleintrags des offenen Falls in der Bestätigung
  ///
  /// In de, this message translates to:
  /// **'Letzter Protokolleintrag {time} Uhr'**
  String startNewCaseLastEntry(String time);

  /// Bestätigungsschaltfläche: offenen Fall beenden und neuen starten
  ///
  /// In de, this message translates to:
  /// **'Beenden und neu starten'**
  String get startNewCaseConfirm;

  /// Schaltfläche zum Verwerfen des Reanimationsfalls
  ///
  /// In de, this message translates to:
  /// **'Fall verwerfen'**
  String get discardCaseButton;

  /// Titel der Bestätigung zum Verwerfen
  ///
  /// In de, this message translates to:
  /// **'Reanimationsfall verwerfen?'**
  String get discardCaseTitle;

  /// Erklärung der Folgen des Verwerfens
  ///
  /// In de, this message translates to:
  /// **'Der Fall verlässt den aktiven Ablauf und bleibt im Einsatzlog.'**
  String get discardCaseDescription;

  /// Bestätigung des Verwerfens
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get discardCaseConfirm;

  /// Titel der Rückfrage beim Verlassen eines laufenden Falls
  ///
  /// In de, this message translates to:
  /// **'Reanimationsfall verlassen?'**
  String get leaveCaseTitle;

  /// Erklärung der Rückfrage beim Verlassen eines laufenden Falls
  ///
  /// In de, this message translates to:
  /// **'Der Fall läuft weiter und kann auf der Startseite fortgesetzt werden.'**
  String get leaveCaseDescription;

  /// Schaltfläche zum Verlassen des laufenden Falls ohne Beenden
  ///
  /// In de, this message translates to:
  /// **'Verlassen'**
  String get leaveCaseButton;

  /// Titel des Einsatzlogs
  ///
  /// In de, this message translates to:
  /// **'Einsatzlog'**
  String get einsatzlogTitle;

  /// Leerer Zustand des Einsatzlogs
  ///
  /// In de, this message translates to:
  /// **'Noch keine abgeschlossenen Reanimationsfälle'**
  String get einsatzlogEmpty;

  /// Gruppenüberschrift der Einsatzlog-Einträge von heute
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get einsatzlogToday;

  /// Gruppenüberschrift der Einsatzlog-Einträge von gestern
  ///
  /// In de, this message translates to:
  /// **'Gestern'**
  String get einsatzlogYesterday;

  /// Titel eines Einsatzlog-Eintrags; {time} ist Datum und Uhrzeit des Fallbeginns (dd.MM.yyyy, HH:mm)
  ///
  /// In de, this message translates to:
  /// **'Reanimationsfall {time}'**
  String einsatzlogEntryTitle(String time);

  /// Zusammenfassung eines Einsatzlog-Eintrags
  ///
  /// In de, this message translates to:
  /// **'CPR {cpr} · {profil}'**
  String einsatzlogEntrySubtitle(String cpr, String profil);

  /// Tooltip der Löschen-Schaltfläche im Einsatzlog
  ///
  /// In de, this message translates to:
  /// **'Reanimationsfall löschen'**
  String get deleteCaseTooltip;

  /// Titel der Löschbestätigung
  ///
  /// In de, this message translates to:
  /// **'Reanimationsfall löschen?'**
  String get deleteCaseTitle;

  /// Erklärung der Folgen des Löschens
  ///
  /// In de, this message translates to:
  /// **'Der Reanimationsfall wird dauerhaft gelöscht.'**
  String get deleteCaseDescription;

  /// Bestätigung des Löschens
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get deleteButton;

  /// Titel der Messwerte-Seite und Menüeintrag
  ///
  /// In de, this message translates to:
  /// **'Messwerte'**
  String get messwerteTitle;

  /// Leerer Zustand der Messwerte
  ///
  /// In de, this message translates to:
  /// **'Noch keine Messwerte'**
  String get messwerteEmpty;

  /// Titel des Dialogs für einen Messwert
  ///
  /// In de, this message translates to:
  /// **'Messwert erfassen'**
  String get messwertErfassenTitle;

  /// Name des Temperatur-Messwerts
  ///
  /// In de, this message translates to:
  /// **'Temperatur'**
  String get messwertTemperatur;

  /// Name des Blutzucker-Messwerts
  ///
  /// In de, this message translates to:
  /// **'Blutzucker'**
  String get messwertBlutzucker;

  /// Name des Blutdruck-Messwerts
  ///
  /// In de, this message translates to:
  /// **'Blutdruck'**
  String get messwertBlutdruck;

  /// Name des Herzfrequenz-Messwerts
  ///
  /// In de, this message translates to:
  /// **'Herzfrequenz'**
  String get messwertHerzfrequenz;

  /// Eingabefeld für die Temperatur
  ///
  /// In de, this message translates to:
  /// **'Temperatur (°C)'**
  String get messwertTemperaturLabel;

  /// Eingabefeld für den Blutzucker
  ///
  /// In de, this message translates to:
  /// **'Blutzucker (mg/dL)'**
  String get messwertBlutzuckerLabel;

  /// Eingabefeld für den systolischen Blutdruck
  ///
  /// In de, this message translates to:
  /// **'Systolisch (mmHg)'**
  String get messwertSystolischLabel;

  /// Eingabefeld für den diastolischen Blutdruck
  ///
  /// In de, this message translates to:
  /// **'Diastolisch (mmHg)'**
  String get messwertDiastolischLabel;

  /// Eingabefeld für die Herzfrequenz
  ///
  /// In de, this message translates to:
  /// **'Herzfrequenz (/min)'**
  String get messwertHerzfrequenzLabel;

  /// Anzeige einer Temperatur
  ///
  /// In de, this message translates to:
  /// **'{value} °C'**
  String messwertTemperaturValue(String value);

  /// Anzeige eines Blutzuckerwerts
  ///
  /// In de, this message translates to:
  /// **'{value} mg/dL'**
  String messwertBlutzuckerValue(int value);

  /// Anzeige eines Blutdruckwerts
  ///
  /// In de, this message translates to:
  /// **'{systolisch}/{diastolisch} mmHg'**
  String messwertBlutdruckValue(int systolisch, int diastolisch);

  /// Anzeige einer Herzfrequenz
  ///
  /// In de, this message translates to:
  /// **'{value} /min'**
  String messwertHerzfrequenzValue(int value);

  /// Fehlermeldung bei einem ungültigen Messwert
  ///
  /// In de, this message translates to:
  /// **'Bitte einen gültigen Wert eingeben.'**
  String get messwertInvalid;

  /// Fehlermeldung bei vertauschten Blutdruckwerten
  ///
  /// In de, this message translates to:
  /// **'Systolisch muss größer als diastolisch sein.'**
  String get messwertBloodPressureInvalid;

  /// Beschriftung eines Notizfelds
  ///
  /// In de, this message translates to:
  /// **'Notiz'**
  String get noteLabel;

  /// Beschriftung eines optionalen Notizfelds
  ///
  /// In de, this message translates to:
  /// **'Notiz (optional)'**
  String get noteOptionalLabel;

  /// Schaltfläche zum Erfassen einer freien Notiz
  ///
  /// In de, this message translates to:
  /// **'Notiz erfassen'**
  String get notizErfassenButton;

  /// Titel des Dialogs für eine freie Notiz
  ///
  /// In de, this message translates to:
  /// **'Notiz erfassen'**
  String get notizErfassenTitle;

  /// Fehlermeldung bei einer leeren Notiz
  ///
  /// In de, this message translates to:
  /// **'Bitte eine Notiz eingeben.'**
  String get notizEmptyInvalid;

  /// Überschrift der freien Notizen
  ///
  /// In de, this message translates to:
  /// **'Notizen'**
  String get notizenTitle;

  /// Leerer Zustand der freien Notizen
  ///
  /// In de, this message translates to:
  /// **'Noch keine Notizen'**
  String get notizenEmpty;

  /// Ereignis: erfasster Messwert
  ///
  /// In de, this message translates to:
  /// **'{typ}: {value}'**
  String eventMesswert(String typ, String value);

  /// Ereignis: erfasste freie Notiz
  ///
  /// In de, this message translates to:
  /// **'Notiz: {text}'**
  String eventNotiz(String text);

  /// Version mit Buildnummer
  ///
  /// In de, this message translates to:
  /// **'{version} (Build {build})'**
  String versionWithBuild(String version, String build);

  /// Titel des Vorbehandlung-Formulars
  ///
  /// In de, this message translates to:
  /// **'Vorbehandlung'**
  String get vorbehandlungTitle;

  /// Schaltfläche in der Aktionsleiste und Eintrag in Weitere Aktionen zum Öffnen des Vorbehandlung-Formulars
  ///
  /// In de, this message translates to:
  /// **'Vorbehandlung erfassen'**
  String get vorbehandlungErfassen;

  /// Fortschritt im Vorbehandlung-Formular
  ///
  /// In de, this message translates to:
  /// **'Schritt {step} von {count}'**
  String vorbehandlungSchritt(int step, int count);

  /// Erste Frage im Vorbehandlung-Formular
  ///
  /// In de, this message translates to:
  /// **'Lief die Reanimation schon vor der Übernahme?'**
  String get vorbehandlungFrage;

  /// Antwort im Vorbehandlung-Formular: die Reanimation lief schon, weiter zur Dauer
  ///
  /// In de, this message translates to:
  /// **'Ja'**
  String get vorbehandlungJa;

  /// Antwort im Vorbehandlung-Formular: die Reanimation begann mit der Übernahme, speichert und schließt
  ///
  /// In de, this message translates to:
  /// **'Nein'**
  String get vorbehandlungNein;

  /// Beschriftung der Auswahl, wie lange die Reanimation bei der Übernahme bereits lief
  ///
  /// In de, this message translates to:
  /// **'Lief bei Übernahme seit'**
  String get vorbehandlungLaufzeitLabel;

  /// Voreinstellung für die Laufzeit bei Übernahme in Minuten
  ///
  /// In de, this message translates to:
  /// **'{minutes} min'**
  String vorbehandlungLaufzeitChip(int minutes);

  /// Beschriftung des Felds für eine eigene Laufzeit bei Übernahme in Minuten
  ///
  /// In de, this message translates to:
  /// **'Eigener Wert (Minuten)'**
  String get vorbehandlungLaufzeitMinuten;

  /// Fehlermeldung bei einer ungültigen eigenen Laufzeit
  ///
  /// In de, this message translates to:
  /// **'Bitte eine ganze Zahl an Minuten eingeben.'**
  String get vorbehandlungLaufzeitInvalid;

  /// Schaltfläche zum Wählen der Startzeit als Uhrzeit
  ///
  /// In de, this message translates to:
  /// **'Startzeit wählen'**
  String get vorbehandlungStartzeitWaehlen;

  /// Anzeige der Startzeit, die sich aus Übernahme und Laufzeit ergibt
  ///
  /// In de, this message translates to:
  /// **'Startzeit: {time} Uhr'**
  String vorbehandlungStartzeitValue(String time);

  /// Fehlermeldung, wenn die gewählte Startzeit nach der Übernahme liegt
  ///
  /// In de, this message translates to:
  /// **'Die Startzeit darf nicht nach der Übernahme liegen.'**
  String get vorbehandlungStartzeitNachUebernahme;

  /// Bestätigung nach dem Speichern der Vorbehandlung
  ///
  /// In de, this message translates to:
  /// **'Vorbehandlung gespeichert'**
  String get vorbehandlungSavedSnackbar;

  /// Ereignis: Übernahme der Zeitnahme durch das Team
  ///
  /// In de, this message translates to:
  /// **'Übernahme'**
  String get eventUebernahme;

  /// Protokolleintrag der Vorbehandlung vor der Übernahme
  ///
  /// In de, this message translates to:
  /// **'Vorbehandlung'**
  String get eventVorbehandlung;

  /// Überschrift der Anzahlen im Vorbehandlung-Formular
  ///
  /// In de, this message translates to:
  /// **'Vor der Übernahme gegeben'**
  String get vorbehandlungCountsLabel;

  /// Beschriftung der Schock-Anzahl im Vorbehandlung-Formular
  ///
  /// In de, this message translates to:
  /// **'Schocks'**
  String get vorbehandlungSchocksLabel;

  /// Beschriftung der Adrenalin-Anzahl im Vorbehandlung-Formular
  ///
  /// In de, this message translates to:
  /// **'Adrenalin'**
  String get vorbehandlungAdrenalinLabel;

  /// Beschriftung der Amiodaron-Anzahl im Vorbehandlung-Formular
  ///
  /// In de, this message translates to:
  /// **'Amiodaron'**
  String get vorbehandlungAmiodaronLabel;

  /// Tooltip der Plus-Schaltfläche einer Anzahl
  ///
  /// In de, this message translates to:
  /// **'{label} erhöhen'**
  String vorbehandlungAnzahlMehr(String label);

  /// Tooltip der Minus-Schaltfläche einer Anzahl
  ///
  /// In de, this message translates to:
  /// **'{label} verringern'**
  String vorbehandlungAnzahlWeniger(String label);

  /// Beschriftung des Notizfelds im Vorbehandlung-Formular
  ///
  /// In de, this message translates to:
  /// **'Notiz (optional)'**
  String get vorbehandlungNotizLabel;

  /// Anzahlen der Vorbehandlung im Protokoll
  ///
  /// In de, this message translates to:
  /// **'Schocks: {schocks} · Adrenalin: {adrenalin} · Amiodaron: {amiodaron}'**
  String protokollVorbehandlungDetail(
    int schocks,
    int adrenalin,
    int amiodaron,
  );

  /// Adrenalin-Karte: Anzahl der Gaben vor der Übernahme, solange noch keine Gabe in der App erfasst wurde
  ///
  /// In de, this message translates to:
  /// **'{count} × vor Übernahme'**
  String adrenalinVorbehandlung(int count);

  /// Titel der Anleitung und ihres Menüeintrags
  ///
  /// In de, this message translates to:
  /// **'Anleitung'**
  String get tutorialTitle;

  /// Schaltfläche zum Schließen der Anleitung vor der letzten Seite
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get tutorialSkip;

  /// Schaltfläche zur nächsten Seite der Anleitung
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get tutorialNext;

  /// Schaltfläche zum Schließen der Anleitung auf der letzten Seite
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get tutorialDone;

  /// Schaltfläche zum Schließen der Anleitung ohne Demo-Fall
  ///
  /// In de, this message translates to:
  /// **'Später'**
  String get tutorialLater;

  /// Bedienungshilfe-Text der Seitenanzeige der Anleitung
  ///
  /// In de, this message translates to:
  /// **'Seite {page} von {count}'**
  String tutorialPageIndicator(int page, int count);

  /// Anleitung: Titel der Begrüßungsseite
  ///
  /// In de, this message translates to:
  /// **'Willkommen bei HP-CPR'**
  String get tutorialWelcomeTitle;

  /// Anleitung: Text der Begrüßungsseite
  ///
  /// In de, this message translates to:
  /// **'Die App unterstützt den Zeitnehmer bei der Reanimation: Sie zeigt, was wann fällig ist, und führt das Protokoll.'**
  String get tutorialWelcomeBody;

  /// Anleitung: Titel der Seite zum Fallstart
  ///
  /// In de, this message translates to:
  /// **'Fall starten'**
  String get tutorialStartTitle;

  /// Anleitung: Text der Seite zum Fallstart
  ///
  /// In de, this message translates to:
  /// **'„Jetzt starten“ bei der ersten Thoraxkompression tippen. Je nach Leitlinie stehen zwei Profile zur Auswahl: ERC 2025 und AHA 2025.'**
  String get tutorialStartBody;

  /// Anleitung: Titel der Seite zur Vorbehandlung
  ///
  /// In de, this message translates to:
  /// **'Vorbehandlung nachtragen'**
  String get tutorialVorbehandlungTitle;

  /// Anleitung: Text der Seite zur Vorbehandlung
  ///
  /// In de, this message translates to:
  /// **'Lief die Reanimation schon vor der Übernahme, lassen sich bereits gegebene Schocks, Adrenalin- und Amiodaron-Gaben mit „Vorbehandlung erfassen“ als Anzahl nachtragen.'**
  String get tutorialVorbehandlungBody;

  /// Anleitung: Titel der Seite zu Druckphase und Analysephase
  ///
  /// In de, this message translates to:
  /// **'Druckphase und Analyse'**
  String get tutorialDruckphaseTitle;

  /// Anleitung: Text der Seite zu Druckphase und Analysephase
  ///
  /// In de, this message translates to:
  /// **'Der Timer zählt die 2 Minuten der Druckphase herunter. Ist die Analyse fällig, führt „Analyse starten“ durch die Rhythmusanalyse und einen möglichen Schock. Fällige Aktionen werden hervorgehoben und vibrieren.'**
  String get tutorialDruckphaseBody;

  /// Anleitung: Titel der Seite zu Adrenalin und Amiodaron
  ///
  /// In de, this message translates to:
  /// **'Medikamente'**
  String get tutorialMedikamenteTitle;

  /// Anleitung: Text der Seite zu Adrenalin und Amiodaron
  ///
  /// In de, this message translates to:
  /// **'Die Karten für Adrenalin und Amiodaron zeigen, wann eine Gabe fällig ist. „Gabe erfassen“ dokumentiert sie mit einem Tipp, „Rückgängig“ nimmt sie direkt wieder zurück.'**
  String get tutorialMedikamenteBody;

  /// Anleitung: Titel der Seite zu weiteren Aktionen und Protokoll
  ///
  /// In de, this message translates to:
  /// **'Aktionen und Protokoll'**
  String get tutorialAktionenTitle;

  /// Anleitung: Text der Seite zu weiteren Aktionen und Protokoll
  ///
  /// In de, this message translates to:
  /// **'Unter „Aktionen“ lassen sich Schocks, Notizen und Messwerte erfassen und die Druckphase neu starten. Das Protokoll zeichnet alles mit Zeit auf, Einträge können korrigiert werden.'**
  String get tutorialAktionenBody;

  /// Anleitung: Titel der Seite zum Fallende
  ///
  /// In de, this message translates to:
  /// **'Fall beenden'**
  String get tutorialEndTitle;

  /// Anleitung: Text der Seite zum Fallende
  ///
  /// In de, this message translates to:
  /// **'„Fall beenden“ unter „Aktionen“ schließt den Fall ab und zeigt eine Zusammenfassung. Abgeschlossene Fälle stehen im Einsatzlog im Menü.'**
  String get tutorialEndBody;

  /// Anleitung: Titel der letzten Seite mit dem Demo-Fall
  ///
  /// In de, this message translates to:
  /// **'Gefahrlos ausprobieren'**
  String get tutorialDemoTitle;

  /// Anleitung: Text der letzten Seite, wenn ein Demo-Fall gestartet werden kann
  ///
  /// In de, this message translates to:
  /// **'Im Demo-Fall lässt sich die Zeit vorspulen. So können alle Abläufe ohne Patient geübt werden.'**
  String get tutorialDemoBody;

  /// Anleitung: Text der letzten Seite, solange ein Reanimationsfall aktiv ist
  ///
  /// In de, this message translates to:
  /// **'Im Demo-Modus lässt sich die Zeit vorspulen. Ein Demo-Fall kann gestartet werden, sobald der laufende Reanimationsfall beendet ist.'**
  String get tutorialDemoActiveCaseBody;

  /// Schaltfläche der Anleitung, die einen Reanimationsfall im Demo-Modus startet
  ///
  /// In de, this message translates to:
  /// **'Demo-Fall starten'**
  String get tutorialStartDemoButton;

  /// Menüeintrag, der die App im Browser installiert
  ///
  /// In de, this message translates to:
  /// **'App installieren'**
  String get installMenuEntry;

  /// Schaltfläche der Anleitung, die die Installation startet
  ///
  /// In de, this message translates to:
  /// **'App installieren'**
  String get installButton;

  /// Schaltfläche, die einen Installationshinweis schließt
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get installDialogClose;

  /// Titel des Hinweises zur manuellen Installation in Chrome, Edge und ähnlichen Browsern
  ///
  /// In de, this message translates to:
  /// **'App installieren'**
  String get installChromiumTitle;

  /// Einleitung des Hinweises zur manuellen Installation in Chrome, Edge und ähnlichen Browsern
  ///
  /// In de, this message translates to:
  /// **'Der Browser bietet die Installation gerade nicht automatisch an. Sie lässt sich über den Browser selbst starten:'**
  String get installChromiumIntro;

  /// Schritt der manuellen Installation am Computer
  ///
  /// In de, this message translates to:
  /// **'Am Computer: Symbol „Installieren“ in der Adressleiste wählen oder im Browsermenü „App installieren“ bzw. „Diese Website als App installieren“.'**
  String get installChromiumStepComputer;

  /// Schritt der manuellen Installation auf Android
  ///
  /// In de, this message translates to:
  /// **'Auf Android: Browsermenü (drei Punkte) öffnen und „App installieren“ oder „Zum Startbildschirm hinzufügen“ wählen.'**
  String get installChromiumStepAndroid;

  /// Titel der Installationsanleitung für iPhone und iPad
  ///
  /// In de, this message translates to:
  /// **'Zum Home-Bildschirm hinzufügen'**
  String get installIosTitle;

  /// Einleitung der Installationsanleitung für iPhone und iPad
  ///
  /// In de, this message translates to:
  /// **'iOS bietet keine automatische Installation. So wird die App zum Home-Bildschirm hinzugefügt:'**
  String get installIosIntro;

  /// Erster Schritt der Installationsanleitung für iPhone und iPad
  ///
  /// In de, this message translates to:
  /// **'Im Browser das Teilen-Menü öffnen (Symbol mit Pfeil nach oben).'**
  String get installIosStepShare;

  /// Zweiter Schritt der Installationsanleitung für iPhone und iPad
  ///
  /// In de, this message translates to:
  /// **'„Zum Home-Bildschirm“ wählen. Fehlt der Eintrag, in der Liste nach unten scrollen.'**
  String get installIosStepAdd;

  /// Dritter Schritt der Installationsanleitung für iPhone und iPad
  ///
  /// In de, this message translates to:
  /// **'Mit „Hinzufügen“ bestätigen.'**
  String get installIosStepConfirm;

  /// Titel der Anleitungsseite zur Installation
  ///
  /// In de, this message translates to:
  /// **'App installieren'**
  String get tutorialInstallTitle;

  /// Text der Anleitungsseite zur Installation
  ///
  /// In de, this message translates to:
  /// **'Installiert öffnet sich HP-CPR wie eine normale App vom Startbildschirm oder aus dem Programmmenü, in einem eigenen Fenster ohne Browserleiste. Nach dem ersten Öffnen funktioniert sie auch ohne Internetverbindung.'**
  String get tutorialInstallBody;

  /// Text der Anleitungsseite zur Installation, solange ein Reanimationsfall läuft
  ///
  /// In de, this message translates to:
  /// **'Die Installation ist nach dem laufenden Reanimationsfall über „App installieren“ im Menü möglich.'**
  String get tutorialInstallActiveCaseBody;

  /// Hinweis, dass eine neue Version der Web-App heruntergeladen ist
  ///
  /// In de, this message translates to:
  /// **'Neue Version verfügbar'**
  String get updateNoticeMessage;

  /// Aktion des Update-Hinweises, die die App mit der neuen Version neu startet
  ///
  /// In de, this message translates to:
  /// **'Jetzt neu starten'**
  String get updateNoticeAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
