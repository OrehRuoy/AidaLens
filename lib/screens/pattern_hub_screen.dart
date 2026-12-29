import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../engine/fabric_calculator.dart';
import '../l10n/app_localizations.dart';
import '../models/pattern_models.dart';
import '../pdf/pattern_pdf_exporter.dart';
import '../services/analytics_service.dart';
import '../services/review_prompt_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/step_progress_bar.dart';
import '../widgets/stitch_grid_painter.dart';
import 'skein_list_screen.dart';
import 'tracker_screen.dart';

class PatternHubScreen extends StatefulWidget {
  const PatternHubScreen({
    super.key,
    required this.controller,
    required this.pattern,
  });

  final AppController controller;
  final CrossStitchPattern pattern;

  @override
  State<PatternHubScreen> createState() => _PatternHubScreenState();
}

class _PatternHubScreenState extends State<PatternHubScreen> {
  bool _pdfColorMode = true;
  bool _exporting = false;

  Future<void> _handlePdfExport({required bool requestFull}) async {
    final l10n = AppLocalizations.of(context);
    final pat = widget.pattern;
    final iap = widget.controller.iap;

    final isUnlocked = iap.isPatternUnlocked(
      pat.id,
      isSmallGrid: pat.isSmallGrid,
    );

    bool exportFull = requestFull && isUnlocked;

    if (requestFull && !isUnlocked) {
      final unlockedNow = await PaywallSheet.show(
        context,
        iap: iap,
        trigger: 'full_pdf_export',
        patternIdToUnlock: pat.id,
      );
      if (!mounted) return;
      exportFull = unlockedNow == true ||
          iap.isPatternUnlocked(pat.id, isSmallGrid: pat.isSmallGrid);
      if (!exportFull) return;
    }

    setState(() => _exporting = true);
    try {
      final result = await PatternPdfExporter.export(
        pat,
        fullExport: exportFull,
        colorCells: _pdfColorMode,
      );
      if (!exportFull || pat.isSmallGrid) {
        await AnalyticsService.logFreeExportUsed(isSample: result.isSampleOnly);
      }
      await Printing.sharePdf(
        bytes: result.bytes,
        filename: '${pat.title.replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_')}.pdf',
      );
      await ReviewPromptService.instance.recordCompletedExport();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.exportReady)),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tablet = AppTheme.isTablet(context);

    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, widget.controller.iap]),
      builder: (context, _) {
        final pat = widget.pattern;
        final dims = FabricCalculator.finishedDimensions(
          gridWidth: pat.width,
          gridHeight: pat.height,
          fabricCount: pat.fabricCount,
        );
        final skeins = FabricCalculator.calculateSkeins(
          palette: pat.palette,
          fabricCount: pat.fabricCount,
        );
        final totalSkeins = FabricCalculator.totalSkeins(skeins);
        final isUnlocked = widget.controller.iap.isPatternUnlocked(
          pat.id,
          isSmallGrid: pat.isSmallGrid,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(pat.title),
            actions: [
              IconButton(
                onPressed: widget.controller.toggleNightMode,
                tooltip: l10n.nightModeTooltip,
                icon: Icon(
                  widget.controller.warmNightMode
                      ? Icons.wb_sunny_outlined
                      : Icons.nights_stay_outlined,
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                tablet ? 28 : 18,
                8,
                tablet ? 28 : 18,
                28,
              ),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: const StepProgressBar(currentStep: 2),
                  ),
                ),
                const SizedBox(height: 18),
                if (tablet)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _buildOverviewCard(
                          l10n,
                          scheme,
                          text,
                          pat,
                          dims,
                          totalSkeins,
                        ),
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        flex: 6,
                        child: _buildActionsColumn(
                          context,
                          l10n,
                          scheme,
                          text,
                          pat,
                          totalSkeins,
                          isUnlocked,
                        ),
                      ),
                    ],
                  )
                else ...[
                  _buildOverviewCard(
                    l10n,
                    scheme,
                    text,
                    pat,
                    dims,
                    totalSkeins,
                  ),
                  const SizedBox(height: 18),
                  _buildActionsColumn(
                    context,
                    l10n,
                    scheme,
                    text,
                    pat,
                    totalSkeins,
                    isUnlocked,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverviewCard(
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
    CrossStitchPattern pat,
    FinishedDimensions dims,
    int totalSkeins,
  ) {
    final pct = (pat.progressFraction * 100).round();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 205,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (ctx, c) {
                final cell = math.min(
                  (c.maxWidth - 20) / pat.width,
                  (c.maxHeight - 20) / pat.height,
                );
                final ox = (c.maxWidth - cell * pat.width) * 0.5;
                final oy = (c.maxHeight - cell * pat.height) * 0.5;
                return CustomPaint(
                  painter: StitchGridPainter(
                    pattern: pat,
                    cellSize: cell,
                    offset: Offset(ox, oy),
                    showSymbols: false,
                    warmNightMode: widget.controller.warmNightMode,
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoPill(label: '${pat.width}×${pat.height}'),
                    _InfoPill(label: pat.fabricCount.label),
                    _InfoPill(
                      label:
                          '${dims.widthInches.toStringAsFixed(1)}"×${dims.heightInches.toStringAsFixed(1)}" (${dims.widthCm.toStringAsFixed(1)}×${dims.heightCm.toStringAsFixed(1)} cm)',
                    ),
                    _InfoPill(
                      label:
                          '${pat.brand.displayName} • ${l10n.colorsUsed(pat.palette.length)}',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: pat.progressFraction,
                          minHeight: 8,
                          backgroundColor: scheme.outline.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      l10n.progressDone(pct),
                      style: AppTheme.tabular(
                        TextStyle(
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Top thread swatches preview
                SizedBox(
                  height: 30,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: math.min(pat.palette.length, 10),
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (_, i) => ThreadSymbolBadge(
                      symbolId: pat.palette[i].symbolId,
                      thread: pat.palette[i].thread,
                      size: 28,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsColumn(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
    CrossStitchPattern pat,
    int totalSkeins,
    bool isUnlocked,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ActionCard(
          icon: Icons.touch_app_outlined,
          accentColor: scheme.primary,
          accentSoft: scheme.primaryContainer,
          title: l10n.openTracker,
          subtitle: l10n.openTrackerSub,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TrackerScreen(
                controller: widget.controller,
                pattern: pat,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _ActionCard(
          icon: Icons.shopping_bag_outlined,
          accentColor: scheme.secondary,
          accentSoft: scheme.secondaryContainer,
          title: l10n.openSkeinList,
          subtitle:
              '${l10n.totalSkeinsSummary(totalSkeins, pat.palette.length)}  •  ${l10n.checkedProgress(pat.checkedShoppingCodes.length, pat.palette.length)}',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SkeinListScreen(
                controller: widget.controller,
                pattern: pat,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.picture_as_pdf_outlined,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.exportPdf, style: text.titleLarge),
                          const SizedBox(height: 2),
                          Text(l10n.exportPdfSub, style: text.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: true, label: Text(l10n.pdfColorMode)),
                    ButtonSegment(value: false, label: Text(l10n.pdfMonoMode)),
                  ],
                  selected: {_pdfColorMode},
                  onSelectionChanged: (s) =>
                      setState(() => _pdfColorMode = s.first),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _exporting
                        ? null
                        : () => _handlePdfExport(requestFull: true),
                    icon: _exporting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            isUnlocked
                                ? Icons.print_outlined
                                : Icons.lock_open_rounded,
                          ),
                    label: Text(l10n.exportFullPdf),
                  ),
                ),
                if (!isUnlocked) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _exporting
                          ? null
                          : () => _handlePdfExport(requestFull: false),
                      icon: const Icon(Icons.description_outlined),
                      label: Text(l10n.exportSamplePdf),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: scheme.outline),
      ),
      child: Text(
        label,
        style: AppTheme.tabular(
          TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.accentColor,
    required this.accentSoft,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accentColor;
  final Color accentSoft;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleLarge),
                    const SizedBox(height: 3),
                    Text(subtitle, style: text.bodyMedium),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: accentColor),
            ],
          ),
        ),
      ),
    );
  }
}
