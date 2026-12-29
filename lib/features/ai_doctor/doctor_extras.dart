import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_side_scroller.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../home/presentation/widgets/home_showcase.dart';
import '../my_garden/garden_photo.dart';
import '../my_garden/my_garden_controller.dart';
import '../store/application/store_controller.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// Three steps: snap, the AI checks, treat it.
class DoctorSteps extends StatelessWidget {
  const DoctorSteps({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      (
        Icons.photo_camera_outlined,
        _t(context, 'Snap the leaf', 'صوّر الورقة'),
        _t(context, 'Close, in daylight, the sick part in the middle.',
            'من مسافة قريبة وفي ضوء النهار، مع إظهار الجزء المصاب في المنتصف.'),
      ),
      (
        Icons.biotech_outlined,
        _t(context, 'The AI checks it', 'يفحصها الذكاء الاصطناعي'),
        _t(context, 'It names the plant and the problem in seconds.',
            'يتعرّف على النبتة والمشكلة خلال ثوانٍ.'),
      ),
      (
        Icons.healing_outlined,
        _t(context, 'Treat it', 'عالجها'),
        _t(context, 'Steps to follow and a treatment from our store.',
            'خطوات العلاج، وعلاج مناسب من متجرنا.'),
      ),
    ];
    return LayoutBuilder(builder: (context, c) {
      final row = c.maxWidth >= 700;
      final cards = [
        for (var i = 0; i < steps.length; i++)
          _Step(
            number: i + 1,
            icon: steps[i].$1,
            title: steps[i].$2,
            body: steps[i].$3,
            background: !row,
          ),
      ];
      if (!row) {
        return Column(
          children: [
            for (final s in cards)
              Padding(padding: const EdgeInsets.only(bottom: 10), child: s),
          ],
        );
      }
      Widget spread(CrossAxisAlignment align, List<Widget> items) => Row(
            crossAxisAlignment: align,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                Expanded(child: items[i]),
              ],
            ],
          );
      return Stack(
        children: [
          Positioned.fill(
            child: spread(CrossAxisAlignment.stretch, [
              for (final _ in cards)
                DecoratedBox(decoration: spInkCard(radius: 16)),
            ]),
          ),
          spread(CrossAxisAlignment.start, cards),
        ],
      );
    });
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
    this.background = true,
  });

  final int number;
  final IconData icon;
  final String title;
  final String body;

  /// False when the parent paints the card behind it.
  final bool background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: background ? spInkCard(radius: 16) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              SpIconBadge(icon: icon, size: 48),
              PositionedDirectional(
                top: -6,
                end: -6,
                child: Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: SpPal.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: SpTypography.labelSm.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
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
                const SizedBox(height: 4),
                Text(
                  body,
                  style: SpTypography.labelMd.copyWith(
                    color: SpPal.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Questions people ask a lot; a tap sends one to the doctor.
class DoctorQuickQuestions extends StatelessWidget {
  const DoctorQuickQuestions({super.key, required this.onAsk});

  final ValueChanged<String> onAsk;

  static List<(IconData, String)> questions(BuildContext context) => [
        (
          Icons.eco_outlined,
          _t(context, 'Why are my plant\'s leaves turning yellow?',
              'لماذا تصفرّ أوراق نبتتي؟')
        ),
        (
          Icons.bug_report_outlined,
          _t(context, 'How do I get rid of aphids?',
              'كيف أتخلص من حشرة المنّ على النباتات؟')
        ),
        (
          Icons.park_outlined,
          _t(context, 'Best fertilizer for olive trees?',
              'ما أفضل سماد لأشجار الزيتون؟')
        ),
        (
          Icons.water_drop_outlined,
          _t(context, 'How often should I water in summer?',
              'كم مرة يجب الري في الصيف؟')
        ),
        (
          Icons.home_outlined,
          _t(context, 'Which plants live in a dark room?',
              'ما النباتات التي تعيش في غرفة قليلة الإضاءة؟')
        ),
        (
          Icons.card_giftcard_outlined,
          _t(context, 'I want a plant as a gift for my mother',
              'أريد نبتة هدية لوالدتي، بماذا تنصحني؟')
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final (icon, q) in questions(context))
          Material(
            color: SpPal.card,
            shape: StadiumBorder(
              side: BorderSide(color: SpPal.green.withValues(alpha: 0.35)),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onAsk(q),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18, color: SpPal.green),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        q,
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class DoctorMyPlants extends ConsumerWidget {
  const DoctorMyPlants({super.key, required this.onCheck});

  final ValueChanged<GardenPlant> onCheck;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plants = ref.watch(gardenProvider);
    if (plants.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(
          title:
              _t(context, 'Check one of your plants', 'افحص إحدى نباتاتك'),
          icon: Icons.yard_outlined,
        ),
        const SizedBox(height: 12),
        SpSideScroller(
          height: 172,
          padding: 0,
          gap: 12,
          itemCount: plants.length,
          itemBuilder: (_, i) => _PlantChip(
            plant: plants[i],
            onTap: () => onCheck(plants[i]),
          ),
        ),
      ],
    );
  }
}

class _PlantChip extends StatelessWidget {
  const _PlantChip({required this.plant, required this.onTap});

  final GardenPlant plant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Material(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('doctor-plant-${plant.id}'),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: GardenPlantPhoto(plant: plant),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.document_scanner_outlined,
                            size: 14, color: SpPal.red),
                        const SizedBox(width: 4),
                        Text(
                          _t(context, 'Check it', 'افحصها'),
                          style: SpTypography.labelSm.copyWith(
                            color: SpPal.red,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Treatments we sell (fungicides, insect sprays, fertilizers...).
class DoctorTreatmentsRow extends ConsumerWidget {
  const DoctorTreatmentsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = [
      for (final p in ref.watch(storeControllerProvider).products)
        if (p.approved && p.stock > 0 && p.treats.isNotEmpty) p,
    ];
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(
          title: _t(context, 'Treatments from our store', 'علاجات من متجرنا'),
          icon: Icons.healing_outlined,
        ),
        const SizedBox(height: 4),
        Text(
          _t(context, 'Sprays, fungicides and fertilizers from our companies.',
              'بخاخات ومبيدات فطرية وأسمدة من الشركات المشاركة.'),
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        ),
        const SizedBox(height: 12),
        SpSideScroller(
          height: 262,
          padding: 0,
          gap: 14,
          itemCount: list.length,
          itemBuilder: (_, i) => ProductTileCard(product: list[i], width: 190),
        ),
      ],
    );
  }
}
