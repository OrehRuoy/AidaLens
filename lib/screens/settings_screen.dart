import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_brand.dart';
import '../l10n/app_localizations.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/paywall_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _openSewLens() async {
    final uri = Uri.parse(AppBrand.sewLensUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tablet = AppTheme.isTablet(context);

    return ListenableBuilder(
      listenable: Listenable.merge([controller, controller.iap]),
      builder: (context, _) {
        final iap = controller.iap;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.settingsTitle)),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: tablet ? 680 : double.infinity),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
                  children: [
                    Text(l10n.appearanceSection, style: text.titleMedium),
                    const SizedBox(height: 8),
                    Card(
                      child: SwitchListTile(
                        title: Text(l10n.warmNightModeTitle, style: text.titleMedium),
                        subtitle: Text(l10n.warmNightModeSub, style: text.bodyMedium),
                        value: controller.warmNightMode,
                        onChanged: (_) => controller.toggleNightMode(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(l10n.unlockSection, style: text.titleMedium),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(
                              iap.isLifetimePro
                                  ? Icons.verified_outlined
                                  : Icons.workspace_premium_outlined,
                              color: scheme.primary,
                            ),
                            title: Text(
                              iap.isLifetimePro
                                  ? l10n.lifetimeProTitle
                                  : l10n.paywallTitle,
                              style: text.titleMedium,
                            ),
                            subtitle: Text(
                              iap.isLifetimePro
                                  ? l10n.lifetimeProDesc
                                  : l10n.paywallSubtitle,
                              style: text.bodyMedium,
                            ),
                            trailing: iap.isLifetimePro
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      l10n.proBadge,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: scheme.primary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  )
                                : const Icon(Icons.chevron_right_rounded),
                            onTap: iap.isLifetimePro
                                ? null
                                : () => PaywallSheet.show(
                                      context,
                                      iap: iap,
                                      trigger: 'settings',
                                    ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.restore_rounded),
                            title: Text(l10n.restorePurchases),
                            onTap: iap.restorePurchases,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(l10n.moreAppsSection, style: text.titleMedium),
                    const SizedBox(height: 8),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _openSewLens,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: scheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Icons.content_cut_rounded,
                                  color: scheme.secondary,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l10n.sewLensTitle, style: text.titleLarge),
                                    const SizedBox(height: 3),
                                    Text(l10n.sewLensDesc, style: text.bodyMedium),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.open_in_new_rounded,
                                size: 20,
                                color: scheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.aboutFooter,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
