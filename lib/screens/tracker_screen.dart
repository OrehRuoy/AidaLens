import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/pattern_models.dart';
import '../services/analytics_service.dart';
import '../services/review_prompt_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/stitch_grid_painter.dart';

class _StrokeChange {
  const _StrokeChange(this.cellIndex, this.wasCompleted);

  final int cellIndex;
  final bool wasCompleted;
}

/// 60fps zoomable Tap-to-Mark Progress Tracker with single-color spotlighting,
/// tap/drag marking, undo stack, and local persistence.
class TrackerScreen extends StatefulWidget {
  const TrackerScreen({
    super.key,
    required this.controller,
    required this.pattern,
    this.initialHighlightIndex,
  });

  final AppController controller;
  final CrossStitchPattern pattern;
  final int? initialHighlightIndex;

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  double _cellSize = 22.0;
  Offset _offset = const Offset(20, 20);
  bool _initializedViewport = false;
  bool _markMode = true;
  bool _showSymbols = true;
  int? _highlightedPaletteIndex;
  int _paintRevision = 0;

  // Multi-touch scale / pan tracking
  double _scaleStartCellSize = 22.0;
  Offset _scaleStartFocal = Offset.zero;
  Offset _scaleStartOffset = Offset.zero;
  bool _isTwoFingerGesture = false;

  // Drag-to-mark stroke tracking + undo history
  bool? _dragTargetMarkState;
  List<_StrokeChange>? _activeStroke;
  final List<List<_StrokeChange>> _undoStack = [];

  @override
  void initState() {
    super.initState();
    _highlightedPaletteIndex = widget.initialHighlightIndex;
  }

  void _fitToViewport(Size size) {
    final pat = widget.pattern;
    final fit = math.min(
      (size.width - 28) / pat.width,
      (size.height - 28) / pat.height,
    );
    // Start comfortably zoomed in so symbols are crisp on medium/large charts
    _cellSize = math.max(fit, 16.0).clamp(4.0, 44.0);
    final gridW = pat.width * _cellSize;
    final gridH = pat.height * _cellSize;
    _offset = Offset(
      gridW < size.width ? (size.width - gridW) * 0.5 : 14.0,
      gridH < size.height ? (size.height - gridH) * 0.5 : 14.0,
    );
    _initializedViewport = true;
  }

  int? _hitTestCell(Offset localPos) {
    final gx = ((localPos.dx - _offset.dx) / _cellSize).floor();
    final gy = ((localPos.dy - _offset.dy) / _cellSize).floor();
    final pat = widget.pattern;
    if (gx < 0 || gx >= pat.width || gy < 0 || gy >= pat.height) return null;
    final idx = gy * pat.width + gx;
    if (pat.grid[idx] < 0) return null;
    if (_highlightedPaletteIndex != null &&
        pat.grid[idx] != _highlightedPaletteIndex) {
      return null;
    }
    return idx;
  }

  void _applyMarkAt(Offset localPos, {required bool startStroke}) {
    final idx = _hitTestCell(localPos);
    if (idx == null) return;
    final pat = widget.pattern;
    final currentlyDone = pat.completedStitches.contains(idx);
    final target = startStroke ? !currentlyDone : (_dragTargetMarkState ?? true);
    _dragTargetMarkState = target;

    if (currentlyDone == target) return;
    setState(() {
      if (target) {
        pat.completedStitches.add(idx);
      } else {
        pat.completedStitches.remove(idx);
      }
      _activeStroke?.add(_StrokeChange(idx, currentlyDone));
      _paintRevision++;
    });
  }

  Future<void> _finishStroke() async {
    final stroke = _activeStroke;
    _activeStroke = null;
    _dragTargetMarkState = null;
    if (stroke != null && stroke.isNotEmpty) {
      _undoStack.add(stroke);
      if (_undoStack.length > 50) _undoStack.removeAt(0);
      await widget.controller.persistProgress();
      final totalDone = widget.pattern.completedCount;
      await AnalyticsService.logStitchMarked(totalCompleted: totalDone);
      final newlyMarked = stroke.where((ch) => !ch.wasCompleted).length;
      await ReviewPromptService.instance.recordStitchesMarked(newlyMarked);
    }
  }

  Future<void> _undoLastStroke() async {
    if (_undoStack.isEmpty) return;
    final stroke = _undoStack.removeLast();
    final pat = widget.pattern;
    setState(() {
      for (final ch in stroke.reversed) {
        if (ch.wasCompleted) {
          pat.completedStitches.add(ch.cellIndex);
        } else {
          pat.completedStitches.remove(ch.cellIndex);
        }
      }
      _paintRevision++;
    });
    await widget.controller.persistProgress();
  }

