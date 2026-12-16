import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_hero_header.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import 'application/chat_controller.dart';
import 'chat_extras.dart';
import 'application/experts_controller.dart';
import 'expert_page.dart';
import '../auth/presentation/account_gate.dart';
import 'book_visit_sheet.dart';
import '../../core/widgets/sp_motion.dart';

String specialtyLabel(AppLocalizations l10n, ExpertSpecialty s) => switch (s) {
      ExpertSpecialty.agronomist => l10n.specAgronomist,
      ExpertSpecialty.pathologist => l10n.specPathologist,
      ExpertSpecialty.landscaper => l10n.specLandscaper,
      ExpertSpecialty.irrigation => l10n.specIrrigation,
      ExpertSpecialty.gardener => l10n.specGardener,
    };

/// Opens (or creates) the chat between the signed-in person and [expert].
Future<void> openChatWith(
  BuildContext context,
  WidgetRef ref,
  Expert expert,
) async {
  if (!ensureAccount(context, ref,
      why: Localizations.localeOf(context).languageCode == 'ar'
          ? 'سجّل الدخول أو أنشئ حساباً للتحدث مع المهندس مجاناً.'
          : 'Sign in or create an account to talk to the engineer for free.')) {
    return;
  }
  final session = ref.read(sessionProvider);
  final chats = ref.read(chatProvider.notifier);
  final online = await chats.openThreadOnline(expertId: expert.id);
  if (!context.mounted) return;
  final id = online ??
      chats.openThread(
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
  String _query = '';
  bool _onlyAvailable = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final all = ref.watch(visibleExpertsProvider);
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final e in all)
        if ((_filter == null || e.specialty == _filter) &&
            (!_onlyAvailable || e.available) &&
            (q.isEmpty ||
                e.name.of(context).toLowerCase().contains(q) ||
                e.city.of(context).toLowerCase().contains(q) ||
                specialtyLabel(l10n, e.specialty).toLowerCase().contains(q)))
          e,
    ];
    final specialties = [
      for (final s in ExpertSpecialty.values)
        if (all.any((e) => e.specialty == s)) s,
    ];
    final availableCount = all.where((e) => e.available).length;

    Widget chip(String label, bool selected, IconData icon, VoidCallback onTap,
        {Key? key}) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: Material(
          key: key,
          color: selected ? SpPal.indigo : SpPal.card,
          borderRadius: BorderRadius.circular(30),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: selected ? SpPal.indigo : kSpLine),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon,
                      size: 16, color: selected ? Colors.white : SpPal.indigo),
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
        ),
      );
    }

    final search = TextField(
      key: const Key('experts-search'),
      onChanged: (v) => setState(() => _query = v),
      style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
      decoration: InputDecoration(
        hintText: ar
            ? 'ابحث باسم المهندس أو المدينة أو التخصص…'
            : 'Search by name, city or specialty…',
        hintStyle: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        prefixIcon: const Icon(Icons.search, color: SpPal.muted),
        filled: true,
        fillColor: SpPal.card,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: kSpLine),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: kSpLine),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: SpPal.indigo, width: 1.6),
        ),
      ),
    );

    return SpSubPage(
      title: l10n.expertsTitle,
      maxWidth: 1180,
      header: SpHeroHeader(
        icon: Icons.engineering_outlined,
        title: l10n.expertsTitle,
        subtitle: ar
            ? 'تحدّث مع مهندس زراعي مجاناً، أو احجز زيارة لمنزلك أو أرضك.'
            : 'Talk to an agricultural engineer for free, or book a visit.',
        colors: const [Color(0xFF22305E), Color(0xFF2F6B45)],
        stats: [
          SpHeroStat('${all.length}', ar ? 'مهندس' : 'engineers',
              icon: Icons.groups_outlined),
          SpHeroStat(
            '$availableCount',
            ar ? 'متاح الآن' : 'available now',
            icon: Icons.circle,
          ),
          SpHeroStat('${specialties.length}', ar ? 'تخصص' : 'specialties',
              icon: Icons.category_outlined),
        ],
        action: canBookVisit(ref)
            ? SpHeroButton(
                key: const Key('book-visit-banner'),
                label: ar ? 'احجز زيارة لمنزلك' : 'Book a home visit',
                icon: Icons.event_available_outlined,
                color: const Color(0xFF22305E),
                onPressed: () => showBookVisit(context, ref),
              )
            : null,
      ),
      children: [
        search,
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              chip(l10n.expertsAll, _filter == null, Icons.apps_rounded,
                  () => setState(() => _filter = null)),
              for (final s in specialties)
                chip(specialtyLabel(l10n, s), _filter == s, s.icon,
                    () => setState(() => _filter = s)),
              chip(
                  ar ? 'المتاحون فقط' : 'Available only',
                  _onlyAvailable,
                  Icons.bolt_rounded,
                  () => setState(() => _onlyAvailable = !_onlyAvailable),
                  key: const Key('experts-available')),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (shown.isEmpty)
          SpEmptyState(
            icon: Icons.person_search_outlined,
            title: l10n.expertsEmpty,
            body: '',
          )
        else
          LayoutBuilder(builder: (context, c) {
            final perRow = c.maxWidth >= 1000
                ? 3
                : c.maxWidth >= 640
                    ? 2
                    : 1;
            final w = (c.maxWidth - (perRow - 1) * 16) / perRow;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final e in shown)
                  SizedBox(width: w, child: ExpertCard(expert: e)),
              ],
            );
          }),
      ],
    );
  }
}

