import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/geo/places.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import 'application/experts_controller.dart';
import 'application/visits_controller.dart';
import '../shell/quick_panels.dart';
import 'book_visit_sheet.dart';
import 'expert_studio.dart';
import '../../core/widgets/sp_motion.dart';

String _t(BuildContext c, String en, String ar) =>
    Localizations.localeOf(c).languageCode == 'ar' ? ar : en;

String visitStatusLabel(AppLocalizations l10n, VisitStatus s) => switch (s) {
      VisitStatus.pending => l10n.visitPending,
      VisitStatus.accepted => l10n.visitAccepted,
      VisitStatus.declined => l10n.visitDeclined,
      VisitStatus.done => l10n.visitDone,
    };

Color visitStatusColor(VisitStatus s) => switch (s) {
      VisitStatus.pending => SpPal.amber,
      VisitStatus.accepted => SpPal.green,
      VisitStatus.declined => SpPal.red,
      VisitStatus.done => SpPal.muted,
    };

/// [visitStatusLabel], knowing that the time of the visit may have passed.
String visitLabelNow(BuildContext context, Visit v, {bool engineer = false}) {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  if (v.expired) return ar ? 'انتهى موعدها' : 'Time passed';
  if (engineer && v.status == VisitStatus.accepted && v.isPast) {
    return ar ? 'بانتظار التقرير' : 'Report missing';
  }
  return visitStatusLabel(AppLocalizations.of(context)!, v.status);
}

class BookVisitScreen extends ConsumerWidget {
  const BookVisitScreen({super.key, required this.expertId});

  final String expertId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final expert = ref.watch(expertsProvider.notifier).byId(expertId);
    return SpSubPage(
      tone: SpPageTone.expert,
      icon: Icons.event_outlined,
      title: l10n.visitTitle,
      subtitle:
          expert == null ? null : l10n.visitSubtitle(expert.name.of(context)),
      pattern: SpTatreezPattern.cypress,
      children: [
        VisitBookingForm(
          expertId: expertId,
          onDone: () {
            // Back to where they came from, with their visits on top.
            final overlay = Navigator.of(context, rootNavigator: true).overlay!;
            spPopOrHome(context);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (overlay.mounted) showMyVisits(overlay.context);
            });
          },
        ),
      ],
    );
  }
}

/// The customer's booked visits.
class MyVisitsScreen extends ConsumerWidget {
  const MyVisitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final visits = ref.watch(myVisitsProvider);

    return SpSubPage(
      tone: SpPageTone.expert,
      icon: Icons.event_outlined,
      title: l10n.visitsTitle,
      pattern: SpTatreezPattern.cypress,
      children: [
        if (visits.isEmpty)
          SpEmptyState(
            icon: Icons.event_outlined,
            title: l10n.visitsEmpty,
            body: '',
            action: SpInkButton(
              label: l10n.expertsSeeAll,
              onPressed: () => spLeavePanel(context).push(AppRoutes.experts),
            ),
          )
        else
          for (final v in visits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VisitCard(visit: v),
            ),
      ],
    );
  }
}

/// One visit; shows accept / decline / done buttons to the engineer.
class VisitCard extends ConsumerWidget {
  const VisitCard({super.key, required this.visit, this.forEngineer = false});

  final Visit visit;
  final bool forEngineer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final v = visit;
    final date = MaterialLocalizations.of(context).formatFullDate(v.day);
    final visits = ref.read(visitsProvider.notifier);
    final expert = ref.watch(expertsProvider.notifier).byId(v.expertId);

    return SpPress(
        child: Container(
      padding: const EdgeInsets.all(12),
      decoration: spInkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  forEngineer
                      ? v.customerName
                      : (expert?.name.of(context) ?? ''),
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              SpInkChip(
                icon: Icons.circle,
                iconColor: v.expired ? SpPal.muted : visitStatusColor(v.status),
                label: visitLabelNow(context, v, engineer: forEngineer),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$date · ${ltr(v.slot)}',
            style: SpTypography.bodyMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${v.address.street}, ${cityIn(context, v.address.city)}'
            '${forEngineer ? ' · ${ltr(v.address.phone)}' : ''}',
            style: SpTypography.labelMd.copyWith(color: SpPal.muted),
          ),
          if (v.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '«${v.note}»',
              style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
            ),
          ],
          if (v.expired) ...[
            const SizedBox(height: 8),
            Text(
              forEngineer
                  ? _t(
                      context,
                      'Its time has passed. Decline it so the customer can book another.',
                      'مضى موعدها دون رد. اعتذر عنها ليحجز الزبون موعداً آخر.')
                  : _t(
                      context,
                      'The engineer did not answer in time. You can book another time.',
                      'لم يردّ المهندس قبل الموعد. يمكنك حجز موعد آخر.'),
              style: SpTypography.labelMd.copyWith(color: SpPal.red),
            ),
          ],
          if (forEngineer && v.status == VisitStatus.pending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SpInkButton(
                    label: l10n.visitDecline,
                    color: SpPal.card,
                    textColor: SpPal.red,
                    expand: true,
                    onPressed: () =>
                        visits.setStatus(v.id, VisitStatus.declined),
                  ),
                ),
                if (!v.expired) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: SpInkButton(
                      key: Key('visit-accept-${v.id}'),
                      label: l10n.visitAccept,
                      expand: true,
                      onPressed: () =>
                          visits.setStatus(v.id, VisitStatus.accepted),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (forEngineer && v.status == VisitStatus.accepted) ...[
            const SizedBox(height: 10),
            SpInkButton(
              key: Key('visit-done-${v.id}'),
              label: l10n.visitMarkDone,
              icon: Icons.assignment_turned_in_outlined,
              color: SpPal.card,
              textColor: SpPal.green,
              expand: true,
              onPressed: () => showVisitReport(context, v),
            ),
          ],
          if (v.report != null) ...[
            const SizedBox(height: 10),
            VisitReportView(visit: v, forEngineer: forEngineer),
          ],
        ],
      ),
    ));
  }
}
