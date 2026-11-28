import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/strength.dart';
import '../../../../core/utilities/units.dart';
import '../../../../shared/labels.dart';
import '../../../../shared/widgets/common.dart';

/// One set: index, previous values, weight and reps inputs and a done toggle.
/// Edits are written to the database (debounced) — no save button needed.
class SetRow extends StatefulWidget {
  const SetRow({
    super.key,
    required this.set,
    required this.index,
    required this.unit,
    required this.previous,
    required this.targetReps,
    required this.onChanged,
    required this.onToggle,
    required this.onCopyPrevious,
  });

  final WorkoutSet set;
  final int index;
  final WeightUnit unit;

  /// Matching set from the previous workout, if any.
  final WorkoutSet? previous;
  final int? targetReps;

  /// Weight is in kg.
  final void Function(double weightKg, int reps) onChanged;
  final void Function(bool completed, double weightKg, int reps) onToggle;
  final VoidCallback? onCopyPrevious;

  @override
  State<SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<SetRow> {
  late final TextEditingController _weight;
  late final TextEditingController _reps;
  final _weightFocus = FocusNode();
  final _repsFocus = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _weight = TextEditingController(text: _weightText(widget.set.weight));
    _reps = TextEditingController(text: _repsText(widget.set.reps));
    _weightFocus.addListener(() => _onFocus(_weightFocus, _weight));
    _repsFocus.addListener(() => _onFocus(_repsFocus, _reps));
  }

  void _onFocus(FocusNode node, TextEditingController c) {
    if (node.hasFocus) {
      c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
    } else {
      _flush();
    }
  }

  String _weightText(double kg) => kg <= 0 ? '' : displayWeight(kg, widget.unit);
  String _repsText(int r) => r <= 0 ? '' : '$r';

  @override
  void didUpdateWidget(covariant SetRow old) {
    super.didUpdateWidget(old);
    // Reflect external changes (copy previous, unit change) unless typing.
    if (!_weightFocus.hasFocus && _debounce?.isActive != true) {
      final t = _weightText(widget.set.weight);
      if ((parseDecimal(_weight.text) ?? 0) != (parseDecimal(t) ?? 0) ||
          old.unit != widget.unit) {
        _weight.text = t;
      }
    }
    if (!_repsFocus.hasFocus && _debounce?.isActive != true) {
      final t = _repsText(widget.set.reps);
      if (_reps.text != t) _reps.text = t;
    }
  }

  @override
  void dispose() {
    if (_debounce?.isActive == true) {
      _debounce!.cancel();
      _write();
    }
    _weight.dispose();
    _reps.dispose();
    _weightFocus.dispose();
    _repsFocus.dispose();
    super.dispose();
  }

  double get _weightKg => unitToKg((parseDecimal(_weight.text) ?? 0).clamp(0, 2000), widget.unit);
  int get _repsValue => (int.tryParse(_reps.text.trim()) ?? 0).clamp(0, 1000);

  void _changed() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _write);
  }

  void _flush() {
    if (_debounce?.isActive == true) {
      _debounce!.cancel();
      _write();
    }
  }

  void _write() => widget.onChanged(_weightKg, _repsValue);

  void _toggle() {
    _debounce?.cancel();
    var weight = _weightKg;
    var reps = _repsValue;
    if (!widget.set.completed) {
      // Use the hinted values when the fields were left empty.
      if (reps == 0) {
        reps = widget.previous?.reps ?? widget.targetReps ?? 0;
        if (reps > 0) _reps.text = '$reps';
      }
      if (_weight.text.trim().isEmpty && (widget.previous?.weight ?? 0) > 0) {
        weight = widget.previous!.weight;
        _weight.text = _weightText(weight);
      }
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    FocusScope.of(context).unfocus();
    widget.onToggle(!widget.set.completed, weight, reps);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final done = widget.set.completed;
    final prev = widget.previous;
    Trend? trend;
    if (done && prev != null && widget.set.reps > 0) {
      trend = compareSet(
          weight: widget.set.weight,
          reps: widget.set.reps,
          prevWeight: prev.weight,
          prevReps: prev.reps);
    }
    final fill = done ? colors.success.withValues(alpha: 0.10) : Colors.transparent;
    final inputStyle = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800);

    InputDecoration deco(String? hint) => InputDecoration(
          isDense: true,
          hintText: hint,
          hintStyle: inputStyle?.copyWith(color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45)),
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          fillColor: done ? colors.success.withValues(alpha: 0.10) : theme.colorScheme.surfaceContainerHigh,
        );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text('${widget.index + 1}',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800, color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            flex: 5,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: widget.onCopyPrevious,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        prev == null
                            ? '—'
                            : '${displayWeight(prev.weight, widget.unit)} × ${prev.reps}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (trend != null) ...[
                      const SizedBox(width: 4),
                      TrendBadge(trend: trend, compact: true),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 4,
            child: TextField(
              controller: _weight,
              focusNode: _weightFocus,
              textAlign: TextAlign.center,
              style: inputStyle,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d{0,4}([.,]\d{0,2})?')),
              ],
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _repsFocus.requestFocus(),
              decoration: deco(prev != null && prev.weight > 0
                  ? displayWeight(prev.weight, widget.unit)
                  : unitLabel(widget.unit)),
              onChanged: (_) => _changed(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text('×', style: theme.textTheme.titleMedium),
          ),
          Expanded(
            flex: 3,
            child: TextField(
              controller: _reps,
              focusNode: _repsFocus,
              textAlign: TextAlign.center,
              style: inputStyle,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _flush(),
              decoration: deco('${prev?.reps ?? widget.targetReps ?? context.l10n.repsShort}'),
              onChanged: (_) => _changed(),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 48,
            height: 48,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: IconButton.filled(
                key: ValueKey(done),
                style: IconButton.styleFrom(
                  backgroundColor: done ? colors.success : theme.colorScheme.surfaceContainerHighest,
                  foregroundColor: done ? Colors.black : theme.colorScheme.onSurfaceVariant,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                tooltip: done ? context.l10n.markNotDone : context.l10n.markDone,
                onPressed: _toggle,
                icon: const Icon(Icons.check_rounded, size: 26),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