  void _zoomBy(double factor, Size viewport) {
    final center = Offset(viewport.width * 0.5, viewport.height * 0.5);
    final nextCell = (_cellSize * factor).clamp(4.0, 56.0);
    final ratio = nextCell / _cellSize;
    setState(() {
      _offset = center - (center - _offset) * ratio;
      _cellSize = nextCell;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final pat = widget.pattern;
    final pct = (pat.progressFraction * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pat.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '${l10n.progressDone(pct)}  •  ${l10n.stitchesRemaining(pat.remainingCount)}',
              style: AppTheme.tabular(
                TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _undoStack.isEmpty ? null : _undoLastStroke,
            tooltip: l10n.undoAction,
            icon: const Icon(Icons.undo_rounded),
          ),
          IconButton(
            onPressed: () => setState(() => _showSymbols = !_showSymbols),
            tooltip: l10n.showSymbols,
            icon: Icon(
              _showSymbols
                  ? Icons.category_rounded
                  : Icons.category_outlined,
              color: _showSymbols ? scheme.primary : null,
            ),
          ),
          IconButton(
            onPressed: widget.controller.toggleNightMode,
            tooltip: l10n.nightModeTooltip,
            icon: Icon(
              widget.controller.warmNightMode
                  ? Icons.wb_sunny_outlined
                  : Icons.nights_stay_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: pat.progressFraction,
              minHeight: 4,
              backgroundColor: scheme.outline.withValues(alpha: 0.4),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final viewport = constraints.biggest;
                  if (!_initializedViewport && viewport.width > 0) {
                    _fitToViewport(viewport);
                  }
                  return Stack(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: (details) {
                          if (!_markMode) return;
                          _activeStroke = [];
                          _applyMarkAt(details.localPosition, startStroke: true);
                          _finishStroke();
                        },
                        onScaleStart: (details) {
                          _isTwoFingerGesture = details.pointerCount >= 2;
                          _scaleStartCellSize = _cellSize;
                          _scaleStartFocal = details.localFocalPoint;
                          _scaleStartOffset = _offset;
                          if (!_isTwoFingerGesture && _markMode) {
                            _activeStroke = [];
                            _applyMarkAt(
                              details.localFocalPoint,
                              startStroke: true,
                            );
                          }
                        },
                        onScaleUpdate: (details) {
                          if (details.pointerCount >= 2 || !_markMode) {
                            _isTwoFingerGesture = true;
                            final nextCell = (_scaleStartCellSize * details.scale)
                                .clamp(4.0, 56.0);
                            final ratio = nextCell / _scaleStartCellSize;
                            final focalDelta =
                                details.localFocalPoint - _scaleStartFocal;
                            setState(() {
                              _cellSize = nextCell;
                              _offset = _scaleStartFocal -
                                  (_scaleStartFocal - _scaleStartOffset) * ratio +
                                  focalDelta;
                            });
                          } else {
                            _applyMarkAt(
                              details.localFocalPoint,
                              startStroke: false,
                            );
                          }
                        },
                        onScaleEnd: (_) {
                          if (!_isTwoFingerGesture && _markMode) {
                            _finishStroke();
                          }
                          _isTwoFingerGesture = false;
                        },
                        child: CustomPaint(
                          size: viewport,
                          painter: StitchGridPainter(
                            pattern: pat,
                            cellSize: _cellSize,
                            offset: _offset,
                            highlightedPaletteIndex: _highlightedPaletteIndex,
                            showSymbols: _showSymbols,
                            warmNightMode: widget.controller.warmNightMode,
                            revision: _paintRevision,
                          ),
                        ),
                      ),
                      // Mode pill (Mark / Pan) top-left
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Container(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest
                                .withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: scheme.outline),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ModeChip(
                                icon: Icons.edit_outlined,
                                label: l10n.markMode,
                                selected: _markMode,
                                onTap: () => setState(() => _markMode = true),
                              ),
                              _ModeChip(
                                icon: Icons.pan_tool_outlined,
                                label: l10n.panMode,
                                selected: !_markMode,
                                onTap: () => setState(() => _markMode = false),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Zoom controls top-right
                      Positioned(
                        right: 12,
                        top: 12,
                        child: Container(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest
                                .withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: scheme.outline),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _zoomBy(1.28, viewport),
                                icon: const Icon(Icons.add_rounded),
                              ),
                              const SizedBox(width: 28, child: Divider(height: 1)),
                              IconButton(
                                onPressed: () => _zoomBy(0.78, viewport),
                                icon: const Icon(Icons.remove_rounded),
                              ),
                              const SizedBox(width: 28, child: Divider(height: 1)),
                              IconButton(
                                onPressed: () => setState(
                                  () => _fitToViewport(viewport),
                                ),
                                icon: const Icon(Icons.fit_screen_outlined),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            // Single-color highlight bar
            Container(
              height: 82,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                border: Border(top: BorderSide(color: scheme.outline)),
              ),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                scrollDirection: Axis.horizontal,
                itemCount: pat.palette.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    final selected = _highlightedPaletteIndex == null;
                    return InkWell(
                      onTap: () =>
                          setState(() => _highlightedPaletteIndex = null),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? scheme.primary
                              : scheme.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? scheme.primary : scheme.outline,
                          ),
                        ),
                        child: Text(
                          l10n.allColors,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? scheme.onPrimary
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    );
                  }

                  final entry = pat.palette[i - 1];
                  final selected = _highlightedPaletteIndex == entry.index;
                  final done = pat.completedForColor(entry.index);
                  return InkWell(
                    onTap: () => setState(() {
                      _highlightedPaletteIndex = selected ? null : entry.index;
                    }),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? scheme.primaryContainer
                            : scheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? scheme.primary : scheme.outline,
                          width: selected ? 1.8 : 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ThreadSymbolBadge(
                            symbolId: entry.symbolId,
                            thread: entry.thread,
                            size: 32,
                          ),
                          const SizedBox(width: 8),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.thread.code,
                                style: AppTheme.tabular(
                                  TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                              Text(
                                '$done/${entry.stitchCount}',
                                style: AppTheme.tabular(
                                  TextStyle(
                                    fontSize: 11,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
