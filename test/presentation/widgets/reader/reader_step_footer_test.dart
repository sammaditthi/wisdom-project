import 'package:flutter/rendering.dart' show SelectedContent;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:the_wisdom_project/presentation/providers/reader_unit_provider.dart'
    show ReaderStep;
import 'package:the_wisdom_project/presentation/widgets/reader/reader_step_footer.dart';
import 'package:the_wisdom_project/presentation/widgets/reader/reader_step_target.dart'
    show ReaderStepTarget;

import '../../../helpers/pump_app.dart';
import '../../../helpers/test_view.dart';

// Pali names in Sinhala script; the app's English chrome words them
// "Previous: <name>" / "Next: <name>".
const _prevName = 'බ්රහ්මජාලසුත්තං';
const _nextName = 'අම්බට්ඨසුත්තං';
const _prevTooltip = 'Previous: $_prevName';
const _nextTooltip = 'Next: $_nextName';

ReaderStepTarget _target(ReaderStep step, String name, [VoidCallback? onTap]) =>
    (step: step, name: name, onTap: onTap ?? () {});

/// The pill that holds [label].
Finder _pill(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(OutlinedButton));

void main() {
  /// Pumps the footer in a column [width] wide, left-aligned.
  Future<void> pumpFooter(
    WidgetTester tester, {
    ReaderStepTarget? previous,
    ReaderStepTarget? next,
    double width = 800,
  }) async {
    await tester.pumpApp(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: ReaderStepFooter(previous: previous, next: next),
        ),
      ),
    );
  }

  final prev = _target(ReaderStep.previous, _prevName);
  final next = _target(ReaderStep.next, _nextName);

  group('layout', () {
    testWidgets('both fit: one line, previous at the start, next at the end', (
      tester,
    ) async {
      await pumpFooter(tester, previous: prev, next: next);

      final footer = tester.getRect(find.byType(ReaderStepFooter));
      final p = tester.getRect(_pill(_prevName));
      final n = tester.getRect(_pill(_nextName));

      expect(p.left, footer.left);
      expect(n.right, footer.right);
      // Same line: the pills share a top.
      expect(n.top, p.top);
      expect(n.left, greaterThan(p.right));
      // One size for both, though the names differ in length.
      expect(n.size, p.size);
    });

    testWidgets('short names: each pill a quarter of the row', (tester) async {
      // Both names fit well inside a quarter of 1600.
      tester.useWindow(const Size(1600, 600));
      await pumpFooter(tester, previous: prev, next: next, width: 1600);

      expect(tester.getSize(_pill(_prevName)).width, 1600 / 4);
      expect(tester.getSize(_pill(_nextName)).width, 1600 / 4);
    });

    testWidgets('narrow: next drops below previous and stays at the right', (
      tester,
    ) async {
      // Under 600 (40 × the name's 15px), the two stack.
      await pumpFooter(tester, previous: prev, next: next, width: 300);

      final footer = tester.getRect(find.byType(ReaderStepFooter));
      final p = tester.getRect(_pill(_prevName));
      final n = tester.getRect(_pill(_nextName));

      expect(p.left, footer.left);
      expect(n.top, greaterThanOrEqualTo(p.bottom));
      expect(tester.getTopRight(_pill(_nextName)).dx, footer.right);
    });

    testWidgets('only next: pinned to the right', (tester) async {
      await pumpFooter(tester, next: next);

      final footer = tester.getRect(find.byType(ReaderStepFooter));
      expect(find.text(_prevName), findsNothing);
      expect(tester.getTopRight(_pill(_nextName)).dx, footer.right);
    });

    testWidgets('only previous: at the left', (tester) async {
      await pumpFooter(tester, previous: prev);

      final footer = tester.getRect(find.byType(ReaderStepFooter));
      expect(find.text(_nextName), findsNothing);
      expect(tester.getTopLeft(_pill(_prevName)).dx, footer.left);
    });

    testWidgets('a missing side does not add a line: height is one pill', (
      tester,
    ) async {
      // The footer's height around its pill row.
      double chrome(String name) =>
          tester.getSize(find.byType(ReaderStepFooter)).height -
          tester.getSize(_pill(name)).height;

      await pumpFooter(tester, previous: prev, next: next);
      final oneLine = chrome(_nextName);

      // A lone next as wide as the row: the empty previous must not count a
      // gap and push it down a line. Narrower, it would fit either way.
      final wide = List.filled(6, _nextName).join();
      await pumpFooter(
        tester,
        next: _target(ReaderStep.next, wide),
        width: 300,
      );

      // Leaves less than the 16px gap beside it.
      expect(tester.getSize(_pill(wide)).width, greaterThan(300 - 16));
      expect(chrome(wide), oneLine);
    });

    testWidgets('a long name wraps at its spaces, both pills held to half', (
      tester,
    ) async {
      await pumpFooter(tester, previous: prev, next: next);
      final oneLine = tester.getSize(_pill(_prevName)).height;

      // Short words: the test font draws every letter a full em, so a
      // sutta name's one word would already be wider than half.
      final longName = List.filled(8, 'සුත්තං').join(' ');
      await pumpFooter(
        tester,
        previous: prev,
        next: _target(ReaderStep.next, longName),
      );

      final n = tester.getRect(_pill(longName));
      // Half the row less half the 16px gap.
      expect(n.width, (800 - 16) / 2);
      // Wrapped: taller than one line.
      expect(n.height, greaterThan(oneLine));
      // The short name's pill takes the long one's width and height.
      expect(tester.getSize(_pill(_prevName)), n.size);
      // Lines keep to the arrow's side: the end, for next.
      expect(tester.widget<Text>(find.text(longName)).textAlign, TextAlign.end);
    });

    testWidgets('a word too wide for half the row stacks the pills whole', (
      tester,
    ) async {
      final longWord = List.filled(2, _prevName).join();
      await pumpFooter(
        tester,
        previous: _target(ReaderStep.previous, longWord),
        next: next,
      );

      final footer = tester.getRect(find.byType(ReaderStepFooter));
      final p = tester.getRect(_pill(longWord));
      final n = tester.getRect(_pill(_nextName));
      // Wider than half: each takes the whole row, previous above next.
      expect(p.width, footer.width);
      expect(n.width, footer.width);
      expect(n.top, greaterThanOrEqualTo(p.bottom));
      // The word kept whole: one line, as tall as the short pill.
      expect(p.height, n.height);
    });

    testWidgets('a word wider than the column stays inside it', (tester) async {
      final longWord = List.filled(6, _prevName).join();
      await pumpFooter(
        tester,
        previous: _target(ReaderStep.previous, longWord),
        next: next,
        width: 300,
      );

      // A RenderFlex overflow would be reported as a test exception.
      expect(tester.takeException(), isNull);
      final footer = tester.getRect(find.byType(ReaderStepFooter));
      final pill = tester.getRect(_pill(longWord));
      expect(pill.left, footer.left);
      expect(pill.right, lessThanOrEqualTo(footer.right));
    });
  });

  group('taps', () {
    testWidgets('each pill calls its own onTap', (tester) async {
      final taps = <String>[];
      await pumpFooter(
        tester,
        previous: _target(ReaderStep.previous, _prevName, () => taps.add('p')),
        next: _target(ReaderStep.next, _nextName, () => taps.add('n')),
      );

      await tester.tap(_pill(_prevName));
      await tester.tap(_pill(_nextName));

      expect(taps, ['p', 'n']);
    });

    testWidgets('the arrows point outward: back on previous, forward on next', (
      tester,
    ) async {
      await pumpFooter(tester, previous: prev, next: next);

      expect(
        find.descendant(
          of: _pill(_prevName),
          matching: find.byIcon(Icons.arrow_back),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _pill(_nextName),
          matching: find.byIcon(Icons.arrow_forward),
        ),
        findsOneWidget,
      );
      // On the outer side: before the name on previous, after it on next.
      expect(
        tester.getCenter(find.byIcon(Icons.arrow_back)).dx,
        lessThan(tester.getRect(find.text(_prevName)).left),
      );
      expect(
        tester.getCenter(find.byIcon(Icons.arrow_forward)).dx,
        greaterThan(tester.getRect(find.text(_nextName)).right),
      );
    });
  });

  testWidgets('select all in the text leaves the pills out', (tester) async {
    SelectedContent? selected;
    await tester.pumpApp(
      SelectionArea(
        onSelectionChanged: (content) => selected = content,
        child: Column(
          children: [
            const Text('එවං මෙ සුතං'),
            ReaderStepFooter(previous: prev, next: next),
          ],
        ),
      ),
    );

    tester
        .state<SelectableRegionState>(find.byType(SelectableRegion))
        .selectAll(SelectionChangedCause.keyboard);
    await tester.pump();

    expect(selected?.plainText, 'එවං මෙ සුතං');
  });

  group('tooltip and semantics', () {
    testWidgets('tooltips say "Previous: name" and "Next: name"', (
      tester,
    ) async {
      await pumpFooter(tester, previous: prev, next: next);

      final messages = tester
          .widgetList<Tooltip>(find.byType(Tooltip))
          .map((t) => t.message)
          .toList();
      expect(messages, [_prevTooltip, _nextTooltip]);
    });

    testWidgets('a screen reader hears the tooltip once per button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpFooter(tester, previous: prev, next: next);

      // One node carries the words, and it is the button itself.
      for (final (label, words) in [
        (_prevName, _prevTooltip),
        (_nextName, _nextTooltip),
      ]) {
        final labelled = find.semantics.byLabel(words);
        expect(labelled, findsOneWidget, reason: words);
        expect(labelled, isSemantics(label: words, isButton: true));
        // The bare name is not announced as a second stop.
        expect(find.semantics.byLabel(label), findsNothing);
      }
      handle.dispose();
    });
  });
}
