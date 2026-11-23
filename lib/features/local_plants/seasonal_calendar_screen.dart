import 'package:flutter/material.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import 'local_plants_data.dart';

/// Month names in Levantine Arabic (كانون الثاني...) and English.
String monthName(BuildContext context, int month) {
  const ar = [
    'كانون الثاني',
    'شباط',
    'آذار',
    'نيسان',
    'أيار',
    'حزيران',
    'تموز',
    'آب',
    'أيلول',
    'تشرين الأول',
    'تشرين الثاني',
    'كانون الأول',
  ];
  const en = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final isAr = Localizations.localeOf(context).languageCode == 'ar';
  return (isAr ? ar : en)[month - 1];
}

class SeasonalCalendarScreen extends StatefulWidget {
  const SeasonalCalendarScreen({super.key});

  @override
  State<SeasonalCalendarScreen> createState() => _SeasonalCalendarScreenState();
}

class _SeasonalCalendarScreenState extends State<SeasonalCalendarScreen> {
  late int _month = DateTime.now().month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now().month;
    final m = kSeasonalCalendar[_month - 1];

    return SpSubPage(
      eyebrow: l10n.seasonEyebrow,
      title: l10n.seasonTitle,
      subtitle: l10n.seasonSubtitle,
      pattern: SpTatreezPattern.cypress,
      children: [
        // Month picker: 12 stitched tiles.
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 560 ? 6 : 4;
            final w = (c.maxWidth - (cols - 1) * 8) / cols;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 1; i <= 12; i++)
                  SizedBox(
                    width: w,
                    child: InkWell(
                      key: Key('month-$i'),
                      onTap: () => setState(() => _month = i),
                      borderRadius: BorderRadius.circular(8),
                      child: Ink(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: spInkCard(
                          color: i == _month
                              ? SpPal.green
                              : (i == now ? SpPal.stone : SpPal.card),
                          radius: 8,
                          width: 1.2,
                          shadow: i == _month ? spHardShadow(context, 2) : null,
                        ),
                        child: Text(
                          monthName(context, i),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpTypography.labelMd.copyWith(
                            color: i == _month ? Colors.white : SpPal.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        SpEmbroideredPanel(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      monthName(context, _month),
                      style: SpTypography.headlineMd.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (_month == now)
                    SpInkChip(
                      label: l10n.seasonThisMonth,
                      color: SpPal.red,
                      textColor: Colors.white,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              const SpTatreezBand.subtle(
                  cell: 2, pattern: SpTatreezPattern.cypress),
              const SizedBox(height: 14),
              _Tip(
                icon: Icons.yard_outlined,
                color: SpPal.green,
                title: l10n.seasonPlant,
                body: m.plant.of(context),
              ),
              const SizedBox(height: 14),
              _Tip(
                icon: Icons.tips_and_updates_outlined,
                color: SpPal.amber,
                title: l10n.seasonCare,
                body: m.care.of(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpIconBadge(icon: icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                body,
                style: SpTypography.bodyMd.copyWith(
                  color: SpPal.ink,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
