import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';
import 'package:high_performance_cpr/l10n/app_localizations.dart';
import 'package:high_performance_cpr/ui/format/wall_time_format.dart';
import 'package:high_performance_cpr/ui/layout/page_layout.dart';

/// The values of one save of the Vorbehandlung form.
///
class VorbehandlungEingabe {
  const VorbehandlungEingabe({
    required this.uebernahme,
    required this.laufzeitBeiUebernahme,
    this.vorbehandlung = Vorbehandlung.keine,
  });

  /// The wall-clock time the team took over.
  final DateTime uebernahme;

  /// How long the resuscitation had been running at the [uebernahme].
  final Duration laufzeitBeiUebernahme;

  /// The counts given before the Übernahme and the optional Notiz.
  final Vorbehandlung vorbehandlung;
}

/// Opens the Vorbehandlung form prefilled from [snapshot].
Future<VorbehandlungEingabe?> showVorbehandlungDialog(
  BuildContext context, {
  required ReanimationsfallSnapshot snapshot,
}) {
  return showDialog<VorbehandlungEingabe>(
    context: context,
    builder: (_) => VorbehandlungDialog(
      uebernahme: snapshot.uebernahme,
      laufzeitBeiUebernahme: snapshot.laufzeitBeiUebernahme,
      vorbehandlung: snapshot.vorbehandlung,
    ),
  );
}

/// The Vorbehandlung form as a stepper: whether the resuscitation was already
/// running at the Übernahme, then how long, then the counts and the Notiz. "Nein" saves no Vorbehandlung at once.
///
/// The duration is relative to the Übernahme, not to now. It is chosen from
/// presets, typed in minutes, or derived from a Startzeit picked as a clock
/// time. The Übernahme stays as
/// recorded; the form blocks a Startzeit after it.
class VorbehandlungDialog extends StatefulWidget {
  const VorbehandlungDialog({
    super.key,
    required this.uebernahme,
    required this.laufzeitBeiUebernahme,
    this.vorbehandlung = Vorbehandlung.keine,
  });

  final DateTime uebernahme;
  final Duration laufzeitBeiUebernahme;

  /// The counts and the Notiz the form starts with.
  final Vorbehandlung vorbehandlung;

  /// The "Lief bei Übernahme seit" presets in minutes.
  static const laufzeitPresets = [1, 2, 3, 5, 8, 10];

  /// The most Amiodaron Gaben the two-dose limit allows.
  static const amiodaronMaximum = 2;

  @override
  State<VorbehandlungDialog> createState() => _VorbehandlungDialogState();
}

enum _Schritt { frage, laufzeit, anzahlen }

class _VorbehandlungDialogState extends State<VorbehandlungDialog> {
  _Schritt _schritt = _Schritt.frage;
  late final DateTime _uebernahme = widget.uebernahme;
  late Duration _laufzeit = widget.laufzeitBeiUebernahme;
  late final TextEditingController _minutenController = TextEditingController(
    text: _isCustomMinutes(_laufzeit) ? '${_laufzeit.inMinutes}' : '',
  );
  bool _minutenUngueltig = false;
  late int _schocks = widget.vorbehandlung.schocks;
  late int _adrenalin = widget.vorbehandlung.adrenalin;
  late int _amiodaron = widget.vorbehandlung.amiodaron;
  late final TextEditingController _notizController = TextEditingController(
    text: widget.vorbehandlung.notiz ?? '',
  );

  @override
  void dispose() {
    _minutenController.dispose();
    _notizController.dispose();
    super.dispose();
  }

  static bool _isCustomMinutes(Duration laufzeit) =>
      laufzeit > Duration.zero &&
      laufzeit.inSeconds % 60 == 0 &&
      !VorbehandlungDialog.laufzeitPresets.contains(laufzeit.inMinutes);

  DateTime get _startzeit => _uebernahme.subtract(_laufzeit);

  String? _fehler(AppLocalizations l10n) {
    if (_laufzeit.isNegative) {
      return l10n.vorbehandlungStartzeitNachUebernahme;
    }
    return null;
  }

  void _selectPreset(int minutes) {
    setState(() {
      _laufzeit = Duration(minutes: minutes);
      _minutenController.clear();
      _minutenUngueltig = false;
    });
  }

