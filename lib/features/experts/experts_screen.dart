import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../profile/edit_profile_screen.dart';
import 'application/chat_controller.dart';
import 'application/expert_reviews.dart';
import 'chat_extras.dart';
import 'application/experts_controller.dart';

String specialtyLabel(AppLocalizations l10n, ExpertSpecialty s) => switch (s) {
      ExpertSpecialty.agronomist => l10n.specAgronomist,
      ExpertSpecialty.pathologist => l10n.specPathologist,
      ExpertSpecialty.landscaper => l10n.specLandscaper,
      ExpertSpecialty.irrigation => l10n.specIrrigation,
      ExpertSpecialty.gardener => l10n.specGardener,
    };

/// Opens (or creates) the chat between the signed-in person and [expert].
void openChatWith(BuildContext context, WidgetRef ref, Expert expert) {
  final session = ref.read(sessionProvider);
  final id = ref.read(chatProvider.notifier).openThread(
        expertId: expert.id,
        withRole: session.role == SessionRole.admin
            ? ChatSender.admin
            : ChatSender.customer,
        withName: session.role == SessionRole.admin ? 'Admin' : session.name,
      );
  context.push(AppRoutes.chat(id));
}

class ExpertsScreen extends ConsumerStatefulWidget {
  const ExpertsScreen({super.key});

  @override
  ConsumerState<ExpertsScreen> createState() => _ExpertsScreenState();
}

class _ExpertsScreenState extends ConsumerState<ExpertsScreen> {
  ExpertSpecialty? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final all = ref.watch(visibleExpertsProvider);
    final shown = [
      for (final e in all)
        if (_filter == null || e.specialty == _filter) e,
    ];
    final specialties = [
      for (final s in ExpertSpecialty.values)
        if (all.any((e) => e.specialty == s)) s,
    ];

    Widget chip(String label, ExpertSpecialty? value, IconData icon) {
      final selected = _filter == value;
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: InkWell(
          onTap: () => setState(() => _filter = value),
          borderRadius: BorderRadius.circular(8),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: spInkCard(
              color: selected ? SpPal.green : SpPal.card,
              radius: 8,
              width: 1.3,
              shadow: selected ? spHardShadow(context, 2) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon,
                    size: 16, color: selected ? Colors.white : SpPal.green),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: SpTypography.labelMd.copyWith(
                    color: selected ? Colors.white : SpPal.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SpSubPage(
      eyebrow: l10n.expertsEyebrow,
      title: l10n.expertsTitle,
      subtitle: l10n.expertsSubtitle,
      pattern: SpTatreezPattern.flower,
      trailing: _ChatsButton(),
      children: [
        // Specialty filter only makes sense once there are several kinds.
        if (specialties.length > 1) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                chip(l10n.expertsAll, null, Icons.groups_outlined),
                for (final s in specialties)
                  chip(specialtyLabel(l10n, s), s, s.icon),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (shown.isEmpty)
          SpEmptyState(
            icon: Icons.person_search_outlined,
            title: l10n.expertsEmpty,
            body: '',
          )
        else
          for (final e in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ExpertCard(expert: e),
            ),
      ],
    );
  }
}

/// Chat bubble icon with the unread count, for page headers.
class _ChatsButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(myUnreadChatsProvider);
    return IconButton(
      key: const Key('open-chats'),
      tooltip: AppLocalizations.of(context)!.chatsTitle,
      onPressed: () => context.push(AppRoutes.chats),
      icon: Badge(
        isLabelVisible: unread > 0,
        backgroundColor: SpPal.red,
        label: Text('$unread'),
        child: const Icon(Icons.forum_outlined, color: SpPal.ink),
      ),
    );
  }
}

class ExpertCard extends ConsumerWidget {
  const ExpertCard({super.key, required this.expert, this.compact = false});

  final Expert expert;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final e = expert;

    return InkWell(
      key: Key('expert-${e.id}'),
      onTap: () => context.push(AppRoutes.expert(e.id)),
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: spInkCard(shadow: spHardShadow(context, 3)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpAvatarArch(initials: e.initials(context), size: 58),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.name.of(context),
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(e.specialty.icon, size: 14, color: SpPal.red),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          specialtyLabel(l10n, e.specialty),
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.red,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Meta(
                        icon: Icons.location_on_outlined,
                        text: e.city.of(context),
                      ),
                      _Meta(
                        icon: Icons.star_rounded,
                        iconColor: SpPal.amber,
                        text: '${e.rating}',
                      ),
                      _Meta(
                        icon: Icons.workspace_premium_outlined,
                        text: l10n.expertYears(e.yearsExperience),
                      ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 8),
                    Text(
                      e.bio.of(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.labelMd.copyWith(
                        color: SpPal.muted,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            AvailabilityDot(available: e.available),
          ],
        ),
      ),
    );
  }
}

