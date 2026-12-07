import '../feedback/feedback.dart';
import 'package:flutter/material.dart';
import '../notifications/notifications_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_auto_grid.dart';
import '../../core/widgets/staff_shell.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../Admin/application/admins.dart';
import '../Admin/application/home_admin_controller.dart';
import 'application/chat_controller.dart';
import 'application/expert_reviews.dart';
import 'application/experts_controller.dart';
import '../delivery/delivery_map.dart';
import 'application/visits_controller.dart';
import 'chats_screen.dart';
import 'expert_studio.dart';
import 'messages_panel.dart';
import 'visit_screens.dart';
import '../posts/posts.dart';
import 'expert_profile_form.dart';

/// The engineer's dashboard: their day as a timeline, requests to answer
/// in place, a week calendar to close times, visits with reports, reviews
/// to answer, messages, posts and the public profile.
class ExpertDashboardScreen extends ConsumerWidget {
  const ExpertDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final session = ref.watch(sessionProvider);
    Expert? me;
    for (final e in ref.watch(expertsProvider)) {
      if (e.id == session.expertId) me = e;
    }
    final threads = ref.watch(myThreadsProvider);
    final visits = ref.watch(myVisitsProvider);
    final unread = ref.watch(myUnreadChatsProvider);

    if (me == null) {
      // Opened without an engineer session (e.g. a direct link).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.signIn);
      });
      return const Scaffold(backgroundColor: SpPal.paper);
    }
    final expert = me;
    final requests = [
      for (final v in visits)
        if (v.status == VisitStatus.pending) v,
    ];
    final toReply = [
      for (final r in ref.watch(expertReviewsProvider))
        if (r.expertId == expert.id && r.id != null && r.reply == null) r,
    ].length;

    Widget muted(String t) => Text(
          t,
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        );

    return StaffShell(
      roleLabel: ar ? 'مهندس زراعي' : 'Agronomist',
      userName: expert.name.of(context),
      subtitle: expert.city.of(context),
      photo: expert.photo,
      maxContentWidth: 1800,
      topActions: [
        notificationsTopAction(context, ref),
        StaffTopAction(
          keyName: 'messages',
          icon: Icons.chat_bubble_outline,
          label: ar ? 'الرسائل' : 'Messages',
          badge: unread,
          onTap: () => showMessagesPanel(context),
        ),
        StaffTopAction(
          keyName: 'requests',
          icon: Icons.notifications_none_rounded,
          label: ar ? 'طلبات زيارة' : 'Visit requests',
          badge: requests.length,
          section: 'visits',
        ),
        StaffTopAction(
          keyName: 'calendar',
          icon: Icons.calendar_month_outlined,
          label: ar ? 'جدولي' : 'My week',
          section: 'calendar',
        ),
        StaffTopAction(
          keyName: 'reviews',
          icon: Icons.star_outline_rounded,
          label: ar ? 'تقييمات بانتظار الرد' : 'Reviews to answer',
          badge: toReply,
          section: 'reviews',
        ),
        StaffTopAction(
          keyName: 'page',
          icon: Icons.person_search_outlined,
          label: ar ? 'صفحتي كما يراها العميل' : 'My page as customers see it',
          onTap: () => openExpertPublicPage(context, expert),
        ),
        StaffTopAction(
          keyName: 'new-post',
          icon: Icons.edit_note,
          label: ar ? 'نصيحة جديدة' : 'New tip',
          section: 'posts',
          primary: true,
        ),
      ],
      onLogout: () {
        ref.read(sessionProvider.notifier).signOut();
        context.go(AppRoutes.welcome);
      },
      sections: [
        // ── Overview: the day ──
        StaffSection(
          icon: Icons.wb_sunny_outlined,
          label: ar ? 'يومي' : 'My day',
          keyName: 'overview',
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!expert.approved)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: spInkCard(
                    color: const Color(0xFFF8E6E3),
                    radius: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.hourglass_top, color: SpPal.red),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.expertPending,
                          style:
                              SpTypography.labelLg.copyWith(color: SpPal.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ExpertTodayCard(expert: expert),
              const SizedBox(height: 18),
              StaffPanel(
                title: requests.isEmpty
                    ? (ar ? 'طلبات الزيارة' : 'Visit requests')
                    : (ar
                        ? 'طلبات بانتظارك (${requests.length})'
                        : 'Requests waiting (${requests.length})'),
                icon: Icons.notifications_active_outlined,
                child: VisitRequestsGrid(requests: requests),
              ),
              SpAutoGrid(
                minTile: 460,
                maxColumns: 2,
                gap: 16,
                children: [
                  ExpertImpactCard(expert: expert),
                  StaffPanel(
                    title: ar ? 'آخر الرسائل' : 'Latest messages',
                    icon: Icons.forum_outlined,
                    trailing: TextButton(
                      onPressed: () => showMessagesPanel(context),
                      child: Text(ar ? 'كل الرسائل' : 'All messages'),
                    ),
                    child: threads.isEmpty
                        ? muted(l10n.chatsEmptyTitle)
                        : ThreadList(
                            threads: threads.take(3).toList(),
                            // Opens it in the Messages section, not a page.
                            onOpen: (id) {
                              inboxOpenRequest.value = id;
                              StaffShell.goTo(context, 'messages');
                            },
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // ── The week ──
        StaffSection(
          icon: Icons.calendar_month_outlined,
          label: ar ? 'جدولي' : 'My week',
          keyName: 'calendar',
          builder: (context) => ExpertWeekCalendar(expert: expert),
        ),
        // ── Visits ──
        StaffSection(
          icon: Icons.event_outlined,
          label: ar ? 'الزيارات' : 'Visits',
          keyName: 'visits',
          badge: requests.length,
          builder: (context) => _VisitsBoard(visits: visits),
        ),
        // ── Messages ──
        StaffSection(
          icon: Icons.forum_outlined,
          label: ar ? 'الرسائل' : 'Messages',
          keyName: 'messages',
          badge: unread,
          action: SpInkButton(
            key: const Key('expert-new-chat'),
            label: l10n.expertNewChat,
            icon: Icons.edit_outlined,
            onPressed: () => _startChat(context, ref, expert.id),
          ),
          builder: (context) => InboxTwoPane(
            threads: threads,
            empty: muted(l10n.chatsEmptyTitle),
          ),
        ),
        // ── Reviews ──
        StaffSection(
          icon: Icons.star_outline_rounded,
          label: ar ? 'التقييمات' : 'Reviews',
          keyName: 'reviews',
          badge: toReply,
          builder: (context) => ExpertReviewsSection(expert: expert),
        ),
        StaffSection(
          icon: Icons.campaign_outlined,
          label: ar ? 'منشوراتي' : 'My posts',
          keyName: 'posts',
          builder: (context) => const MyPostsSection(),
        ),
        StaffSection(
          icon: Icons.badge_outlined,
          label: ar ? 'ملفي' : 'My profile',
          keyName: 'profile',
          builder: (context) =>
              ExpertProfileForm(key: ValueKey(expert.id), expert: expert),
        ),
        StaffSection(
          icon: Icons.support_agent_outlined,
          label: ar ? 'الشكاوى والملاحظات' : 'Complaints & feedback',
          keyName: 'feedback',
          builder: (context) => const FeedbackPanel(),
        ),
      ],
    );
  }
}

enum _VisitFilter { waiting, upcoming, done, all }

/// All the engineer's visits: filter chips, the map of the open ones and
/// the cards (accept, decline, write the report).
class _VisitsBoard extends StatefulWidget {
  const _VisitsBoard({required this.visits});

  final List<Visit> visits;

  @override
  State<_VisitsBoard> createState() => _VisitsBoardState();
}

class _VisitsBoardState extends State<_VisitsBoard> {
  _VisitFilter? _filter;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final visits = widget.visits;
    List<Visit> of(_VisitFilter f) => [
          for (final v in visits)
            if (switch (f) {
              _VisitFilter.waiting => v.status == VisitStatus.pending,
              _VisitFilter.upcoming => v.status == VisitStatus.accepted,
              _VisitFilter.done => v.status == VisitStatus.done,
              _VisitFilter.all => true,
            })
              v,
        ];
    final filter = _filter ??
        (of(_VisitFilter.waiting).isNotEmpty
            ? _VisitFilter.waiting
            : _VisitFilter.upcoming);
    final shown = of(filter);
    if (filter == _VisitFilter.done || filter == _VisitFilter.all) {
      shown.sort((a, b) => b.day.compareTo(a.day));
    }
    final open = [
      for (final v in visits)
        if (v.status == VisitStatus.pending || v.status == VisitStatus.accepted)
          v,
    ];

    String label(_VisitFilter f) => switch (f) {
          _VisitFilter.waiting => ar ? 'بانتظارك' : 'Waiting',
          _VisitFilter.upcoming => ar ? 'القادمة' : 'Upcoming',
          _VisitFilter.done => ar ? 'المنتهية' : 'Done',
          _VisitFilter.all => ar ? 'الكل' : 'All',
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in _VisitFilter.values)
              ChoiceChip(
                key: Key('visits-filter-${f.name}'),
                label: Text('${label(f)} (${of(f).length})'),
                selected: f == filter,
                onSelected: (_) => setState(() => _filter = f),
                selectedColor: SpPal.green,
                labelStyle: SpTypography.labelMd.copyWith(
                  color: f == filter ? Colors.white : SpPal.ink,
                  fontWeight: FontWeight.w800,
                ),
                side: const BorderSide(color: kSpLine),
                showCheckmark: false,
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (open.isNotEmpty && filter != _VisitFilter.done) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: DeliveryMap(
              height: 260,
              showWarehouse: false,
              pins: [
                for (final v in open)
                  MapPin(
                    point: v.address.point,
                    kind: MapPinKind.customer,
                    label: v.customerName,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (shown.isEmpty)
          Text(
            ar ? 'لا توجد زيارات.' : 'No visits here.',
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          )
        else
          SpAutoGrid(
            minTile: 380,
            maxColumns: 3,
            children: [
              for (final v in shown) VisitCard(visit: v, forEngineer: true),
            ],
          ),
      ],
    );
  }
}

/// Lets the engineer pick the admin or a customer and opens that chat.
Future<void> _startChat(
  BuildContext context,
  WidgetRef ref,
  String expertId,
) async {
  final l10n = AppLocalizations.of(context)!;
  final customers = [
    for (final c in ref.read(customersProvider))
      if (c.isActive) c,
  ];

  Widget option(
    BuildContext sheetContext,
    IconData icon,
    String title,
    String subtitle,
    (ChatSender, String) value,
  ) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: () => Navigator.pop(sheetContext, value),
          borderRadius: BorderRadius.circular(10),
          child: Ink(
            padding: const EdgeInsets.all(10),
            decoration: spInkCard(radius: 10, width: 1.2),
            child: Row(
              children: [
                SpIconBadge(icon: icon, size: 36),
                const SizedBox(width: 10),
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
                      Text(
                        subtitle,
                        style: SpTypography.labelSm.copyWith(
                          color: SpPal.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: SpPal.ink),
              ],
            ),
          ),
        ),
      );

  final picked = await showModalBottomSheet<(ChatSender, String)>(
    context: context,
    isScrollControlled: true,
    backgroundColor: SpPal.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      side: BorderSide(color: Color(0x4D201B16)),
    ),
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          children: [
            const SpTatreezBand.subtle(cell: 2),
            const SizedBox(height: 14),
            Text(
              l10n.expertChooseRecipient,
              style: SpTypography.titleMd.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            option(
              sheetContext,
              Icons.admin_panel_settings_outlined,
              l10n.chatAdmin,
              kAdmins.map((a) => a.name).join(' · '),
              (ChatSender.admin, 'Admin'),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.expertCustomers,
              style: SpTypography.labelMd.copyWith(
                color: SpPal.red,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            for (final c in customers)
              option(
                sheetContext,
                Icons.person_outline,
                c.name,
                '${c.email} · ${c.city}',
                (ChatSender.customer, c.name),
              ),
          ],
        ),
      ),
    ),
  );

  if (picked == null || !context.mounted) return;
  final id = ref.read(chatProvider.notifier).openThread(
        expertId: expertId,
        withRole: picked.$1,
        withName: picked.$2,
      );
  context.push(AppRoutes.chat(id));
}
