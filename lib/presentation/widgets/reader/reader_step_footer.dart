import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_typography.dart';
import '../../providers/reader_unit_provider.dart' show ReaderStep;
import 'reader_step_target.dart';

/// Previous and next after the text: a rule, then an outlined pill each at
/// the column's edges, a small Previous / Next over the name. The static
/// site's `.pager` draws the same.
class ReaderStepFooter extends StatelessWidget {
  const ReaderStepFooter({super.key, this.previous, this.next});

  /// Null at the corpus edge; that side is then left empty.
  final ReaderStepTarget? previous;
  final ReaderStepTarget? next;

  /// Narrower than this many of the name's size, a quarter of the row leaves
  /// too little for a name, so the two stack: 600px at the default size.
  static const double _stackBelowEms = 40;

  @override
  Widget build(BuildContext context) {
    final previous = this.previous;
    final next = this.next;
    final nameSize = context.typography.resultTitle.fontSize!;

    // Controls, not text: a selection running past the text's end leaves
    // them out.
    return SelectionContainer.disabled(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // M3's divider: 1px of outlineVariant.
          const Divider(height: 1),
          const SizedBox(height: 24),
          _StepRow(
            stackBelow:
                MediaQuery.textScalerOf(context).scale(nameSize) *
                _stackBelowEms,
            start: previous == null
                ? const SizedBox.shrink()
                : _StepPill(target: previous),
            end: next == null
                ? const SizedBox.shrink()
                : _StepPill(target: next),
          ),
        ],
      ),
    );
  }
}

/// One step: M3's outlined button, the arrow on the outer side.
class _StepPill extends StatelessWidget {
  const _StepPill({required this.target});

  final ReaderStepTarget target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typography = context.typography;
    final colors = Theme.of(context).colorScheme;
    final isPrevious = target.step == ReaderStep.previous;
    // The toolbar's words, said once. On the label, not left to the Tooltip:
    // its message lands on a node around the button, a second stop for a
    // screen reader.
    final tooltip = stepTooltip(l10n, target);

    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: OutlinedButton.icon(
        onPressed: target.onTap,
        iconAlignment: isPrevious ? IconAlignment.start : IconAlignment.end,
        icon: Icon(isPrevious ? Icons.arrow_back : Icons.arrow_forward),
        label: Semantics(
          label: tooltip,
          excludeSemantics: true,
          // Both lines keep to the arrow's side.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: isPrevious
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            children: [
              Text(
                isPrevious ? l10n.previous : l10n.next,
                style: typography.menuSectionLabel,
              ),
              const SizedBox(height: 2),
              Text(
                target.name,
                // As search results name a sutta.
                style: typography.resultTitle,
                textAlign: isPrevious ? TextAlign.start : TextAlign.end,
                textWidthBasis: TextWidthBasis.longestLine,
              ),
            ],
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.onSurface,
          iconColor: colors.onSurfaceVariant,
          iconSize: 24,
          // A pill sized to the other side's longer name: this name stays
          // by its arrow.
          alignment: isPrevious
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          // Desktop's default (compact) takes 8px off the top and bottom
          // padding.
          visualDensity: VisualDensity.standard,
          // 16 on the icon's side, M3's 24 on the text's.
          padding: isPrevious
              ? const EdgeInsetsDirectional.fromSTEB(16, 16, 24, 16)
              : const EdgeInsetsDirectional.fromSTEB(24, 16, 16, 16),
        ),
      ),
    );
  }
}

/// [start] and [end] at the row's two edges, one width and height for both:
/// the wider pill's own width, kept between a quarter and a half of the row,
/// and the taller one's height. A row narrower than [stackBelow] stacks them,
/// each its full width; so does a word too long for half the row, which
/// would otherwise break.
class _StepRow extends MultiChildRenderObjectWidget {
  _StepRow({
    required this.stackBelow,
    required Widget start,
    required Widget end,
  }) : super(children: [start, end]);

  final double stackBelow;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStepRow(Directionality.of(context), stackBelow);

  @override
  void updateRenderObject(BuildContext context, _RenderStepRow renderObject) {
    renderObject
      ..textDirection = Directionality.of(context)
      ..stackBelow = stackBelow;
  }
}

class _StepRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderStepRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _StepRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _StepRowParentData> {
  _RenderStepRow(this._textDirection, this._stackBelow);

  /// Between the two, side by side or stacked.
  static const double _gap = 16;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _stackBelow;
  set stackBelow(double value) {
    if (value == _stackBelow) return;
    _stackBelow = value;
    markNeedsLayout();
  }

  RenderBox get _start => firstChild!;
  RenderBox get _end => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StepRowParentData) {
      child.parentData = _StepRowParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _start.getMinIntrinsicWidth(double.infinity),
    _end.getMinIntrinsicWidth(double.infinity),
  );

  /// Side by side, both names on one line. An absent side is zero-wide and
  /// adds no gap.
  @override
  double computeMaxIntrinsicWidth(double height) {
    final start = _start.getMaxIntrinsicWidth(double.infinity);
    final end = _end.getMaxIntrinsicWidth(double.infinity);
    final widest = math.max(start, end);
    return start > 0 && end > 0 ? widest * 2 + _gap : widest;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final layout = _layout(constraints, ChildLayoutHelper.layoutChild);
    size = layout.size;
    (_start.parentData! as BoxParentData).offset = layout.start;
    (_end.parentData! as BoxParentData).offset = layout.end;
  }

  ({Size size, Offset start, Offset end}) _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final row = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    final half = (row - _gap) / 2;
    // A pill's min intrinsic width holds its longest word: wider than half
    // the row, the two stack so the word keeps whole. Only a word wider than
    // the row itself still breaks. Flutter measures a hyphenated run as one
    // word, so such a name can stack where it would have wrapped at a hyphen.
    bool tooLong(RenderBox child) =>
        child.getMinIntrinsicWidth(double.infinity) > half;

    if (row < _stackBelow || tooLong(_start) || tooLong(_end)) {
      final full = BoxConstraints.tightFor(width: row);
      final start = layoutChild(_start, full);
      final end = layoutChild(_end, full);
      // An absent side is zero-high and adds no gap.
      final gap = start.isEmpty || end.isEmpty ? 0.0 : _gap;
      final endTop = start.height + gap;
      return (
        size: constraints.constrain(Size(row, endTop + end.height)),
        start: Offset.zero,
        end: Offset(0, endTop),
      );
    }

    final width = clampDouble(
      math.max(
        _start.getMaxIntrinsicWidth(double.infinity),
        _end.getMaxIntrinsicWidth(double.infinity),
      ),
      row / 4,
      half,
    );
    // Each at its own height first, then both at the taller one's.
    final height = math.max(
      layoutChild(_start, BoxConstraints.tightFor(width: width)).height,
      layoutChild(_end, BoxConstraints.tightFor(width: width)).height,
    );
    final both = BoxConstraints.tightFor(width: width, height: height);
    layoutChild(_start, both);
    layoutChild(_end, both);
    final rtl = _textDirection == TextDirection.rtl;
    return (
      size: constraints.constrain(Size(row, height)),
      start: Offset(rtl ? row - width : 0, 0),
      end: Offset(rtl ? 0 : row - width, 0),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
