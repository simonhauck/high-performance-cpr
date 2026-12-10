// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'HP-CPR';

  @override
  String get appLongTitle => 'High-Performance CPR';

  @override
  String get guidelineLabel => 'Leitlinie';

  @override
  String get guidelineErc2025 => 'ERC 2025';

  @override
  String get guidelineAha2025 => 'AHA 2025';

  @override
  String get startNowTitle => 'Reanimation startet jetzt';

  @override
  String get startNowDescription =>
      'Die erste Thoraxkompression ist die Startzeit.';

  @override
  String get startNowButton => 'Jetzt starten';

  @override
  String get minutesLabel => 'Minuten';

  @override
  String get secondsLabel => 'Sekunden';

  @override
  String get cancelButton => 'Abbrechen';

  @override
  String get invalidSecondsMessage =>
      'Sekunden müssen zwischen 0 und 59 liegen.';

  @override
  String get elapsedTimeLabel => 'Reanimationsdauer';

  @override
  String startzeitValue(String time) {
    return 'Startzeit $time Uhr';
  }

  @override
  String get demoModusToggleLabel => 'Demo-Modus';

  @override
  String get demoModusToggleDescription => 'Zeit im Fall zum Testen vorspulen.';

  @override
  String get demoModusLabel => 'Demo';

  @override
  String get demoModusTooltip =>
      'Demo-Modus: Die Zeit dieses Falls kann manuell vorgespult werden.';

  @override
  String get demoModusAdvanceButton => '+30 s';

  @override
  String get demoModusAdvanceTooltip => '30 Sekunden vorspulen';

  @override
  String get nextAnalysisLabel => 'Nächste Analyse';

  @override
  String get analysisDue => 'Analyse fällig';

  @override
  String overdueTimer(String time) {
    return '+$time';
  }

  @override
  String get analyseButton => 'Analyse starten';

  @override
  String get phaseStripDruckphase =>
      'Druckphase · Jetzt 2 Minuten komprimieren';

  @override
  String get phaseStripDruckphaseDue => 'Druckphase · Analyse jetzt starten';

  @override
  String get phaseStripAnalysephase => 'Analysephase · Jetzt Rhythmus prüfen';

  @override
  String get phaseStripRosc => 'ROSC · Reanimation pausiert';

  @override
  String schockCountChip(int count) {
    return 'Schocks: $count';
  }

  @override
  String get actionsButton => 'Aktionen';

  @override
  String get actionsTitle => 'Weitere Aktionen';

  @override
  String get actionsSchock => 'Schock erfassen';

  @override
  String get actionsNotiz => 'Notiz';

  @override
  String get actionsRestartDruckphase => 'Druckphase neu starten';

  @override
  String get actionsProtokoll => 'Protokoll';

  @override
  String get actionsSectionRecord => 'Erfassen';

  @override
  String get actionsSectionView => 'Ansehen';

  @override
  String get protokollTitle => 'Protokoll';

  @override
  String get protokollAuditToggle => 'Änderungsverlauf';

  @override
  String get protokollEdit => 'Bearbeiten';

  @override
  String get protokollRemove => 'Entfernen';

  @override
  String get protokollRestore => 'Wiederherstellen';

  @override
  String get protokollCorrected => 'Korrigiert';

  @override
  String get protokollRemoved => 'Entfernt';

  @override
  String get protokollTimeTitle => 'Zeitpunkt korrigieren';

  @override
  String get protokollCaseTime => 'Zeitpunkt (seit Start)';

  @override
  String protokollWallTime(String time) {
    return '$time Uhr';
  }

  @override
  String get protokollDoseTitle => 'Dosis korrigieren';

  @override
  String get protokollDoseLabel => 'Dosis (mg)';

  @override
  String get protokollEditSchockTitle => 'Schock bearbeiten';

  @override
  String get protokollEditMesswertTitle => 'Messwert bearbeiten';

  @override
  String get protokollEditNotizTitle => 'Notiz bearbeiten';

  @override
  String get protokollEditRhythmusanalyseTitle => 'Rhythmusanalyse bearbeiten';

  @override
  String get protokollRemovedSnackbar => 'Eintrag entfernt';

  @override
  String get protokollRestoredSnackbar => 'Eintrag wiederhergestellt';

  @override
  String get protokollTimeInvalid =>
      'Bitte einen Zeitpunkt innerhalb des Falls eingeben.';

  @override
  String get protokollCorrectionFailed =>
      'Korrektur konnte nicht gespeichert werden.';

  @override
  String get protokollDoseInvalid => 'Bitte eine Dosis größer als 0 eingeben.';

  @override
  String get protokollEnergyLabel => 'Energie (J, optional)';

  @override
  String get protokollEnergyInvalid =>
      'Bitte eine Energie größer als 0 eingeben.';

  @override
  String get protokollSchockPlain => 'Schock';

  @override
  String protokollSchockWithEnergyPlain(int energie) {
    return 'Schock · $energie J';
  }

  @override
  String get pauseLabel => 'Pause';

  @override
  String pauseOverdueAha(int seconds) {
    return 'Pulskontrolle über $seconds s – CPR fortsetzen';
  }

  @override
  String pauseOverdueErc(int seconds) {
    return 'Pause über $seconds s – CPR fortsetzen';
  }

  @override
  String get rhythmusanalyseTitle => 'Rhythmusanalyse';

  @override
  String get rhythmusanalyseSchockbar => 'Schockbar';

  @override
  String get rhythmusanalyseNichtSchockbar => 'Nicht schockbar';

  @override
  String get rhythmusanalyseRosc => 'ROSC';

  @override
  String get rhythmusanalyseUnklar => 'Unklar';

  @override
  String get rhythmusanalyseStepRhythmus => 'Rhythmus';

  @override
  String get rhythmusanalyseSchockQuestion => 'Schock abgegeben?';

  @override
  String get rhythmusanalyseYes => 'Ja';

  @override
  String get rhythmusanalyseNo => 'Nein';

  @override
  String get roscConfirmTitle => 'ROSC bestätigen?';

  @override
  String get roscConfirmDescription =>
      'Kreislauf zurückgekehrt? ROSC erfassen.';

  @override
  String get roscConfirmButton => 'ROSC bestätigen';

  @override
  String get rhythmusanalyseKammerflimmern => 'Kammerflimmern (VF)';

  @override
  String get rhythmusanalysePvt => 'Pulslose Kammertachykardie (pVT)';

  @override
  String get rhythmusanalyseAsystolie => 'Asystolie';

  @override
  String get rhythmusanalysePea => 'PEA';

  @override
  String get rhythmusanalyseUnbekanntAed => 'Unbekannt (AED)';

  @override
  String get adrenalinLabel => 'Adrenalin';

  @override
  String get medikamentGabeButton => 'Gabe erfassen';

  @override
  String get adrenalinFirstDoseDue => 'Erste Gabe fällig';

  @override
  String get adrenalinNotDue => 'Noch nicht fällig';

  @override
  String get adrenalinStateWaiting => 'wartet';

  @override
  String get adrenalinStateDue => 'fällig';

  @override
  String get adrenalinStateOverdue => 'überfällig';

  @override
  String medikamentLetzteGabe(String time, String since) {
    return 'Letzte Gabe: $time Uhr, vor $since';
  }

  @override
  String get saveButton => 'Speichern';

  @override
  String get nextButton => 'Weiter';

  @override
  String get backButton => 'Zurück';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsOpenTooltip => 'Einstellungen öffnen';

  @override
  String get settingsLeitlinienprofilSection => 'Leitlinienprofil';

  @override
  String get settingsLeitlinienprofilDescription =>
      'Gilt für neue Reanimationsfälle. Laufende Fälle behalten ihr Profil.';

  @override
  String get settingsAlertsSection => 'Signale';

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get settingsVibrationDescription => 'Vibration bei fälligen Aktionen';

  @override
  String get settingsVibrationSystemHapticsOff =>
      'Das haptische Feedback ist in den Systemeinstellungen des Geräts ausgeschaltet. Solange es aus ist, vibriert die App nicht.';

  @override
  String get menuOpenTooltip => 'Menü öffnen';

  @override
  String get licensesLegalese => 'MIT-Lizenz · © 2026 Simon Hauck';

  @override
  String get aboutTitle => 'Über';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDescription =>
      'Begleit-App für den High-Performance-CPR-Standard';

  @override
  String get aboutCopyright => '© 2026 Simon Hauck';

  @override
  String get aboutGithubTitle => 'GitHub';

  @override
  String get aboutGithubDescription => 'Quellcode und Issues';

  @override
  String get aboutLicensesTile => 'Lizenzen';

  @override
  String get aboutLicensesDescription =>
      'Lizenztexte der App und ihrer Bibliotheken';

  @override
  String get aboutDatenschutzTile => 'Datenschutz';

  @override
  String get aboutDatenschutzDescription => 'Datenschutzerklärung der App';

  @override
  String get aboutImpressumTile => 'Impressum';

  @override
  String get aboutImpressumDescription => 'Anbieterkennzeichnung und Kontakt';

  @override
  String get impressumTitle => 'Impressum';

  @override
  String get impressumLoadError => 'Das Impressum konnte nicht geladen werden.';

  @override
  String get datenschutzTitle => 'Datenschutz';

  @override
  String get datenschutzLoadError =>
      'Die Datenschutzerklärung konnte nicht geladen werden.';

  @override
  String get legalNoticeTitle => 'Rechtlicher Hinweis';

  @override
  String get legalNoticeText =>
      'HP-CPR ist eine Zeit- und Dokumentationshilfe für geschulte Reanimationsteams. Die App trifft keine Behandlungsentscheidungen und ersetzt weder Ausbildung noch aktuelle Leitlinien, lokale SOPs oder die Beurteilung durch das Team. Prüfe alle Zeiten und Hinweise eigenverantwortlich.';

  @override
  String get legalNoticeConfirm => 'Verstanden';

  @override
  String get amiodaronLabel => 'Amiodaron';

  @override
  String get amiodaronStateConsider => 'erwägen';

  @override
  String get amiodaronStateNotRecommended => 'nicht empfohlen';

  @override
  String amiodaronDose(int dosis) {
    return '$dosis mg';
  }

  @override
  String get roscDescription => 'Kreislauf zurückgekehrt';

  @override
  String get resumeResuscitationButton => 'Reanimation wieder aufnehmen';

  @override
  String get endCaseButton => 'Fall beenden';

  @override
  String get endCaseTitle => 'Fall beenden';

  @override
  String get endCaseReasonLabel => 'Grund';

  @override
  String get endReasonHandover => 'Übergabe';

  @override
  String get endReasonAbort => 'Abbruch';

  @override
  String get endReasonOther => 'Sonstiges';

  @override
  String get endReasonIncomplete => 'Nicht abgeschlossen';

  @override
  String get summaryTitle => 'Zusammenfassung';

  @override
  String get summaryCaseEnded => 'Reanimationsfall beendet';

  @override
  String get summaryCprDuration => 'CPR-Dauer (ohne ROSC)';

  @override
  String get summaryReanimationsdauer => 'Reanimationsdauer (gesamt)';

  @override
  String wallTimeValue(String time) {
    return '$time Uhr';
  }

  @override
  String get summaryStartzeit => 'Startzeit';

  @override
  String get summaryUebernahme => 'Übernahme';

  @override
  String get summaryEndzeit => 'Endzeit';

  @override
  String get summaryEndReason => 'Grund';

  @override
  String get summaryShocks => 'Schocks';

  @override
  String summaryVorbehandlungDavon(int anzahl) {
    return '(davon $anzahl vor Übernahme)';
  }

  @override
  String get summaryEvents => 'Ereignisse';

  @override
  String get eventCaseStart => 'Reanimationsfall gestartet';

  @override
  String eventSchock(int count) {
    return 'Schock $count';
  }

  @override
  String eventSchockWithEnergy(int count, int energie) {
    return 'Schock $count · $energie J';
  }

  @override
  String eventAdrenalin(int dosis) {
    return 'Adrenalin $dosis mg';
  }

  @override
  String eventAmiodaron(int dosis) {
    return 'Amiodaron $dosis mg';
  }

  @override
  String eventRhythmusanalyse(String ergebnis) {
    return 'Rhythmusanalyse: $ergebnis';
  }

  @override
  String undoRecordedNotice(String eintrag) {
    return 'Erfasst: $eintrag';
  }

  @override
  String get undoAction => 'Rückgängig';

  @override
  String get eventRhythmusanalyseSkipped => 'Rhythmusanalyse übersprungen';

  @override
  String get eventAnalysephaseStarted => 'Analyse begonnen';

  @override
  String get eventDruckphaseRestarted => 'Druckphase neu gestartet';

  @override
  String get eventRosc => 'ROSC';

  @override
  String get eventResuscitationResumed => 'Reanimationswiederbeginn';

  @override
  String eventCaseEnded(String grund) {
    return 'Fall beendet: $grund';
  }

  @override
  String get eventCaseDiscarded => 'Fall verworfen';

  @override
  String get verworfenLabel => 'Verworfen';

  @override
  String get summaryCaseDiscarded => 'Reanimationsfall verworfen';

  @override
  String get activeCaseTitle => 'Aktiver Reanimationsfall';

  @override
  String get activeCaseDescription =>
      'Der Reanimationsfall läuft noch und kann fortgesetzt werden.';

  @override
  String get resumeCaseButton => 'Fortsetzen';

  @override
  String get startNewCaseButton => 'Neuen Fall starten';

  @override
  String get startNewCaseTitle =>
      'Laufenden Fall beenden und neuen Fall starten?';

  @override
  String startNewCaseStartzeit(String time) {
    return 'Startzeit $time Uhr';
  }

  @override
  String startNewCaseLastEntry(String time) {
    return 'Letzter Protokolleintrag $time Uhr';
  }

  @override
  String get startNewCaseConfirm => 'Beenden und neu starten';

  @override
  String get discardCaseButton => 'Fall verwerfen';

  @override
  String get discardCaseTitle => 'Reanimationsfall verwerfen?';

  @override
  String get discardCaseDescription =>
      'Der Fall verlässt den aktiven Ablauf und bleibt im Einsatzlog.';

  @override
  String get discardCaseConfirm => 'Verwerfen';

  @override
  String get leaveCaseTitle => 'Reanimationsfall verlassen?';

  @override
  String get leaveCaseDescription =>
      'Der Fall läuft weiter und kann auf der Startseite fortgesetzt werden.';

  @override
  String get leaveCaseButton => 'Verlassen';

  @override
  String get einsatzlogTitle => 'Einsatzlog';

  @override
  String get einsatzlogEmpty => 'Noch keine abgeschlossenen Reanimationsfälle';

  @override
  String get einsatzlogToday => 'Heute';

  @override
  String get einsatzlogYesterday => 'Gestern';

  @override
  String einsatzlogEntryTitle(String time) {
    return 'Reanimationsfall $time';
  }

  @override
  String einsatzlogEntrySubtitle(String cpr, String profil) {
    return 'CPR $cpr · $profil';
  }

  @override
  String get deleteCaseTooltip => 'Reanimationsfall löschen';

  @override
  String get deleteCaseTitle => 'Reanimationsfall löschen?';

  @override
  String get deleteCaseDescription =>
      'Der Reanimationsfall wird dauerhaft gelöscht.';

  @override
  String get deleteButton => 'Löschen';

  @override
  String get messwerteTitle => 'Messwerte';

  @override
  String get messwerteEmpty => 'Noch keine Messwerte';

  @override
  String get messwertErfassenTitle => 'Messwert erfassen';

  @override
  String get messwertTemperatur => 'Temperatur';

  @override
  String get messwertBlutzucker => 'Blutzucker';

  @override
  String get messwertBlutdruck => 'Blutdruck';

  @override
  String get messwertHerzfrequenz => 'Herzfrequenz';

  @override
  String get messwertTemperaturLabel => 'Temperatur (°C)';

  @override
  String get messwertBlutzuckerLabel => 'Blutzucker (mg/dL)';

  @override
  String get messwertSystolischLabel => 'Systolisch (mmHg)';

  @override
  String get messwertDiastolischLabel => 'Diastolisch (mmHg)';

  @override
  String get messwertHerzfrequenzLabel => 'Herzfrequenz (/min)';

  @override
  String messwertTemperaturValue(String value) {
    return '$value °C';
  }

  @override
  String messwertBlutzuckerValue(int value) {
    return '$value mg/dL';
  }

  @override
  String messwertBlutdruckValue(int systolisch, int diastolisch) {
    return '$systolisch/$diastolisch mmHg';
  }

  @override
  String messwertHerzfrequenzValue(int value) {
    return '$value /min';
  }

  @override
  String get messwertInvalid => 'Bitte einen gültigen Wert eingeben.';

  @override
  String get messwertBloodPressureInvalid =>
      'Systolisch muss größer als diastolisch sein.';

  @override
  String get noteLabel => 'Notiz';

  @override
  String get noteOptionalLabel => 'Notiz (optional)';

  @override
  String get notizErfassenButton => 'Notiz erfassen';

  @override
  String get notizErfassenTitle => 'Notiz erfassen';

  @override
  String get notizEmptyInvalid => 'Bitte eine Notiz eingeben.';

  @override
  String get notizenTitle => 'Notizen';

  @override
  String get notizenEmpty => 'Noch keine Notizen';

  @override
  String eventMesswert(String typ, String value) {
    return '$typ: $value';
  }

  @override
  String eventNotiz(String text) {
    return 'Notiz: $text';
  }

  @override
  String versionWithBuild(String version, String build) {
    return '$version (Build $build)';
  }

  @override
  String get vorbehandlungTitle => 'Vorbehandlung';

  @override
  String get vorbehandlungErfassen => 'Vorbehandlung erfassen';

  @override
  String vorbehandlungSchritt(int step, int count) {
    return 'Schritt $step von $count';
  }

  @override
  String get vorbehandlungFrage =>
      'Lief die Reanimation schon vor der Übernahme?';

  @override
  String get vorbehandlungJa => 'Ja';

  @override
  String get vorbehandlungNein => 'Nein';

  @override
  String get vorbehandlungLaufzeitLabel => 'Lief bei Übernahme seit';

  @override
  String vorbehandlungLaufzeitChip(int minutes) {
    return '$minutes min';
  }

  @override
  String get vorbehandlungLaufzeitMinuten => 'Eigener Wert (Minuten)';

  @override
  String get vorbehandlungLaufzeitInvalid =>
      'Bitte eine ganze Zahl an Minuten eingeben.';

  @override
  String get vorbehandlungStartzeitWaehlen => 'Startzeit wählen';

  @override
  String vorbehandlungStartzeitValue(String time) {
    return 'Startzeit: $time Uhr';
  }

  @override
  String get vorbehandlungStartzeitNachUebernahme =>
      'Die Startzeit darf nicht nach der Übernahme liegen.';

  @override
  String get vorbehandlungSavedSnackbar => 'Vorbehandlung gespeichert';

  @override
  String get eventUebernahme => 'Übernahme';

  @override
  String get eventVorbehandlung => 'Vorbehandlung';

  @override
  String get vorbehandlungCountsLabel => 'Vor der Übernahme gegeben';

  @override
  String get vorbehandlungSchocksLabel => 'Schocks';

  @override
  String get vorbehandlungAdrenalinLabel => 'Adrenalin';

  @override
  String get vorbehandlungAmiodaronLabel => 'Amiodaron';

  @override
  String vorbehandlungAnzahlMehr(String label) {
    return '$label erhöhen';
  }

  @override
  String vorbehandlungAnzahlWeniger(String label) {
    return '$label verringern';
  }

  @override
  String get vorbehandlungNotizLabel => 'Notiz (optional)';

  @override
  String protokollVorbehandlungDetail(
    int schocks,
    int adrenalin,
    int amiodaron,
  ) {
    return 'Schocks: $schocks · Adrenalin: $adrenalin · Amiodaron: $amiodaron';
  }

  @override
  String adrenalinVorbehandlung(int count) {
    return '$count × vor Übernahme';
  }

  @override
  String get tutorialTitle => 'Anleitung';

  @override
  String get tutorialSkip => 'Überspringen';

  @override
  String get tutorialNext => 'Weiter';

  @override
  String get tutorialDone => 'Fertig';

  @override
  String get tutorialLater => 'Später';

  @override
  String tutorialPageIndicator(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String get tutorialWelcomeTitle => 'Willkommen bei HP-CPR';

  @override
  String get tutorialWelcomeBody =>
      'Die App unterstützt den Zeitnehmer bei der Reanimation: Sie zeigt, was wann fällig ist, und führt das Protokoll.';

  @override
  String get tutorialStartTitle => 'Fall starten';

  @override
  String get tutorialStartBody =>
      '„Jetzt starten“ bei der ersten Thoraxkompression tippen. Je nach Leitlinie stehen zwei Profile zur Auswahl: ERC 2025 und AHA 2025.';

  @override
  String get tutorialVorbehandlungTitle => 'Vorbehandlung nachtragen';

  @override
  String get tutorialVorbehandlungBody =>
      'Lief die Reanimation schon vor der Übernahme, lassen sich bereits gegebene Schocks, Adrenalin- und Amiodaron-Gaben mit „Vorbehandlung erfassen“ als Anzahl nachtragen.';

  @override
  String get tutorialDruckphaseTitle => 'Druckphase und Analyse';

  @override
  String get tutorialDruckphaseBody =>
      'Der Timer zählt die 2 Minuten der Druckphase herunter. Ist die Analyse fällig, führt „Analyse starten“ durch die Rhythmusanalyse und einen möglichen Schock. Fällige Aktionen werden hervorgehoben und vibrieren.';

  @override
  String get tutorialMedikamenteTitle => 'Medikamente';

  @override
  String get tutorialMedikamenteBody =>
      'Die Karten für Adrenalin und Amiodaron zeigen, wann eine Gabe fällig ist. „Gabe erfassen“ dokumentiert sie mit einem Tipp, „Rückgängig“ nimmt sie direkt wieder zurück.';

  @override
  String get tutorialAktionenTitle => 'Aktionen und Protokoll';

  @override
  String get tutorialAktionenBody =>
      'Unter „Aktionen“ lassen sich Schocks, Notizen und Messwerte erfassen und die Druckphase neu starten. Das Protokoll zeichnet alles mit Zeit auf, Einträge können korrigiert werden.';

  @override
  String get tutorialEndTitle => 'Fall beenden';

  @override
  String get tutorialEndBody =>
      '„Fall beenden“ unter „Aktionen“ schließt den Fall ab und zeigt eine Zusammenfassung. Abgeschlossene Fälle stehen im Einsatzlog im Menü.';

  @override
  String get tutorialDemoTitle => 'Gefahrlos ausprobieren';

  @override
  String get tutorialDemoBody =>
      'Im Demo-Fall lässt sich die Zeit vorspulen. So können alle Abläufe ohne Patient geübt werden.';

  @override
  String get tutorialDemoActiveCaseBody =>
      'Im Demo-Modus lässt sich die Zeit vorspulen. Ein Demo-Fall kann gestartet werden, sobald der laufende Reanimationsfall beendet ist.';

  @override
  String get tutorialStartDemoButton => 'Demo-Fall starten';

  @override
  String get installMenuEntry => 'App installieren';

  @override
  String get installButton => 'App installieren';

  @override
  String get installDialogClose => 'Schließen';

  @override
  String get installChromiumTitle => 'App installieren';

  @override
  String get installChromiumIntro =>
      'Der Browser bietet die Installation gerade nicht automatisch an. Sie lässt sich über den Browser selbst starten:';

  @override
  String get installChromiumStepComputer =>
      'Am Computer: Symbol „Installieren“ in der Adressleiste wählen oder im Browsermenü „App installieren“ bzw. „Diese Website als App installieren“.';

  @override
  String get installChromiumStepAndroid =>
      'Auf Android: Browsermenü (drei Punkte) öffnen und „App installieren“ oder „Zum Startbildschirm hinzufügen“ wählen.';

  @override
  String get installIosTitle => 'Zum Home-Bildschirm hinzufügen';

  @override
  String get installIosIntro =>
      'iOS bietet keine automatische Installation. So wird die App zum Home-Bildschirm hinzugefügt:';

  @override
  String get installIosStepShare =>
      'Im Browser das Teilen-Menü öffnen (Symbol mit Pfeil nach oben).';

  @override
  String get installIosStepAdd =>
      '„Zum Home-Bildschirm“ wählen. Fehlt der Eintrag, in der Liste nach unten scrollen.';

  @override
  String get installIosStepConfirm => 'Mit „Hinzufügen“ bestätigen.';

  @override
  String get tutorialInstallTitle => 'App installieren';

  @override
  String get tutorialInstallBody =>
      'Installiert öffnet sich HP-CPR wie eine normale App vom Startbildschirm oder aus dem Programmmenü, in einem eigenen Fenster ohne Browserleiste. Nach dem ersten Öffnen funktioniert sie auch ohne Internetverbindung.';

  @override
  String get tutorialInstallActiveCaseBody =>
      'Die Installation ist nach dem laufenden Reanimationsfall über „App installieren“ im Menü möglich.';

  @override
  String get updateNoticeMessage => 'Neue Version verfügbar';

  @override
  String get updateNoticeAction => 'Jetzt neu starten';
}