class AvailabilityDot extends StatelessWidget {
  const AvailabilityDot({super.key, required this.available});

  final bool available;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SpInkChip(
      icon: Icons.circle,
      iconColor: available ? SpPal.green : SpPal.amber,
      label: available ? l10n.expertAvailable : l10n.expertBusy,
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, this.iconColor});

  final IconData icon;
  final String text;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: iconColor ?? SpPal.muted),
        const SizedBox(width: 3),
        Text(
          text,
          style: SpTypography.labelSm.copyWith(color: SpPal.ink),
        ),
      ],
    );
  }
}

class ExpertDetailScreen extends ConsumerWidget {
  const ExpertDetailScreen({super.key, required this.expertId});

  final String expertId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    Expert? e;
    for (final x in ref.watch(expertsProvider)) {
      if (x.id == expertId) e = x;
    }
    if (e == null) {
      return SpSubPage(
        title: l10n.expertsTitle,
        children: [
          SpEmptyState(
              icon: Icons.search_off, title: l10n.expertsEmpty, body: ''),
        ],
      );
    }
    final expert = e;
    final session = ref.watch(sessionProvider);
    final rating = ref.watch(expertRatingProvider(expert.id));
    final reviews = [
      for (final r in ref.watch(expertReviewsProvider))
        if (r.expertId == expert.id) r,
    ];
    final hasThread = ref.watch(myThreadsProvider).any(
          (t) => t.expertId == expert.id,
        );

    return SpSubPage(
      eyebrow: specialtyLabel(l10n, expert.specialty).toUpperCase(),
      title: expert.name.of(context),
      pattern: SpTatreezPattern.flower,
      trailing: _ChatsButton(),
      bottomBar: session.role == SessionRole.expert
          ? null
          : Row(
              children: [
                Expanded(
                  child: SpInkButton(
                    key: const Key('expert-chat'),
                    label:
                        hasThread ? l10n.expertContinueChat : l10n.expertChat,
                    icon: Icons.chat_bubble_outline,
                    expand: true,
                    onPressed: () => openChatWith(context, ref, expert),
                  ),
                ),
                if (session.role == SessionRole.customer) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: SpInkButton(
                      key: const Key('expert-book'),
                      label: l10n.visitBook,
                      icon: Icons.event_outlined,
                      color: SpPal.card,
                      textColor: SpPal.green,
                      expand: true,
                      onPressed: () =>
                          context.push(AppRoutes.bookVisit(expert.id)),
                    ),
                  ),
                ],
              ],
            ),
      children: [
        SpEmbroideredPanel(
          child: Row(
            children: [
              SpAvatarArch(initials: expert.initials(context), size: 84),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AvailabilityDot(available: expert.available),
                    const SizedBox(height: 10),
                    _Meta(
                      icon: Icons.location_on_outlined,
                      text: expert.city.of(context),
                    ),
                    const SizedBox(height: 6),
                    _Meta(
                      icon: Icons.star_rounded,
                      iconColor: SpPal.amber,
                      text: '${rating.$1.toStringAsFixed(1)} · '
                          '${l10n.expertReviews(rating.$2)}',
                    ),
                    const SizedBox(height: 6),
                    _Meta(
                      icon: Icons.workspace_premium_outlined,
                      text: l10n.expertYears(expert.yearsExperience),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SpSectionTitle(title: l10n.expertAbout, icon: Icons.person_outline),
        const SizedBox(height: 8),
        Text(
          expert.bio.of(context),
          style: SpTypography.bodyLg.copyWith(color: SpPal.ink, height: 1.6),
        ),
        const SizedBox(height: 22),
        SpSectionTitle(title: l10n.expertServices, icon: expert.specialty.icon),
        const SizedBox(height: 10),
        for (final s in expert.services)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: spInkCard(radius: 10, width: 1.2),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: SpPal.green, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.of(context),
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
        const SizedBox(height: 22),
        SpSectionTitle(
          title: l10n.reviewsTitle,
          icon: Icons.star_outline_rounded,
          trailing: Text(
            rating.$1.toStringAsFixed(1),
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (final r in reviews)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ReviewTile(
              author: r.author,
              stars: r.stars,
              text: r.text,
              date: r.date,
            ),
          ),
      ],
    );
  }
}

/// One written review: name, stars, date and text.
class ReviewTile extends StatelessWidget {
  const ReviewTile({
    super.key,
    required this.author,
    required this.stars,
    required this.text,
    required this.date,
  });

  final String author;
  final int stars;
  final String text;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SpPal.ink.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  author,
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Stars(value: stars),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            MaterialLocalizations.of(context).formatMediumDate(date),
            style: SpTypography.labelSm.copyWith(color: SpPal.muted),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.5),
          ),
        ],
      ),
    );
  }
}
