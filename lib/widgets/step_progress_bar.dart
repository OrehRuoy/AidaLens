import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Clean 3-step craft workflow indicator: 1. Photo -> 2. Tune -> 3. Stitch.
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({super.key, required this.currentStep});

  /// 0 = Pick Photo, 1 = Tune Pattern, 2 = Stitch or Print
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final steps = [l10n.stepPick, l10n.stepTune, l10n.stepStitch];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outline),
      ),
      child: Row(
        children: List.generate(steps.length, (i) {
          final isActive = i == currentStep;
          final isDone = i < currentStep;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: BoxDecoration(
                color: isActive
                    ? scheme.primary
                    : (isDone ? scheme.primaryContainer : Colors.transparent),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                steps[i],
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isActive || isDone ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? scheme.onPrimary
                      : (isDone
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