  void _onMinutenChanged(String text) {
    final minutes = int.tryParse(text.trim());
    setState(() {
      _minutenUngueltig = text.trim().isNotEmpty && minutes == null;
      if (minutes != null) _laufzeit = Duration(minutes: minutes);
    });
  }

  Future<void> _pickStartzeit() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startzeit),
    );
    if (time == null || !mounted) return;
    final startzeit = _closestDateTime(time, _uebernahme);
    setState(() {
      _laufzeit = _uebernahme.difference(startzeit);
      _minutenController.clear();
      _minutenUngueltig = false;
    });
  }

  /// The instant with the clock [time] closest to [reference], so a pick
  /// across midnight lands on the neighbouring day.
  static DateTime _closestDateTime(TimeOfDay time, DateTime reference) {
    DateTime onDay(int dayOffset) => DateTime(
      reference.year,
      reference.month,
      reference.day + dayOffset,
      time.hour,
      time.minute,
    );
    final candidates = [onDay(-1), onDay(0), onDay(1)];
    candidates.sort(
      (a, b) => a
          .difference(reference)
          .abs()
          .compareTo(b.difference(reference).abs()),
    );
    return candidates.first;
  }

  /// Whether the form starts from a recorded Vorbehandlung with values.
  bool get _hatVorbehandlung =>
      widget.laufzeitBeiUebernahme > Duration.zero ||
      !widget.vorbehandlung.istLeer;

  /// Saves that the resuscitation started with the Übernahme.
  void _saveKeine() {
    Navigator.of(context).pop(
      VorbehandlungEingabe(
        uebernahme: _uebernahme,
        laufzeitBeiUebernahme: Duration.zero,
      ),
    );
  }

  void _goTo(_Schritt schritt) => setState(() => _schritt = schritt);

  void _save() {
    final notiz = _notizController.text.trim();
    Navigator.of(context).pop(
      VorbehandlungEingabe(
        uebernahme: _uebernahme,
        laufzeitBeiUebernahme: _laufzeit,
        vorbehandlung: Vorbehandlung(
          schocks: _schocks,
          adrenalin: _adrenalin,
          amiodaron: _amiodaron,
          notiz: notiz.isEmpty ? null : notiz,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
    );

    return AlertDialog(
      scrollable: true,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.vorbehandlungTitle),
          const SizedBox(height: PageLayout.space4),
          Text(
            l10n.vorbehandlungSchritt(
              _schritt.index + 1,
              _Schritt.values.length,
            ),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      content: switch (_schritt) {
        _Schritt.frage => _buildFrage(l10n, theme),
        _Schritt.laufzeit => _buildLaufzeit(l10n, theme, labelStyle),
        _Schritt.anzahlen => _buildAnzahlen(l10n, labelStyle),
      },
      actions: switch (_schritt) {
        _Schritt.frage => [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancelButton),
          ),
        ],
        _Schritt.laufzeit => [
          TextButton(
            onPressed: () => _goTo(_Schritt.frage),
            child: Text(l10n.backButton),
          ),
          FilledButton(
            onPressed: _fehler(l10n) == null && !_minutenUngueltig
                ? () => _goTo(_Schritt.anzahlen)
                : null,
            child: Text(l10n.nextButton),
          ),
        ],
        _Schritt.anzahlen => [
          TextButton(
            onPressed: () => _goTo(_Schritt.laufzeit),
            child: Text(l10n.backButton),
          ),
          FilledButton(onPressed: _save, child: Text(l10n.saveButton)),
        ],
      },
    );
  }

  Widget _buildFrage(AppLocalizations l10n, ThemeData theme) {
    final buttonSize = Size.fromHeight(PageLayout.touchTargetSize);
    final ja = Text(l10n.vorbehandlungJa);
    final nein = Text(l10n.vorbehandlungNein);
    void onJa() => _goTo(_Schritt.laufzeit);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.vorbehandlungFrage, style: theme.textTheme.bodyLarge),
        const SizedBox(height: PageLayout.space16),
        // A recorded Vorbehandlung keeps "Ja" as the emphasized answer.
        if (_hatVorbehandlung)
          FilledButton(
            key: const ValueKey('vorbehandlung-ja'),
            style: FilledButton.styleFrom(minimumSize: buttonSize),
            onPressed: onJa,
            child: ja,
          )
        else
          OutlinedButton(
            key: const ValueKey('vorbehandlung-ja'),
            style: OutlinedButton.styleFrom(minimumSize: buttonSize),
            onPressed: onJa,
            child: ja,
          ),
        const SizedBox(height: PageLayout.space8),
        OutlinedButton(
          key: const ValueKey('vorbehandlung-nein'),
          style: OutlinedButton.styleFrom(minimumSize: buttonSize),
          onPressed: _saveKeine,
          child: nein,
        ),
      ],
    );
  }

  Widget _buildLaufzeit(
    AppLocalizations l10n,
    ThemeData theme,
    TextStyle? labelStyle,
  ) {
    final fehler = _fehler(l10n);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.vorbehandlungLaufzeitLabel, style: labelStyle),
        const SizedBox(height: PageLayout.space8),
        Wrap(
          spacing: PageLayout.space8,
          runSpacing: PageLayout.space8,
          children: [
            for (final minutes in VorbehandlungDialog.laufzeitPresets)
              ChoiceChip(
                label: Text(l10n.vorbehandlungLaufzeitChip(minutes)),
                selected:
                    _minutenController.text.isEmpty &&
                    _laufzeit == Duration(minutes: minutes),
                onSelected: (_) => _selectPreset(minutes),
              ),
          ],
        ),
        const SizedBox(height: PageLayout.space12),
        TextField(
          key: const ValueKey('vorbehandlung-laufzeit-minuten'),
          controller: _minutenController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.vorbehandlungLaufzeitMinuten,
            errorText: _minutenUngueltig
                ? l10n.vorbehandlungLaufzeitInvalid
                : null,
          ),
          onChanged: _onMinutenChanged,
        ),
        const SizedBox(height: PageLayout.space12),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.vorbehandlungStartzeitValue(formatWallTime(_startzeit)),
                style: theme.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(width: PageLayout.space8),
            TextButton.icon(
              onPressed: _pickStartzeit,
              icon: const Icon(Icons.schedule),
              label: Text(l10n.vorbehandlungStartzeitWaehlen),
            ),
          ],
        ),
        if (fehler != null) ...[
          const SizedBox(height: PageLayout.space12),
          Text(
            fehler,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAnzahlen(AppLocalizations l10n, TextStyle? labelStyle) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.vorbehandlungCountsLabel, style: labelStyle),
        _AnzahlZeile(
          keyPrefix: 'vorbehandlung-schocks',
          label: l10n.vorbehandlungSchocksLabel,
          wert: _schocks,
          onChanged: (wert) => setState(() => _schocks = wert),
        ),
        _AnzahlZeile(
          keyPrefix: 'vorbehandlung-adrenalin',
          label: l10n.vorbehandlungAdrenalinLabel,
          wert: _adrenalin,
          onChanged: (wert) => setState(() => _adrenalin = wert),
        ),
        _AnzahlZeile(
          keyPrefix: 'vorbehandlung-amiodaron',
          label: l10n.vorbehandlungAmiodaronLabel,
          wert: _amiodaron,
          maximum: VorbehandlungDialog.amiodaronMaximum,
          onChanged: (wert) => setState(() => _amiodaron = wert),
        ),
        const SizedBox(height: PageLayout.space12),
        TextField(
          key: const ValueKey('vorbehandlung-notiz'),
          controller: _notizController,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.vorbehandlungNotizLabel),
        ),
      ],
    );
  }
}

/// One count with a minus and a plus button.
class _AnzahlZeile extends StatelessWidget {
  const _AnzahlZeile({
    required this.keyPrefix,
    required this.label,
    required this.wert,
    required this.onChanged,
    this.maximum,
  });

  final String keyPrefix;
  final String label;
  final int wert;
  final int? maximum;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
        IconButton(
          key: ValueKey('$keyPrefix-weniger'),
          tooltip: l10n.vorbehandlungAnzahlWeniger(label),
          icon: const Icon(Icons.remove),
          onPressed: wert > 0 ? () => onChanged(wert - 1) : null,
        ),
        SizedBox(
          width: PageLayout.touchTargetSize,
          child: Text(
            '$wert',
            key: ValueKey('$keyPrefix-wert'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton(
          key: ValueKey('$keyPrefix-mehr'),
          tooltip: l10n.vorbehandlungAnzahlMehr(label),
          icon: const Icon(Icons.add),
          onPressed: maximum == null || wert < maximum!
              ? () => onChanged(wert + 1)
              : null,
        ),
      ],
    );
  }
}
