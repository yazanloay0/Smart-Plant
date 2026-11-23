import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../delivery/delivery_map.dart';
import '../profile/application/account_controllers.dart';
import 'application/experts_controller.dart';
import 'application/visits_controller.dart';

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

/// Customer picks a day, a two-hour window and one of their addresses.
class BookVisitScreen extends ConsumerStatefulWidget {
  const BookVisitScreen({super.key, required this.expertId});

  final String expertId;

  @override
  ConsumerState<BookVisitScreen> createState() => _BookVisitScreenState();
}

class _BookVisitScreenState extends ConsumerState<BookVisitScreen> {
  late final List<DateTime> _days;
  late DateTime _day;
  String? _slot;
  String? _addressId;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    final t = DateTime.now();
    // Next 10 days, Fridays off.
    _days = [
      for (var i = 1; i <= 12; i++)
        if (DateTime(t.year, t.month, t.day + i).weekday != DateTime.friday)
          DateTime(t.year, t.month, t.day + i),
    ].take(10).toList();
    _day = _days.first;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit(Address? address) {
    final l10n = AppLocalizations.of(context)!;
    if (_slot == null || address == null) {
      spSnack(context, l10n.visitPickAll);
      return;
    }
    ref.read(visitsProvider.notifier).request(
          expertId: widget.expertId,
          customerName: ref.read(sessionProvider).name,
          day: _day,
          slot: _slot!,
          address: address,
          note: _note.text,
        );
    spSnack(context, l10n.visitSent);
    context.pushReplacement(AppRoutes.visits);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final loc = MaterialLocalizations.of(context);
    final expert = ref.watch(expertsProvider.notifier).byId(widget.expertId);
    final book = ref.watch(addressesProvider);
    ref.watch(visitsProvider);
    final visits = ref.read(visitsProvider.notifier);

    Address? address = book.defaultAddress;
    for (final a in book.addresses) {
      if (a.id == _addressId) address = a;
    }

    Widget choice({
      required bool selected,
      required bool enabled,
      required String label,
      String? sub,
      required VoidCallback onTap,
      Key? key,
    }) =>
        InkWell(
          key: key,
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(8),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: !enabled
                  ? SpPal.stone
                  : selected
                      ? SpPal.green
                      : SpPal.card,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: enabled ? SpPal.ink : SpPal.muted,
                width: 1.2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: SpTypography.labelLg.copyWith(
                    color: selected ? Colors.white : SpPal.ink,
                    fontWeight: FontWeight.w800,
                    decoration: enabled ? null : TextDecoration.lineThrough,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub,
                    style: SpTypography.labelSm.copyWith(
                      color: selected ? Colors.white70 : SpPal.muted,
                    ),
                  ),
              ],
            ),
          ),
        );

    return SpSubPage(
      title: l10n.visitTitle,
      subtitle:
          expert == null ? null : l10n.visitSubtitle(expert.name.of(context)),
      pattern: SpTatreezPattern.cypress,
      bottomBar: SpInkButton(
        key: const Key('visit-submit'),
        label: l10n.visitSubmit,
        icon: Icons.event_available,
        expand: true,
        onPressed: () => _submit(address),
      ),
      children: [
        Text(
          l10n.visitDay,
          style: SpTypography.labelLg.copyWith(
            color: SpPal.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 58,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final d = _days[i];
              return choice(
                key: Key('visit-day-$i'),
                selected: d == _day,
                enabled: true,
                label: '${d.day}',
                sub: '${loc.narrowWeekdays[d.weekday % 7]} · '
                    '${loc.formatMonthYear(d).split(' ').first}',
                onTap: () => setState(() {
                  _day = d;
                  _slot = null;
                }),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.visitTime,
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
            for (final (i, s) in kVisitSlots.indexed)
              choice(
                key: Key('visit-slot-$i'),
                selected: s == _slot,
                enabled: !visits.isTaken(widget.expertId, _day, s),
                label: ltr(s),
                onTap: () => setState(() => _slot = s),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.visitWhere,
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.push(AppRoutes.addresses),
              child: Text(
                l10n.checkoutAddAddress,
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.red,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in book.addresses)
              choice(
                selected: a.id == address?.id,
                enabled: true,
                label: a.label,
                sub: '${a.street}, ${a.city}',
                onTap: () => setState(() => _addressId = a.id),
              ),
          ],
        ),
        if (address != null) ...[
          const SizedBox(height: 10),
          DeliveryMap(
            key: ValueKey(address.id),
            height: 180,
            showWarehouse: false,
            pins: [
              MapPin(
                point: address.point,
                kind: MapPinKind.customer,
                label: address.label,
              ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        SpInkField(
          controller: _note,
          label: l10n.visitNote,
          hint: l10n.visitNoteHint,
          maxLines: 3,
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
              onPressed: () => context.push(AppRoutes.experts),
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

    return Container(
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
                iconColor: visitStatusColor(v.status),
                label: visitStatusLabel(l10n, v.status),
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
            '${v.address.street}, ${v.address.city}'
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
            ),
          ],
          if (forEngineer && v.status == VisitStatus.accepted) ...[
            const SizedBox(height: 10),
            SpInkButton(
              label: l10n.visitMarkDone,
              color: SpPal.card,
              textColor: SpPal.green,
              expand: true,
              onPressed: () => visits.setStatus(v.id, VisitStatus.done),
            ),
          ],
        ],
      ),
    );
  }
}
