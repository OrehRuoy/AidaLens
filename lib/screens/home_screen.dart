import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../config/app_brand.dart';
import '../engine/fabric_calculator.dart';
import '../engine/oxs_importer.dart';
import '../engine/palette_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/pattern_models.dart';
import '../services/analytics_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/step_progress_bar.dart';
import 'pattern_hub_screen.dart';
import 'settings_screen.dart';
import 'tune_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _busy = false;

  Future<void> _showPhotoSourceSheet() async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(ctx).colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.startFromPhoto,
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => Navigator.of(ctx).pop(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.pickGallery),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(ctx).pop(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(l10n.pickCamera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    await _pickImage(source);
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _busy = true);
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      final name = picked.name.replaceAll(RegExp(r'.[^.]+$'), '');
      await AnalyticsService.logPhotoSelected(source.name);
      if (!mounted) return;
      await _openTuneScreen(bytes, name.isEmpty ? 'Photo Pattern' : name);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openSample(String assetPath, String title) async {
    setState(() => _busy = true);
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List();
      await AnalyticsService.logPhotoSelected('sample');
      if (!mounted) return;
      await _openTuneScreen(bytes, title);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importOxs() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['oxs', 'xml'],
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final file = result.files.first;
      final bytes = file.bytes;
      if (bytes == null) return;

      final xmlString = utf8.decode(bytes, allowMalformed: true);
      final dmc = await PaletteRepository.loadPalette(ThreadBrand.dmc);
      final anchor = await PaletteRepository.loadPalette(ThreadBrand.anchor);
      final fallback = file.name.replaceAll(RegExp(r'.[^.]+$'), '');
      final pattern = OxsImporter.parse(
        xmlContent: xmlString,
        dmcPalette: dmc,
        anchorPalette: anchor,
        fallbackTitle: fallback,
      );

      if (!mounted) return;
      if (!widget.controller.iap
          .canAddTrackingSlot(widget.controller.savedPatterns.length)) {
        final unlocked = await PaywallSheet.show(
          context,
          iap: widget.controller.iap,
          trigger: 'oxs_slot_limit',
        );
        if (unlocked != true && !widget.controller.iap.isLifetimePro) {
          return;
        }
      }

      await widget.controller.upsertPattern(pattern);
      await AnalyticsService.logPhotoSelected('oxs');
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PatternHubScreen(
            controller: widget.controller,
            pattern: pattern,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.importOxsError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openTuneScreen(Uint8List bytes, String title) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TuneScreen(
          controller: widget.controller,
          imageBytes: bytes,
          initialTitle: title,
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

    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, widget.controller.iap]),
      builder: (context, _) {
        final patterns = widget.controller.savedPatterns;
        final iap = widget.controller.iap;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    AppBrand.appIconAsset,
                    width: 34,
                    height: 34,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    l10n.appTitle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              if (iap.isLifetimePro)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    l10n.proBadge,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                )
              else if (iap.patternCredits > 0)
                Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    l10n.creditsBadge(iap.patternCredits),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: scheme.secondary,
                    ),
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
              IconButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsScreen(controller: widget.controller),
                  ),
                ),
                tooltip: l10n.settingsTitle,
                icon: const Icon(Icons.settings_outlined),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Stack(
            children: [
              SafeArea(
                child: tablet
                    ? _buildTabletBody(context, l10n, scheme, text, patterns)
                    : _buildPhoneBody(context, l10n, scheme, text, patterns),
              ),
              if (_busy)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black26,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhoneBody(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
    List<CrossStitchPattern> patterns,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        const StepProgressBar(currentStep: 0),
        const SizedBox(height: 18),
        _buildHeroCard(l10n, scheme, text),
        const SizedBox(height: 22),
        _buildSamplesSection(l10n, text),
        const SizedBox(height: 24),
        _buildSavedSection(context, l10n, scheme, text, patterns),
      ],
    );
  }

  Widget _buildTabletBody(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
    List<CrossStitchPattern> patterns,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
      child: Column(
        children: [
          const SizedBox(
            width: 520,
            child: StepProgressBar(currentStep: 0),
          ),
          const SizedBox(height: 22),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: ListView(
                    children: [
                      _buildHeroCard(l10n, scheme, text),
                      const SizedBox(height: 22),
                      _buildSamplesSection(l10n, text),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 5,
                  child: ListView(
                    children: [
                      _buildSavedSection(context, l10n, scheme, text, patterns),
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

  Widget _buildHeroCard(
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homeGreeting, style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(l10n.homeSubhead, style: text.bodyMedium),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _showPhotoSourceSheet,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(l10n.startFromPhoto),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _importOxs,
                icon: const Icon(Icons.file_open_outlined),
                label: Text(l10n.importOxs),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSamplesSection(AppLocalizations l10n, TextTheme text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.trySampleTitle, style: text.titleLarge),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SamplePhotoCard(
                assetPath: AppBrand.sampleBotanicalAsset,
                label: l10n.sampleBotanical,
                onTap: () => _openSample(
                  AppBrand.sampleBotanicalAsset,
                  l10n.sampleBotanical,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SamplePhotoCard(
                assetPath: AppBrand.sampleCottageCatAsset,
                label: l10n.sampleCottageCat,
                onTap: () => _openSample(
                  AppBrand.sampleCottageCatAsset,
                  l10n.sampleCottageCat,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSavedSection(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme text,
    List<CrossStitchPattern> patterns,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.savedPatternsTitle, style: text.titleLarge),
        const SizedBox(height: 12),
        if (patterns.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.grid_view_rounded, color: scheme.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(l10n.savedPatternsEmpty, style: text.bodyMedium),
                  ),
                ],
              ),
            ),
          )
        else
          for (final pattern in patterns) ...[
            _SavedPatternCard(
              pattern: pattern,
              onOpen: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PatternHubScreen(
                    controller: widget.controller,
                    pattern: pattern,
                  ),
                ),
              ),
              onDelete: () => widget.controller.removePattern(pattern.id),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _SamplePhotoCard extends StatelessWidget {
  const _SamplePhotoCard({
    required this.assetPath,
    required this.label,
    required this.onTap,
  });

  final String assetPath;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.15,
              child: Image.asset(assetPath, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: scheme.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedPatternCard extends StatelessWidget {
  const _SavedPatternCard({
    required this.pattern,
    required this.onOpen,
    required this.onDelete,
  });

  final CrossStitchPattern pattern;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final dims = FabricCalculator.finishedDimensions(
      gridWidth: pattern.width,
      gridHeight: pattern.height,
      fabricCount: pattern.fabricCount,
    );
    final pct = (pattern.progressFraction * 100).round();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      pattern.title,
                      style: text.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      pattern.brand.displayName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: onDelete,
                    tooltip: l10n.deletePattern,
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${pattern.width}×${pattern.height}  •  ${pattern.fabricCount.label}  •  ${dims.widthInches.toStringAsFixed(1)}"×${dims.heightInches.toStringAsFixed(1)}"',
                style: AppTheme.tabular(text.bodyMedium ?? const TextStyle()),
              ),
              const SizedBox(height: 10),
              // Mini thread swatch ribbon
              SizedBox(
                height: 10,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Row(
                    children: [
                      for (final e in pattern.palette.take(12))
                        Expanded(
                          child: SizedBox.expand(
                            child: ColoredBox(color: Color(e.thread.argb)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pattern.progressFraction,
                        minHeight: 7,
                        backgroundColor: scheme.outline.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.progressDone(pct),
                    style: AppTheme.tabular(
                      TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
