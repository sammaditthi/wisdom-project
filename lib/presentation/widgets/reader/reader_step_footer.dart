import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/theme/app_typography.dart';
import '../../providers/reader_unit_provider.dart' show ReaderStep;
import 'reader_step_target.dart';

/// Previous and next after the text: a rule, then an outlined pill each at
/// the column's edges, the name in full. The static site's `.pager` draws
/// the same.
class ReaderStepFooter extends StatelessWidget {
  const ReaderStepFooter({super.key, this.previous, this.next});

  /// Null at the corpus edge; that side is then left empty.
  final ReaderStepTarget? previous;
  final ReaderStepTarget? next;

  /// A pill's widest, in its text size: a longer name wraps at its spaces
  /// rather than stretching the pill. The static site's `.pager a` copies it.
  static const double _maxPillEms = 16;

  @override
  Widget build(BuildContext context) {
    final previous = this.previous;
    final next = this.next;
    final fontSize =
        context.typography.treeNodeLabel.fontSize ?? AppFonts.treeFontSize;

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
          _EdgeWrap(
            maxChildWidth:
                MediaQuery.textScalerOf(context).scale(fontSize) * _maxPillEms,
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
    final ink = Theme.of(context).colorScheme.onSurface;
    final isPrevious = target.step == ReaderStep.previous;
    // The toolbar's words, said once. On the label, not left to the Tooltip:
    // its message lands on a node around the button, a second stop for a
    // screen reader.
    final tooltip = stepTooltip(AppLocalizations.of(context), target);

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
          // Wrapped lines keep to the arrow's side, and the pill hugs the
          // longest of them.
          child: Text(
            target.name,
            textAlign: isPrevious ? TextAlign.start : TextAlign.end,
            textWidthBasis: TextWidthBasis.longestLine,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          iconColor: ink,
          textStyle: context.typography.treeNodeLabel,
          // 48 tall: the touch target.
          minimumSize: const Size(0, 48),
          // Half the one-line height: a pill on one line, a rounded
          // rectangle when the name wraps.
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          // M3's 16 on the icon's side, 24 on the text's. The default pads
          // only for a leading icon. 10 above and below for wrapped lines.
          padding: isPrevious
              ? const EdgeInsetsDirectional.fromSTEB(16, 10, 24, 10)
              : const EdgeInsetsDirectional.fromSTEB(24, 10, 16, 10),
        ),
      ),
    );
  }
}

/// [start] and [end] at the row's two edges. When they don't fit side by
/// side, [end] drops to a line of its own and keeps to the end edge, which
/// [Wrap] can't do: it starts every line at the same edge.
///
/// Each is at most [maxChildWidth] wide, but never narrower than its longest
/// word: a name without spaces widens its pill rather than break. Only the
/// row's own width can break a word.
class _EdgeWrap extends MultiChildRenderObjectWidget {
  _EdgeWrap({
    required this.maxChildWidth,
    required Widget start,
    required Widget end,
  }) : super(children: [start, end]);

  final double maxChildWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEdgeWrap(Directionality.of(context), maxChildWidth);

  @override
  void updateRenderObject(BuildContext context, _RenderEdgeWrap renderObject) {
    renderObject
      ..textDirection = Directionality.of(context)
      ..maxChildWidth = maxChildWidth;
  }
}

class _EdgeWrapParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEdgeWrap extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EdgeWrapParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EdgeWrapParentData> {
  _RenderEdgeWrap(this._textDirection, this._maxChildWidth);

  /// Between the two on one line, and between the lines.
  static const double _gap = 16;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _maxChildWidth;
  set maxChildWidth(double value) {
    if (value == _maxChildWidth) return;
    _maxChildWidth = value;
    markNeedsLayout();
  }

  RenderBox get _start => firstChild!;
  RenderBox get _end => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EdgeWrapParentData) {
      child.parentData = _EdgeWrapParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _start.getMinIntrinsicWidth(double.infinity),
    _end.getMinIntrinsicWidth(double.infinity),
  );

  /// [_maxChildWidth], widened to [child]'s longest word.
  double _capOf(RenderBox child) =>
      math.max(_maxChildWidth, child.getMinIntrinsicWidth(double.infinity));

  /// Both sides on one line. An absent side is zero-wide and adds no gap.
  static double _rowWidth(double start, double end) =>
      start + (start > 0 && end > 0 ? _gap : 0) + end;

  @override
  double computeMaxIntrinsicWidth(double height) {
    double widest(RenderBox child) =>
        math.min(child.getMaxIntrinsicWidth(double.infinity), _capOf(child));
    return _rowWidth(widest(_start), widest(_end));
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
    BoxConstraints capped(RenderBox child) =>
        BoxConstraints(maxWidth: math.min(constraints.maxWidth, _capOf(child)));
    final start = layoutChild(_start, capped(_start));
    final end = layoutChild(_end, capped(_end));
    // The whole width when bounded, so [end] sits at the far edge.
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : _rowWidth(start.width, end.width);
    // An absent side is zero-sized and never pushes the other down.
    final oneLine =
        start.isEmpty || end.isEmpty || start.width + _gap + end.width <= width;
    final height = oneLine
        ? math.max(start.height, end.height)
        : start.height + _gap + end.height;
    final rtl = _textDirection == TextDirection.rtl;
    double atStart(Size child) => rtl ? width - child.width : 0;
    double atEnd(Size child) => rtl ? 0 : width - child.width;
    return (
      size: constraints.constrain(Size(width, height)),
      start: Offset(atStart(start), oneLine ? (height - start.height) / 2 : 0),
      end: Offset(
        atEnd(end),
        oneLine ? (height - end.height) / 2 : start.height + _gap,
      ),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
