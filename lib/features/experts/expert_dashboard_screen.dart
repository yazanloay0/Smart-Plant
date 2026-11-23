import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_brand_mark.dart';
import '../../core/widgets/sp_language_button.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../Admin/application/admins.dart';
import '../Admin/application/home_admin_controller.dart';
import '../profile/edit_profile_screen.dart';
import 'application/chat_controller.dart';
import 'application/experts_controller.dart';
import '../delivery/delivery_map.dart';
import 'application/visits_controller.dart';
import 'chats_screen.dart';
import 'visit_screens.dart';
import 'experts_screen.dart';

/// Home page for engineers and technicians: availability, inbox, profile.
class ExpertDashboardScreen extends ConsumerWidget {
  const ExpertDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    Expert? me;
    for (final e in ref.watch(expertsProvider)) {
      if (e.id == session.expertId) me = e;
    }
    final threads = ref.watch(myThreadsProvider);
    final visits = ref.watch(myVisitsProvider);
    final unread = ref.watch(myUnreadChatsProvider);

    void logout() {
      ref.read(sessionProvider.notifier).signOut();
      context.go(AppRoutes.welcome);
    }

    if (me == null) {
      // Opened without an expert session (e.g. a direct link).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.signIn);
      });
      return const Scaffold(backgroundColor: SpPal.paper);
    }
    final expert = me;

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: SpTatreezBand.subtle(
                        cell: 2.5,
                        pattern: SpTatreezPattern.flower,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          const SpBrandMark(height: 34),
                          const Spacer(),
                          const SpLanguageButton(),
                          IconButton(
                            key: const Key('expert-logout'),
                            tooltip: l10n.logout,
                            onPressed: logout,
                            icon: const Icon(Icons.logout, color: SpPal.red),
                          ),
                        ],
                      ),
                    ),
                    SpPageHeading(
                      eyebrow: l10n.expertDashTitle.toUpperCase(),
                      title: l10n.expertDashHello(expert.name.of(context)),
                      subtitle: specialtyLabel(l10n, expert.specialty),
                      pattern: SpTatreezPattern.flower,
                    ),
                    const SizedBox(height: 18),
                    if (!expert.approved)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: spInkCard(
                            color: const Color(0xFFF8E6E3),
                            radius: 10,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.hourglass_top, color: SpPal.red),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.expertPending,
                                  style: SpTypography.labelLg.copyWith(
                                    color: SpPal.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    SpEmbroideredPanel(
                      child: Row(
                        children: [
                          SpAvatarArch(
                            initials: expert.initials(context),
                            size: 64,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.expertDashAvailable,
                                  style: SpTypography.labelLg.copyWith(
                                    color: SpPal.ink,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.expertDashAvailableSub,
                                  style: SpTypography.labelMd.copyWith(
                                    color: SpPal.muted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            key: const Key('expert-available'),
                            value: expert.available,
                            onChanged: (v) => ref
                                .read(expertsProvider.notifier)
                                .setAvailable(expert.id, v),
                            activeThumbColor: Colors.white,
                            activeTrackColor: SpPal.green,
                            inactiveThumbColor: SpPal.ink,
                            inactiveTrackColor: SpPal.stone,
                            trackOutlineColor:
                                const WidgetStatePropertyAll(SpPal.ink),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _Stat(
                            icon: Icons.mark_chat_unread_outlined,
                            color: SpPal.red,
                            value: '$unread',
                            label: l10n.expertDashUnread,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Stat(
                            icon: Icons.forum_outlined,
                            color: SpPal.green,
                            value: '${threads.length}',
                            label: l10n.expertDashChats,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Stat(
                            icon: Icons.star_rounded,
                            color: SpPal.amber,
                            value: '${expert.rating}',
                            label: l10n.expertDashRating,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SpSectionTitle(
                      title: l10n.visitRequests,
                      icon: Icons.event_outlined,
                    ),
                    const SizedBox(height: 10),
                    if (visits.isEmpty)
                      Text(
                        l10n.visitsEmpty,
                        style: SpTypography.bodyMd.copyWith(
                          color: SpPal.muted,
                        ),
                      )
                    else ...[
                      DeliveryMap(
                        height: 220,
                        showWarehouse: false,
                        pins: [
                          for (final v in visits)
                            if (v.status == VisitStatus.pending ||
                                v.status == VisitStatus.accepted)
                              MapPin(
                                point: v.address.point,
                                kind: MapPinKind.customer,
                                label: v.customerName,
                              ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      for (final v in visits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: VisitCard(visit: v, forEngineer: true),
                        ),
                    ],
                    const SizedBox(height: 24),
                    SpSectionTitle(
                      title: l10n.expertDashInbox,
                      icon: Icons.inbox_outlined,
                      trailing: SpInkButton(
                        key: const Key('expert-new-chat'),
                        label: l10n.expertNewChat,
                        icon: Icons.edit_outlined,
                        onPressed: () => _startChat(context, ref, expert.id),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (threads.isEmpty)
                      Text(
                        l10n.chatsEmptyTitle,
                        style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                      )
                    else
                      ThreadList(threads: threads),
                    const SizedBox(height: 24),
                    SpSectionTitle(
                      title: l10n.expertDashProfile,
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 10),
                    ExpertCard(expert: expert),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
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

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: spInkCard(shadow: spHardShadow(context, 3)),
      child: Column(
        children: [
          SpIconBadge(icon: icon, color: color, size: 34),
          const SizedBox(height: 8),
          Text(
            value,
            style: SpTypography.headlineMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SpTypography.labelSm.copyWith(color: SpPal.muted),
          ),
        ],
      ),
    );
  }
}