/// Chat bubble icon with the unread count, for page headers.
class ChatsButton extends ConsumerWidget {
  const ChatsButton({super.key});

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

/// One engineer: a soft card with a coloured top, photo, name, specialty,
/// a few facts, a short bio and the two actions.
class ExpertCard extends ConsumerWidget {
  const ExpertCard({super.key, required this.expert, this.compact = false});

  final Expert expert;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final e = expert;

    Widget fact(IconData icon, String text, {Color color = SpPal.indigo}) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 5),
              Text(
                text,
                style: SpTypography.labelMd.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );

    return SpPress(
        child: Material(
      color: SpPal.card,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('expert-${e.id}'),
        onTap: () => context.push(AppRoutes.expert(e.id)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: kSpLine),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Coloured top with the photo overlapping it.
              SizedBox(
                height: 92,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: [
                            SpPal.indigo.withValues(alpha: 0.9),
                            SpPal.green.withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 16,
                      top: 22,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: SpPal.card,
                          shape: BoxShape.circle,
                        ),
                        child: ExpertAvatar(expert: e, size: 64),
                      ),
                    ),
                    PositionedDirectional(
                      end: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.circle,
                                size: 9,
                                color: e.available ? SpPal.green : SpPal.muted),
                            const SizedBox(width: 5),
                            Text(
                              e.available
                                  ? (ar ? 'متاح' : 'Available')
                                  : (ar ? 'غير متاح' : 'Away'),
                              style: SpTypography.labelSm.copyWith(
                                color: e.available ? SpPal.green : SpPal.muted,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.name.of(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.titleMd.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(e.specialty.icon, size: 15, color: SpPal.red),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            specialtyLabel(l10n, e.specialty),
                            style: SpTypography.labelMd.copyWith(
                              color: SpPal.red,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        fact(Icons.location_on_outlined, e.city.of(context)),
                        fact(
                          Icons.star_rounded,
                          // No ratings yet: "new" instead of a zero.
                          e.rating > 0 ? '${e.rating}' : (ar ? 'جديد' : 'New'),
                          color: SpPal.amber,
                        ),
                        fact(Icons.workspace_premium_outlined,
                            l10n.expertYears(e.yearsExperience)),
                      ],
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 10),
                      Text(
                        e.bio.of(context),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.muted,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),
                    ],
                    if (canBookVisit(ref)) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _CardButton(
                              key: Key('expert-book-${e.id}'),
                              icon: Icons.event_available_outlined,
                              label: l10n.visitBook,
                              filled: true,
                              onTap: () =>
                                  showBookVisit(context, ref, expertId: e.id),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _CardButton(
                              key: Key('expert-msg-${e.id}'),
                              icon: Icons.chat_bubble_outline,
                              label: ar ? 'مراسلة' : 'Message',
                              onTap: () => openChatWith(context, ref, e),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

/// Small pill button on an engineer's card.
class _CardButton extends StatelessWidget {
  const _CardButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : SpPal.green;
    return Material(
      color: filled ? SpPal.green : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(color: SpPal.green, width: filled ? 0 : 1.3),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: SpTypography.labelMd.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Book an engineer's visit" at the top of the engineers page: opens the
/// booking panel, where they pick the engineer.
class BookVisitBanner extends ConsumerWidget {
  const BookVisitBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Material(
      color: const Color(0xFF24543A),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('book-visit-banner'),
        onTap: () => showBookVisit(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.event_available,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ar ? 'احجز زيارة مهندس لمنزلك' : 'Book an engineer visit',
                      style: SpTypography.titleMd.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ar
                          ? 'اختر المهندس واليوم والساعة بخطوة واحدة.'
                          : 'Pick the engineer, day and time in one step.',
                      style: SpTypography.labelMd.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const ShapeDecoration(
                  color: Color(0xFF6B9A1E),
                  shape: StadiumBorder(),
                ),
                child: Text(
                  ar ? 'احجز' : 'Book',
                  style: SpTypography.labelLg.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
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
