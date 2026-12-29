import 'package:flutter/material.dart';

import '../engine/fabric_calculator.dart';
import '../l10n/app_localizations.dart';
import '../models/pattern_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/stitch_grid_painter.dart';

class SkeinListScreen extends StatefulWidget {
  const SkeinListScreen({
    super.key,
    required this.controller,
    required this.pattern,
  });

  final AppController controller;
  final CrossStitchPattern pattern;

  @override
  State<SkeinListScreen> createState() => _SkeinListScreenState();
}

class _SkeinListScreenState extends State<SkeinListScreen> {
  Future<void> _toggleChecked(String code) async {
    setState(() {
      if (widget.pattern.checkedShoppingCodes.contains(code)) {
        widget.pattern.checkedShoppingCodes.remove(code);
      } else {
        widget.pattern.checkedShoppingCodes.add(code);
      }
    });
    await widget.controller.persistProgress();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tablet = AppTheme.isTablet(context);

    final requirements = FabricCalculator.calculateSkeins(
      palette: widget.pattern.palette,
      fabricCount: widget.pattern.fabricCount,
    );
    final totalSkeins = FabricCalculator.totalSkeins(requirements);
    final checkedCount = widget.pattern.checkedShoppingCodes.length;
    final progress = requirements.isEmpty
        ? 0.0
        : (checkedCount / requirements.length).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.skeinListTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: tablet ? 780 : double.infinity),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.totalSkeinsSummary(
                                    totalSkeins,
                                    requirements.length,
                                  ),
                                  style: AppTheme.tabular(
                                    text.titleLarge ?? const TextStyle(),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  widget.pattern.fabricCount.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor: scheme.outline.withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.checkedProgress(
                              checkedCount,
                              requirements.length,
                            ),
                            style: AppTheme.tabular(
                              text.bodyMedium ?? const TextStyle(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: requirements.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final req = requirements[index];
                      final thread = req.entry.thread;
                      final checked = widget.pattern.checkedShoppingCodes
                          .contains(thread.code);
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _toggleChecked(thread.code),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: checked,
                                  onChanged: (_) => _toggleChecked(thread.code),
                                ),
                                const SizedBox(width: 6),
                                ThreadSymbolBadge(
                                  symbolId: req.entry.symbolId,
                                  thread: thread,
                                  size: 34,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${widget.pattern.brand.displayName} ${thread.code}',
                                        style: AppTheme.tabular(
                                          (text.titleMedium ?? const TextStyle())
                                              .copyWith(
                                            decoration: checked
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${thread.name}  •  ${l10n.stitchesCount(req.entry.stitchCount)}',
                                        style: text.bodyMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: checked
                                        ? scheme.surface
                                        : scheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(10),
                                    border: checked
                                        ? Border.all(color: scheme.outline)
                                        : null,
                                  ),
                                  child: Text(
                                    l10n.skeinsNeeded(req.skeins),
                                    style: AppTheme.tabular(
                                      TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: checked
                                            ? scheme.onSurfaceVariant
                                            : scheme.secondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
