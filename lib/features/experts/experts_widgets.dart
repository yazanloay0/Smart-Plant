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

/// "Need an expert?" card with the top available experts; used on Home.
class ExpertsTeaser extends ConsumerWidget {
  const ExpertsTeaser({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final experts = [
      for (final e in ref.watch(visibleExpertsProvider))
        if (e.available) e,
    ]..sort((a, b) => b.rating.compareTo(a.rating));

    return SpEmbroideredPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SpSectionTitle(
            title: l10n.expertsHomeTitle,
            icon: Icons.engineering_outlined,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.expertsHomeBody,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: experts.length.clamp(0, 6),
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final e = experts[i];
                return InkWell(
                  onTap: () => context.push(AppRoutes.expert(e.id)),
                  borderRadius: BorderRadius.circular(10),
                  child: Ink(
                    width: 112,
                    padding: const EdgeInsets.all(8),
                    decoration: spInkCard(radius: 10, width: 1.2),
                    child: Column(
                      children: [
                        SpAvatarArch(initials: e.initials(context), size: 44),
                        const SizedBox(height: 6),
                        Text(
                          e.name.of(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          specialtyLabel(l10n, e.specialty),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SpTypography.labelSm.copyWith(
                            color: SpPal.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          SpInkButton(
            key: const Key('home-experts'),
            label: l10n.expertsSeeAll,
            icon: Icons.groups_outlined,
            expand: true,
            onPressed: () => context.push(AppRoutes.experts),
          ),
        ],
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
