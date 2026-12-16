import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_profile_layout.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../posts/posts.dart';
import '../profile/edit_profile_screen.dart';
import 'application/chat_controller.dart';
import 'application/expert_reviews.dart';
import 'application/experts_controller.dart';
import 'chat_extras.dart';
import 'experts_screen.dart';
import 'book_visit_sheet.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// The engineer's round photo, or their initials when there is none.
class ExpertAvatar extends StatelessWidget {
  const ExpertAvatar({super.key, required this.expert, this.size = 58});

  final Expert expert;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (expert.photo == null) {
      return SpAvatarArch(initials: expert.initials(context), size: size);
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: size > 70 ? 4 : 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: spImage(expert.photo!, fit: BoxFit.cover),
    );
  }
}

/// The engineer's page: cover, photo and numbers, about and services, then
/// their posts (with likes and comments) and what customers said.
class ExpertDetailScreen extends ConsumerStatefulWidget {
  const ExpertDetailScreen({super.key, required this.expertId});

  final String expertId;

  @override
  ConsumerState<ExpertDetailScreen> createState() => _ExpertDetailScreenState();
}

class _ExpertDetailScreenState extends ConsumerState<ExpertDetailScreen> {
  bool _showReviews = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Expert? e;
    for (final x in ref.watch(expertsProvider)) {
      if (x.id == widget.expertId) e = x;
    }
    if (e == null) {
      return SpSubPage(
        tone: SpPageTone.expert,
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
    final serverId = ref.read(expertsProvider.notifier).serverIdOf(expert.id);
    final posts = serverId == null
        ? const <Post>[]
        : ref.watch(expertPostsProvider(serverId)).value ?? const <Post>[];
    final hasThread =
        ref.watch(myThreadsProvider).any((t) => t.expertId == expert.id);
    final canContact = session.role == SessionRole.customer ||
        session.role == SessionRole.admin;

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: SpProfileLayout(
            side: [
              _Header(
                expert: expert,
                rating: rating.$1,
                reviewCount: rating.$2,
                postCount: posts.length,
              ),
              if (canContact)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: SpInkButton(
                          key: const Key('expert-chat'),
                          label: hasThread
                              ? l10n.expertContinueChat
                              : _t(context, 'Message me', 'راسلني'),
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
                            onPressed: () => showBookVisit(context, ref,
                                expertId: expert.id),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              _AboutCard(expert: expert),
            ],
            main: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: _Tab(
                        icon: Icons.article_outlined,
                        label:
                            '${_t(context, 'Posts', 'المنشورات')} (${posts.length})',
                        selected: !_showReviews,
                        onTap: () => setState(() => _showReviews = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Tab(
                        icon: Icons.star_outline_rounded,
                        label:
                            '${_t(context, 'Reviews', 'التقييمات')} (${reviews.length})',
                        selected: _showReviews,
                        onTap: () => setState(() => _showReviews = true),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _showReviews
                      ? [
                          if (session.role == SessionRole.customer)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                key: const Key('expert-rate'),
                                onPressed: () => rateExpert(
                                  context,
                                  ref,
                                  expert.id,
                                  expert.name.of(context),
                                ),
                                icon: const Icon(Icons.star_rounded,
                                    color: SpPal.amber),
                                label: Text(l10n.rateExpert),
                                style: TextButton.styleFrom(
                                    foregroundColor: SpPal.ink),
                              ),
                            ),
                          if (reviews.isEmpty)
                            _empty(
                                context,
                                _t(context, 'No reviews yet.',
                                    'لا توجد تقييمات بعد.')),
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
                        ]
                      : [
                          if (posts.isEmpty)
                            _empty(
                                context,
                                _t(context, 'No posts yet.',
                                    'لم ينشر أي منشورات بعد.')),
                          for (final p in posts)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: PostCard(post: p),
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

  Widget _empty(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.expert,
    required this.rating,
    required this.reviewCount,
    required this.postCount,
  });

  final Expert expert;
  final double rating;
  final int reviewCount;
  final int postCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final e = expert;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final coverH = wide ? 200.0 : 150.0;
    const photo = 104.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: spInkCard(radius: 22),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: coverH + photo / 2,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                SizedBox(
                  height: coverH,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset('assets/images/welcome_2.jpg',
                          fit: BoxFit.cover),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x992A3A5E), Color(0xEE2A3A5E)],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: 0,
                        end: 0,
                        bottom: 0,
                        child: SpTatreezBand(
                          cell: 2.5,
                          pattern: SpTatreezPattern.flower,
                          tint: Colors.white.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  start: 4,
                  top: 4,
                  child: Material(
                    color: Colors.black26,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () => spPopOrHome(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 20,
                  top: coverH - photo / 2,
                  child: ExpertAvatar(expert: e, size: photo),
                ),
                PositionedDirectional(
                  end: 16,
                  top: coverH + 14,
                  child: AvailabilityDot(available: e.available),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        e.name.of(context),
                        style: SpTypography.titleMd.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w900,
                          fontSize: 21,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.verified, color: SpPal.green, size: 20),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(e.specialty.icon, size: 15, color: SpPal.red),
                    const SizedBox(width: 4),
                    Text(
                      specialtyLabel(l10n, e.specialty),
                      style: SpTypography.labelMd.copyWith(
                        color: SpPal.red,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.location_on_outlined,
                        size: 15, color: SpPal.muted),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        e.city.of(context),
                        overflow: TextOverflow.ellipsis,
                        style:
                            SpTypography.labelMd.copyWith(color: SpPal.muted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
            child: Row(
              children: [
                _Count(
                  value: rating.toStringAsFixed(1),
                  label: _t(context, 'Rating', 'التقييم'),
                  icon: Icons.star_rounded,
                  color: SpPal.amber,
                ),
                _Count(
                  value: '$reviewCount',
                  label: _t(context, 'Reviews', 'تقييم'),
                  icon: Icons.reviews_outlined,
                ),
                _Count(
                  value: '${e.yearsExperience}',
                  label: _t(context, 'Years', 'سنة خبرة'),
                  icon: Icons.workspace_premium_outlined,
                ),
                _Count(
                  value: '$postCount',
                  label: _t(context, 'Posts', 'منشور'),
                  icon: Icons.article_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.value,
    required this.label,
    required this.icon,
    this.color = SpPal.green,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 15, color: color),
                  const SizedBox(width: 4),
                  Text(
                    value,
                    style: SpTypography.titleMd.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ],
          ),
        ),
      );
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.expert});

  final Expert expert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: spInkCard(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.expertAbout,
            style: SpTypography.labelLg.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (expert.bio.of(context).isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              expert.bio.of(context),
              style:
                  SpTypography.bodyMd.copyWith(color: SpPal.ink, height: 1.6),
            ),
          ],
          if (expert.services.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              l10n.expertServices,
              style: SpTypography.labelLg.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in expert.services)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: SpPal.green.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: SpPal.green.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle,
                            size: 15, color: SpPal.green),
                        const SizedBox(width: 6),
                        Text(
                          s.of(context),
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? SpPal.green : SpPal.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? SpPal.green : kSpLine),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 17, color: selected ? Colors.white : SpPal.green),
              const SizedBox(width: 6),
              Text(
                label,
                style: SpTypography.labelLg.copyWith(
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
}
