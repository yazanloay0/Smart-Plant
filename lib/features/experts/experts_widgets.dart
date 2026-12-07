import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../profile/edit_profile_screen.dart';
import 'application/experts_controller.dart';
import 'experts_screen.dart';
import 'book_visit_sheet.dart';

/// "Need an expert?" card with the top available experts; used on Home.
class ExpertsTeaser extends ConsumerWidget {
  const ExpertsTeaser({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final experts = [...ref.watch(visibleExpertsProvider)]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    if (experts.isEmpty) return const SizedBox.shrink();
    // The best rated engineer (today: Eng. Mahmoud Yaseen).
    final e = experts.first;
    // "م. محمود ياسين" -> "محمود ياسين", then "the engineer ..." in front.
    final bare = e.name
        .of(context)
        .replaceFirst(RegExp(r'^(م\.|د\.|Eng\.|Dr\.)\s*'), '');
    final title = ar ? 'تواصل مع المهندس $bare' : 'Talk to engineer $bare';
    final subtitle =
        ar ? 'للعناية بنباتاتك وأرضك' : 'about your plants and your land';
    final body = ar
        ? '${specialtyLabel(l10n, e.specialty)} من ${e.city.of(context)}، '
            'بخبرة ${e.yearsExperience} سنوات. يساعدك في اختيار النبتة والسماد '
            'والعلاج المناسب، ويجيب عن أسئلتك مجاناً قبل الشراء وبعده. ويمكنه '
            'زيارة حديقتك عند الحاجة.'
        : '${specialtyLabel(l10n, e.specialty)} from ${e.city.of(context)}, '
            '${e.yearsExperience} years of experience. He helps you choose the '
            'right plant, fertiliser and treatment, answers for free before and '
            'after you buy, and can visit your garden.';
    const dark = Color(0xFF24543A);
    const lime = Color(0xFF6B9A1E);

    final text = Container(
      color: dark,
      padding: const EdgeInsets.fromLTRB(28, 26, 0, 26),
      child: Row(
        children: [
          // The lime bar on the outer edge, as a mark.
          Container(width: 10, height: 160, color: lime),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: SpTypography.headlineMd.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    height: 1.35,
                  ),
                ),
                Text(
                  subtitle,
                  style: SpTypography.headlineMd.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  body,
                  style: SpTypography.bodyMd.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Material(
                      color: lime,
                      shape: const StadiumBorder(),
                      child: InkWell(
                        key: const Key('home-expert-chat'),
                        customBorder: const StadiumBorder(),
                        onTap: () => openChatWith(context, ref, e),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 12),
                          child: Text(
                            ar ? 'تواصل مع المهندس' : 'Message the engineer',
                            style: SpTypography.labelLg.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (canBookVisit(ref))
                      Material(
                        color: Colors.white,
                        shape: const StadiumBorder(),
                        child: InkWell(
                          key: const Key('home-expert-book'),
                          customBorder: const StadiumBorder(),
                          onTap: () =>
                              showBookVisit(context, ref, expertId: e.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 22, vertical: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.event_available,
                                    size: 18, color: dark),
                                const SizedBox(width: 6),
                                Text(
                                  ar ? 'احجز زيارة' : 'Book a visit',
                                  style: SpTypography.labelLg.copyWith(
                                    color: dark,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    OutlinedButton(
                      key: const Key('home-experts'),
                      onPressed: () => context.push(AppRoutes.expert(e.id)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                      ),
                      child: Text(ar ? 'صفحته وتقييماته' : 'His page'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final photo = Image.asset('assets/images/ad_expert.jpg', fit: BoxFit.cover);

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: LayoutBuilder(
        // Wide: the text sets the height and the photo fills the rest of
        // the row to match. (IntrinsicHeight measured the wrapping buttons
        // wrong, so the text overflowed when they went onto two lines.)
        builder: (context, c) => c.maxWidth >= 760
            ? Stack(
                children: [
                  Positioned.fill(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(flex: 5),
                        Expanded(flex: 6, child: photo),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(flex: 5, child: text),
                      const Spacer(flex: 6),
                    ],
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 190, child: photo),
                  text,
                ],
              ),
      ),
    );
  }
}

/// Compact "an expert can help" link shown under AI answers.
class SuggestedExpert extends StatelessWidget {
  const SuggestedExpert({super.key, required this.expert});

  final Expert expert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      key: Key('suggested-expert-${expert.id}'),
      onTap: () => context.push(AppRoutes.expert(expert.id)),
      borderRadius: BorderRadius.circular(10),
      child: Ink(
        padding: const EdgeInsets.all(10),
        decoration: spInkCard(color: SpPal.stone, radius: 10, width: 1.2),
        child: Row(
          children: [
            SpAvatarArch(initials: expert.initials(context), size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.expertSuggested,
                    style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                  ),
                  Text(
                    l10n.aiTalkToExpert(expert.name.of(context)),
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: SpPal.ink),
          ],
        ),
      ),
    );
  }
}
