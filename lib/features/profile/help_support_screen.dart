import 'package:flutter/material.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_brand_mark.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final faqs = [
      (l10n.helpQ1, l10n.helpA1),
      (l10n.helpQ2, l10n.helpA2),
      (l10n.helpQ3, l10n.helpA3),
      (l10n.helpQ4, l10n.helpA4),
      (l10n.helpQ5, l10n.helpA5),
    ];

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: Column(
          children: [
            const SpTatreezBand.subtle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    // arrow_back mirrors automatically in RTL.
                    icon: const Icon(Icons.arrow_back),
                    color: SpPal.ink,
                  ),
                  const Spacer(),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SpPageHeading(
                          eyebrow: l10n.profileHelp,
                          title: l10n.helpHeroTitle,
                          subtitle: l10n.helpHeroBody,
                        ),
                        const SizedBox(height: 28),
                        SpSectionTitle(
                          title: l10n.helpFaq,
                          icon: Icons.question_answer_outlined,
                        ),
                        const SizedBox(height: 12),
                        for (final (q, a) in faqs)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _FaqTile(question: q, answer: a),
                          ),
                        const SizedBox(height: 16),
                        SpSectionTitle(
                          title: l10n.helpMore,
                          icon: Icons.support_agent,
                        ),
                        const SizedBox(height: 12),
                        _SupportTile(
                          icon: Icons.shopping_bag_outlined,
                          title: l10n.helpOrders,
                          subtitle: l10n.helpOrdersSub,
                          body: l10n.helpOrdersBody,
                        ),
                        _SupportTile(
                          icon: Icons.psychology_outlined,
                          title: l10n.helpDoctor,
                          subtitle: l10n.helpDoctorSub,
                          body: l10n.helpDoctorBody,
                        ),
                        _SupportTile(
                          icon: Icons.bug_report_outlined,
                          iconColor: SpPal.red,
                          title: l10n.helpReport,
                          subtitle: l10n.helpReportSub,
                          body: l10n.helpReportBody,
                        ),
                        const SizedBox(height: 20),
                        SpEmbroideredPanel(
                          child: Column(
                            children: [
                              const SpBrandMark(height: 40),
                              const SizedBox(height: 10),
                              Text(
                                l10n.helpTagline,
                                textAlign: TextAlign.center,
                                style: SpTypography.bodyMd.copyWith(
                                  color: SpPal.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: spInkCard(shadow: spHardShadow(context, 3)),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        // Drop ExpansionTile's default divider lines.
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: SpPal.red,
          collapsedIconColor: SpPal.ink,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Text(
            question,
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          children: [
            Text(
              answer,
              style: SpTypography.bodyMd.copyWith(
                color: SpPal.muted,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportTile extends StatelessWidget {
  const _SupportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.body,
    this.iconColor = SpPal.green,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String body;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showInfo(context),
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: spInkCard(shadow: spHardShadow(context, 3)),
            child: Row(
              children: [
                SpIconBadge(icon: icon, color: iconColor),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: SpPal.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showInfo(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: SpEmbroideredPanel(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SpIconBadge(icon: icon, color: iconColor, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: SpTypography.titleMd.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                body,
                style: SpTypography.bodyMd.copyWith(
                  color: SpPal.muted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
              SpInkButton(
                label: l10n.gotIt,
                expand: true,
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
