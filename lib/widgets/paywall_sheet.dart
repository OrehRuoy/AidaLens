import 'package:flutter/material.dart';

import '../config/app_brand.dart';
import '../l10n/app_localizations.dart';
import '../services/analytics_service.dart';
import '../services/iap_service.dart';
import '../theme/app_theme.dart';
import 'external_links.dart';
import 'iap_notice_text.dart';

/// Trustworthy, calm Warm Linen & Thread paywall sheet.
/// Never hardcodes currency or price strings — pulls localized prices dynamically
/// from StoreKit / Google Play Billing via [IapService].
class PaywallSheet extends StatefulWidget {
  const PaywallSheet({
    super.key,
    required this.iap,
    required this.trigger,
    this.patternIdToUnlock,
    this.onCreditSpent,
  });

  final IapService iap;
  final String trigger;
  final String? patternIdToUnlock;
  final VoidCallback? onCreditSpent;

  static Future<bool?> show(
    BuildContext context, {
    required IapService iap,
    required String trigger,
    String? patternIdToUnlock,
    VoidCallback? onCreditSpent,
  }) {
    AnalyticsService.logPaywallViewed(trigger);
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: PaywallSheet(
            iap: iap,
            trigger: trigger,
            patternIdToUnlock: patternIdToUnlock,
            onCreditSpent: onCreditSpent,
          ),
        ),
      ),
    );
  }

  @override
  State<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends State<PaywallSheet> {
  int _seenNoticeSeq = 0;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _seenNoticeSeq = widget.iap.noticeSeq;
    widget.iap.addListener(_onIapChanged);
  }

  @override
  void dispose() {
    widget.iap.removeListener(_onIapChanged);
    super.dispose();
  }

  void _onIapChanged() {
    final iap = widget.iap;
    if (iap.noticeSeq == _seenNoticeSeq) return;
    _seenNoticeSeq = iap.noticeSeq;
    final notice = iap.notice;
    if (notice == null || !mounted || _closing) return;
    iap.consumeNotices(iap.noticeSeq);

    final restoredLifetime =
        notice == IapNotice.restoreSuccess && iap.isLifetimePro;
    if (isPurchaseSuccessNotice(notice) || restoredLifetime) {
      _closeWithConfirmation(notice);
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(iapNoticeText(AppLocalizations.of(context), notice))),
      );
  }

  void _closeWithConfirmation(IapNotice notice) {
    _closing = true;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final text = iapNoticeText(AppLocalizations.of(context), notice);
    final route = ModalRoute.of(context);
    if (route != null && route.isCurrent) {
      Navigator.of(context).pop(true);
    }
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  String _priceLabel(AppLocalizations l10n, String sku) {
    final price = widget.iap.localizedPriceFor(sku);
    if (price != null && price.isNotEmpty) return price;
    if (widget.iap.loadingProducts) return l10n.priceLoading;
    return l10n.priceUnavailable;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.iap,
      builder: (context, _) {
        final lifetimePrice = _priceLabel(l10n, AppBrand.skuLifetimePro);
        final pack3Price = _priceLabel(l10n, AppBrand.skuPack3Patterns);
        final canSpendCredit = widget.patternIdToUnlock != null &&
            widget.iap.patternCredits > 0;

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border.all(color: scheme.outline),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.outline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        AppBrand.appIconAsset,
                        width: 46,
                        height: 46,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.paywallTitle, style: text.headlineSmall),
                          const SizedBox(height: 2),
                          Text(l10n.paywallSubtitle, style: text.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded),
                      tooltip: l10n.close,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _BenefitRow(
                          icon: Icons.picture_as_pdf_outlined,
                          text: l10n.paywallBenefitPdf,
                        ),
                        const SizedBox(height: 12),
                        _BenefitRow(
                          icon: Icons.grid_on_rounded,
                          text: l10n.paywallBenefitSlots,
                        ),
                        const SizedBox(height: 12),
                        _BenefitRow(
                          icon: Icons.offline_pin_outlined,
                          text: l10n.paywallBenefitOffline,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (canSpendCredit) ...[
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      final ok = await widget.iap
                          .spendCreditToUnlock(widget.patternIdToUnlock!);
                      if (ok && context.mounted) {
                        widget.onCreditSpent?.call();
                        Navigator.of(context).pop(true);
                      }
                    },
                    icon: const Icon(Icons.confirmation_number_outlined),
                    label: Text(
                      l10n.usePatternCredit(widget.iap.patternCredits),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                _OfferCard(
                  title: l10n.lifetimeProTitle,
                  subtitle: l10n.lifetimeProDesc,
                  badge: l10n.lifetimeProBadge,
                  price: lifetimePrice,
                  highlighted: true,
                  busy: widget.iap.purchaseInProgress,
                  onTap: () => widget.iap.buyProduct(AppBrand.skuLifetimePro),
                ),
                const SizedBox(height: 12),
                _OfferCard(
                  title: l10n.pack3Title,
                  subtitle: l10n.pack3Desc,
                  price: pack3Price,
                  highlighted: false,
                  busy: widget.iap.purchaseInProgress,
                  onTap: () => widget.iap.buyProduct(AppBrand.skuPack3Patterns),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.freeSampleNote,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: widget.iap.purchaseInProgress
                        ? null
                        : widget.iap.restorePurchases,
                    child: Text(l10n.restorePurchases),
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton(
                      key: const Key('paywall-privacy-policy'),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: scheme.onSurfaceVariant,
                        textStyle: const TextStyle(
                          fontSize: 12.5,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      onPressed: () => openExternalLink(
                        context,
                        AppBrand.privacyPolicyUrl,
                      ),
                      child: Text(l10n.privacyPolicy),
                    ),
                    Text(
                      '·',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    TextButton(
                      key: const Key('paywall-support'),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: scheme.onSurfaceVariant,
                        textStyle: const TextStyle(
                          fontSize: 12.5,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      onPressed: () => openExternalLink(
                        context,
                        AppBrand.supportUrl,
                      ),
                      child: Text(l10n.supportLabel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: scheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.highlighted,
    required this.busy,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String subtitle;
  final String? badge;
  final String price;
  final bool highlighted;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Material(
      color: highlighted ? scheme.primaryContainer : scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: highlighted ? scheme.primary : scheme.outline,
          width: highlighted ? 1.8 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(title, style: text.titleLarge),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.secondary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badge!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: text.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              constraints: const BoxConstraints(minWidth: 74, minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: highlighted ? scheme.primary : scheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: highlighted ? null : Border.all(color: scheme.outline),
              ),
              child: Text(
                price,
                style: AppTheme.tabular(
                  TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: highlighted ? scheme.onPrimary : scheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
