import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:high_performance_cpr/features/datenschutz/domain/datenschutz_markdown.dart';

void main() {
  group('parseDatenschutzMarkdown', () {
    test('parses headings and strips the bold markers around them', () {
      final blocks = parseDatenschutzMarkdown(
        '# **Titel**\n\n## **1. Abschnitt**\n',
      );

      expect(blocks.map((b) => b.headingLevel), [1, 2]);
      expect(blocks.map((b) => b.plainText), ['Titel', '1. Abschnitt']);
      expect(blocks.every((b) => b.spans.every((s) => s.bold)), isTrue);
    });

    test('joins the lines of a paragraph and splits on blank lines', () {
      final blocks = parseDatenschutzMarkdown('Eins\nzwei\n\nDrei\n');

      expect(blocks.map((b) => b.plainText), ['Eins zwei', 'Drei']);
      expect(blocks.any((b) => b.isHeading), isFalse);
    });

    test('parses bold spans inside a paragraph', () {
      final blocks = parseDatenschutzMarkdown('Ein **fetter** Text');

      expect(blocks.single.spans, const [
        DatenschutzSpan('Ein '),
        DatenschutzSpan('fetter', bold: true),
        DatenschutzSpan(' Text'),
      ]);
    });

    test('parses a whole bold paragraph', () {
      final blocks = parseDatenschutzMarkdown('**Alles fett.**');

      expect(blocks.single.spans, const [
        DatenschutzSpan('Alles fett.', bold: true),
      ]);
    });

    test('parses links and keeps the url', () {
      final blocks = parseDatenschutzMarkdown(
        'Siehe [GitHub](https://github.com) jetzt.',
      );

      expect(blocks.single.spans, const [
        DatenschutzSpan('Siehe '),
        DatenschutzSpan('GitHub', url: 'https://github.com'),
        DatenschutzSpan(' jetzt.'),
      ]);
    });

    test('parses a link inside a bold span as bold link', () {
      final blocks = parseDatenschutzMarkdown('**siehe [hier](https://a.de)**');

      expect(blocks.single.spans, const [
        DatenschutzSpan('siehe ', bold: true),
        DatenschutzSpan('hier', bold: true, url: 'https://a.de'),
      ]);
    });

    test('ignores empty input', () {
      expect(parseDatenschutzMarkdown(''), isEmpty);
      expect(parseDatenschutzMarkdown('\n\n'), isEmpty);
    });
  });

  // Reads the bundled files from disk, which the web test runner cannot.
  group('bundled Datenschutzerklärung', () {
    List<DatenschutzBlock> load(String name) =>
        parseDatenschutzMarkdown(File('assets/legal/$name').readAsStringSync());

    test('starts with the title and has the storage section', () {
      final blocks = load('datenschutz.md');
      final headings = blocks.where((b) => b.isHeading).toList();

      expect(headings.first.plainText, 'Datenschutzerklärung');
      expect(
        headings.map((b) => b.plainText),
        contains(endsWith('Daten auf Ihrem Gerät')),
      );
      expect(blocks.last.plainText, startsWith('Stand:'));
    });

    test('covers GitHub Pages, e-mail contact and Google Play', () {
      final text = load('datenschutz.md').map((b) => b.plainText).join('\n');

      expect(text, contains('GitHub Pages'));
      expect(text, contains('Cloudflare Email Routing'));
      expect(text, contains('GMX'));
      expect(text, contains('Google Play'));
    });

    test('contains no generator boilerplate and no private data', () {
      final text = load('datenschutz.md').map((b) => b.plainText).join('\n');

      for (final removed in [
        'Google Fonts',
        'Logfiles',
        'Newsletter',
        'Cookie-Banner',
        'Geschäftsleitung',
        'Art. 49',
        'Telefon',
      ]) {
        expect(text, isNot(contains(removed)), reason: removed);
      }
      expect(text, contains('hp-cpr@simonhauck.de'));
      expect(text, isNot(contains('@gmx')));
    });

    test('headings are numbered consecutively', () {
      final numbers = [
        for (final block in load('datenschutz.md'))
          if (block.headingLevel == 2)
            int.parse(block.plainText.split('.').first),
      ];

      expect(numbers, [for (var i = 1; i <= numbers.length; i++) i]);
    });
  }, skip: kIsWeb);
}
