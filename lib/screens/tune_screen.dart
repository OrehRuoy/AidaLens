import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../engine/anti_confetti.dart';
import '../engine/fabric_calculator.dart';
import '../engine/palette_matcher.dart';
import '../engine/palette_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/pattern_models.dart';
import '../services/analytics_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/step_progress_bar.dart';
import '../widgets/stitch_grid_painter.dart';
import 'pattern_hub_screen.dart';

class TuneScreen extends StatefulWidget {
  const TuneScreen({
    super.key,
    required this.controller,
    required this.imageBytes,
    required this.initialTitle,
    this.initialPattern,
  });

  final AppController controller;
  final Uint8List imageBytes;
  final String initialTitle;

  /// Optional pre-computed pattern for deterministic visual golden tests.
  final CrossStitchPattern? initialPattern;

  @override
  State<TuneScreen> createState() => _TuneScreenState();
}

class _TuneScreenState extends State<TuneScreen> {
  PatternConfig _config = const PatternConfig();
  CrossStitchPattern? _preview;
  int _confettiCount = 0;
  bool _generating = false;
  bool _showAdjustments = false;
  Timer? _debounce;
  int _generationToken = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialPattern != null) {
      _preview = widget.initialPattern;
      _confettiCount = AntiConfetti.countConfettiStitches(
        widget.initialPattern!.grid,
        widget.initialPattern!.width,
        widget.initialPattern!.height,
      );
    } else {
      _scheduleRegenerate(immediate: true);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _updateConfig(PatternConfig next, {bool immediate = false}) {
    setState(() => _config = next);
    _scheduleRegenerate(immediate: immediate);
  }

  void _scheduleRegenerate({bool immediate = false}) {
    _debounce?.cancel();
    if (immediate) {
      _runGeneration();
    } else {
      _debounce = Timer(const Duration(milliseconds: 220), _runGeneration);
    }
  }

  Future<void> _runGeneration() async {
    final token = ++_generationToken;
    if (mounted) setState(() => _generating = true);
    try {
      final palette = await PaletteRepository.loadPalette(_config.brand);
      final pat = await PaletteMatcher.generateAsync(
        PatternGenerationRequest(
          imageBytes: widget.imageBytes,
          title: widget.initialTitle,
          config: _config,
          palette: palette,
        ),
      );
      if (!mounted || token != _generationToken) return;
      final confetti =
          AntiConfetti.countConfettiStitches(pat.grid, pat.width, pat.height);
      setState(() {
        _preview = pat;
        _confettiCount = confetti;
        _generating = false;
      });
      await AnalyticsService.logPatternGenerated(
        width: pat.width,
        height: pat.height,
        colors: pat.palette.length,
        brand: pat.brand.id,
        antiConfetti: _config.antiConfetti,
      );
    } catch (_) {
      if (mounted && token == _generationToken) {
        setState(() => _generating = false);
      }
    }
  }

  Future<void> _saveAndContinue() async {
    final pat = _preview;
    if (pat == null) return;
    final iap = widget.controller.iap;
    final savedCount = widget.controller.savedPatterns.length;
    if (!iap.canAddTrackingSlot(savedCount)) {
      final unlocked = await PaywallSheet.show(
        context,
        iap: iap,
        trigger: 'tracking_slot_limit',
      );
      if (unlocked != true && !iap.isLifetimePro) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).slotLimitReached)),
          );
        }
        return;
      }
    }

    await widget.controller.upsertPattern(pat);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PatternHubScreen(
          controller: widget.controller,
          pattern: pat,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tablet = AppTheme.isTablet(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tuneTitle),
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
        child: tablet
            ? _buildTabletLayout(l10n, scheme, text)
            : _buildPhoneLayout(l10n, scheme, text),
      ),
    );
  }

  Widget _buildPhoneLayout(
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
  ) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: StepProgressBar(currentStep: 1),
        ),
        SizedBox(
          height: 245,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildPreviewCard(l10n, scheme, text),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
            children: _buildControls(l10n, scheme, text),
          ),
        ),
        _buildBottomCta(l10n, scheme),
      ],
    );
  }

  Widget _buildTabletLayout(
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: Column(
        children: [
          const SizedBox(
            width: 520,
            child: StepProgressBar(currentStep: 1),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: _buildPreviewCard(l10n, scheme, text),
                ),
                const SizedBox(width: 22),
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.only(bottom: 12),
                          children: _buildControls(l10n, scheme, text),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _preview == null || _generating
                              ? null
                              : _saveAndContinue,
                          icon: const Icon(Icons.check_rounded),
                          label: Text(l10n.continueToPattern),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard(
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
  ) {
    final pat = _preview;
    final dims = pat == null
        ? null
        : FabricCalculator.finishedDimensions(
            gridWidth: pat.width,
            gridHeight: pat.height,
            fabricCount: _config.fabricCount,
          );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (pat != null)
                  InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 6.0,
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
                            showCompletedOverlay: false,
                            warmNightMode: widget.controller.warmNightMode,
                          ),
                        );
                      },
                    ),
                  )
                else
                  Center(child: Text(l10n.generatingPattern, style: text.bodyMedium)),
                if (_generating)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: scheme.outline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.generatingPattern,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (pat != null && dims != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(top: BorderSide(color: scheme.outline)),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  _MiniStat(
                    icon: Icons.straighten_rounded,
                    text:
                        '${dims.widthInches.toStringAsFixed(1)}"×${dims.heightInches.toStringAsFixed(1)}" (${dims.widthCm.toStringAsFixed(1)}×${dims.heightCm.toStringAsFixed(1)} cm)',
                  ),
                  _MiniStat(
                    icon: Icons.palette_outlined,
                    text: l10n.colorsUsed(pat.palette.length),
                  ),
                  _MiniStat(
                    icon: Icons.auto_fix_high_outlined,
                    text: l10n.confettiCount(_confettiCount),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildControls(
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
  ) {
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thread Brand toggle
              Text(l10n.threadBrandLabel, style: text.titleMedium),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThreadBrand>(
                  segments: const [
                    ButtonSegment(value: ThreadBrand.dmc, label: Text('DMC')),
                    ButtonSegment(
                      value: ThreadBrand.anchor,
                      label: Text('Anchor'),
                    ),
                  ],
                  selected: {_config.brand},
                  onSelectionChanged: (s) => _updateConfig(
                    _config.copyWith(brand: s.first),
                    immediate: true,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Fabric Count pills
              Text(l10n.fabricCountLabel, style: text.titleMedium),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<FabricCount>(
                  segments: const [
                    ButtonSegment(value: FabricCount.aida14, label: Text('14ct')),
                    ButtonSegment(value: FabricCount.aida16, label: Text('16ct')),
                    ButtonSegment(value: FabricCount.aida18, label: Text('18ct')),
                  ],
                  selected: {_config.fabricCount},
                  onSelectionChanged: (s) => _updateConfig(
                    _config.copyWith(fabricCount: s.first),
                    immediate: true,
                  ),
                ),
              ),
              const Divider(height: 24),
              // Grid Size slider
              _SliderHeader(
                label: l10n.gridSizeLabel,
                value: '${_config.gridWidth} stitches wide',
              ),
              Slider(
                min: 40,
                max: 300,
                divisions: 52,
                value: _config.gridWidth.toDouble(),
                onChanged: (v) =>
                    _updateConfig(_config.copyWith(gridWidth: v.round())),
              ),
              // Max Colors slider
              _SliderHeader(
                label: l10n.maxColorsLabel,
                value: l10n.colorsUsed(_config.maxColors),
              ),
              Slider(
                min: 8,
                max: 64,
                divisions: 56,
                value: _config.maxColors.toDouble(),
                onChanged: (v) =>
                    _updateConfig(_config.copyWith(maxColors: v.round())),
              ),
              // Anti-Confetti slider
              _SliderHeader(
                label: l10n.antiConfettiLabel,
                value: '${(_config.antiConfetti * 100).round()}%',
                accent: true,
              ),
              Text(l10n.antiConfettiHint, style: text.bodyMedium),
              Slider(
                min: 0.0,
                max: 1.0,
                divisions: 20,
                value: _config.antiConfetti,
                activeColor: scheme.secondary,
                thumbColor: scheme.secondary,
                onChanged: (v) =>
                    _updateConfig(_config.copyWith(antiConfetti: v)),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: Column(
          children: [
            ListTile(
              title: Text(l10n.adjustmentsLabel, style: text.titleMedium),
              trailing: Icon(
                _showAdjustments
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
              ),
              onTap: () => setState(() => _showAdjustments = !_showAdjustments),
            ),
            if (_showAdjustments)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(l10n.cropFull),
                          selected: _config.cropLeft == 0.0 &&
                              _config.cropRight == 1.0,
                          onSelected: (_) => _updateConfig(
                            _config.copyWith(
                              cropLeft: 0.0,
                              cropTop: 0.0,
                              cropRight: 1.0,
                              cropBottom: 1.0,
                            ),
                            immediate: true,
                          ),
                        ),
                        ChoiceChip(
                          label: Text(l10n.cropSquare),
                          selected: _config.cropLeft == 0.08,
                          onSelected: (_) => _updateConfig(
                            _config.copyWith(
                              cropLeft: 0.08,
                              cropTop: 0.08,
                              cropRight: 0.92,
                              cropBottom: 0.92,
                            ),
                            immediate: true,
                          ),
                        ),
                        ChoiceChip(
                          label: Text(l10n.cropTight),
                          selected: _config.cropLeft == 0.16,
                          onSelected: (_) => _updateConfig(
                            _config.copyWith(
                              cropLeft: 0.16,
                              cropTop: 0.16,
                              cropRight: 0.84,
                              cropBottom: 0.84,
                            ),
                            immediate: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _SliderHeader(
                      label: l10n.brightnessLabel,
                      value: '${(_config.brightness * 100).round()}%',
                    ),
                    Slider(
                      min: -0.35,
                      max: 0.35,
                      value: _config.brightness,
                      onChanged: (v) =>
                          _updateConfig(_config.copyWith(brightness: v)),
                    ),
                    _SliderHeader(
                      label: l10n.contrastLabel,
                      value: '${(_config.contrast * 100).round()}%',
                    ),
                    Slider(
                      min: 0.7,
                      max: 1.4,
                      value: _config.contrast,
                      onChanged: (v) =>
                          _updateConfig(_config.copyWith(contrast: v)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _buildBottomCta(AppLocalizations l10n, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: scheme.outline)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _preview == null || _generating ? null : _saveAndContinue,
          icon: const Icon(Icons.check_rounded),
          label: Text(l10n.continueToPattern),
        ),
      ),
    );
  }
}

class _SliderHeader extends StatelessWidget {
  const _SliderHeader({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Text(label, style: text.titleMedium)),
        Text(
          value,
          style: AppTheme.tabular(
            TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: accent ? scheme.secondary : scheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: scheme.primary),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTheme.tabular(
            TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
