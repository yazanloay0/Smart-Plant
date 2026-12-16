import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/geo/places.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_popover.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/presentation/account_gate.dart';
import '../profile/address_form.dart';
import '../profile/application/account_controllers.dart';
import '../shell/quick_panels.dart';
import 'application/experts_controller.dart';
import 'application/visits_controller.dart';
import 'expert_page.dart';
import 'experts_screen.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

/// Whether the person here may book a visit: a customer, or a visitor (who
/// is asked to sign in first). Engineers, companies and the admin don't.
bool canBookVisit(WidgetRef ref) {
  final s = ref.watch(sessionProvider);
  return !s.signedIn || s.role == SessionRole.customer;
}

/// Books an engineer's visit straight from where the person is: a quick
/// panel over the page (no page of its own). With [expertId] that engineer
/// is picked; without it they choose one inside the panel.
Future<void> showBookVisit(
  BuildContext context,
  WidgetRef ref, {
  String? expertId,
}) async {
  final ar = _ar(context);
  if (!ensureAccount(context, ref,
      why: ar
          ? 'سجّل الدخول أو أنشئ حساباً لحجز زيارة مهندس.'
          : 'Sign in or create an account to book a visit.')) {
    return;
  }
  final l10n = AppLocalizations.of(context)!;
  final overlay = Navigator.of(context, rootNavigator: true).overlay!;
  final booked = await showSpPopover<bool>(
    context,
    title: l10n.visitTitle,
    icon: Icons.event_available_outlined,
    builder: (ctx) => SpPanelScope(
      child: VisitBookingForm(
        expertId: expertId,
        onDone: () => Navigator.of(ctx).pop(true),
      ),
    ),
  );
  // Sent: show their visits, so they see the request waiting.
  if (booked == true && overlay.mounted) showMyVisits(overlay.context);
}

/// Pick the engineer (when not given), a day, a two-hour window and one of
/// the customer's addresses, then send. Used in the quick panel and on the
/// booking page.
class VisitBookingForm extends ConsumerStatefulWidget {
  const VisitBookingForm({super.key, this.expertId, required this.onDone});

  final String? expertId;

  /// Called once the request is sent.
  final VoidCallback onDone;

  @override
  ConsumerState<VisitBookingForm> createState() => _VisitBookingFormState();
}

class _VisitBookingFormState extends ConsumerState<VisitBookingForm> {
  late DateTime _day;
  String? _expertId;
  String? _slot;
  String? _addressId;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _expertId = widget.expertId;
    _day = _daysFor(null).first;
  }

  /// The next 10 days the engineer works (without one: Saturday to
  /// Thursday).
  List<DateTime> _daysFor(Expert? expert) {
    final t = DateTime.now();
    final works = expert?.workDays ?? kDefaultWorkDays;
    return [
      for (var i = 1; i <= 30; i++)
        if (works.contains(DateTime(t.year, t.month, t.day + i).weekday))
          DateTime(t.year, t.month, t.day + i),
    ].take(10).toList();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit(Expert? expert, Address? address) {
    final l10n = AppLocalizations.of(context)!;
    if (expert == null || _slot == null || address == null) {
      spSnack(
        context,
        expert == null
            ? (_ar(context) ? 'اختر المهندس' : 'Pick an engineer')
            : l10n.visitPickAll,
      );
      return;
    }
    ref.read(visitsProvider.notifier).request(
          expertId: expert.id,
          customerName: ref.read(sessionProvider).name,
          day: _day,
          slot: _slot!,
          address: address,
          note: _note.text,
        );
    spSnack(context, l10n.visitSent);
    widget.onDone();
  }

  Text _label(String text) => Text(
        text,
        style: SpTypography.labelLg.copyWith(
          color: SpPal.ink,
          fontWeight: FontWeight.w900,
        ),
      );

  Widget _choice({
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
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: !enabled
                ? SpPal.stone
                : selected
                    ? SpPal.green
                    : SpPal.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? SpPal.green : (enabled ? kSpLine : SpPal.muted),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ar = _ar(context);
    final loc = MaterialLocalizations.of(context);
    final book = ref.watch(addressesProvider);
    ref.watch(visitsProvider);
    final visits = ref.read(visitsProvider.notifier);

    // Engineers to choose from: available ones first, best rated first.
    final experts = [...ref.watch(visibleExpertsProvider)]..sort((a, b) {
        if (a.available != b.available) return a.available ? -1 : 1;
        return b.rating.compareTo(a.rating);
      });
    Expert? expert;
    for (final e in experts) {
      if (e.id == _expertId) expert = e;
    }
    // Nothing picked yet: the best available engineer.
    if (expert == null && widget.expertId == null) {
      for (final e in experts) {
        if (e.available) {
          expert = e;
          break;
        }
      }
    }
    // Only the days this engineer works; keep the picked day on one of them.
    final days = _daysFor(expert);
    if (days.isNotEmpty && !days.contains(_day)) _day = days.first;

    // Slots the engineer closed or that someone else booked.
    final busy = expert == null
        ? const <String, String>{}
        : (ref.watch(expertBusyProvider(expert.id)).value ?? const {});

    Address? address = book.defaultAddress;
    for (final a in book.addresses) {
      if (a.id == _addressId) address = a;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. The engineer.
        _label(ar ? 'المهندس' : 'Engineer'),
        const SizedBox(height: 8),
        if (widget.expertId != null && expert != null)
          _ExpertLine(expert: expert)
        else
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: experts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final e = experts[i];
                final selected = e.id == expert?.id;
                return _ExpertChip(
                  key: Key('visit-expert-${e.id}'),
                  expert: e,
                  selected: selected,
                  onTap: () => setState(() {
                    _expertId = e.id;
                    _slot = null;
                  }),
                );
              },
            ),
          ),
        if (expert != null && !expert.available) ...[
          const SizedBox(height: 6),
          Text(
            ar
                ? 'هذا المهندس غير متاح حالياً، وقد يتأخر رده.'
                : 'This engineer is away for now; the reply may take longer.',
            style: SpTypography.labelSm.copyWith(color: SpPal.red),
          ),
        ],
        const SizedBox(height: 18),

        // 2. The day.
        _label(l10n.visitDay),
        const SizedBox(height: 8),
        SizedBox(
          height: 58,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final d = days[i];
              return _choice(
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

        // 3. The time.
        _label(l10n.visitTime),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, s)
                in (expert?.workSlots ?? kDefaultVisitSlots).indexed)
              _choice(
                key: Key('visit-slot-$i'),
                selected: s == _slot,
                enabled: expert == null ||
                    (!visits.isTaken(expert.id, _day, s) &&
                        busy['${visitDayKey(_day)}|$s'] == null),
                label: ltr(s),
                onTap: () => setState(() => _slot = s),
              ),
          ],
        ),
        const SizedBox(height: 18),

        // 4. Where.
        Row(
          children: [
            Expanded(child: _label(l10n.visitWhere)),
            TextButton(
              onPressed: () => showAddressForm(context, ref, makeDefault: true),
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
        const SizedBox(height: 4),
        if (book.addresses.isEmpty)
          Text(
            ar
                ? 'أضف عنوانك ليعرف المهندس مكان الزيارة.'
                : 'Add your address so the engineer knows where to come.',
            style: SpTypography.labelMd.copyWith(color: SpPal.muted),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in book.addresses)
                _choice(
                  selected: a.id == address?.id,
                  enabled: true,
                  label: a.label,
                  sub: '${a.street}, ${cityName(a.city, arabic: ar)}',
                  onTap: () => setState(() => _addressId = a.id),
                ),
            ],
          ),
        const SizedBox(height: 18),

        // 5. What to look at.
        SpInkField(
          controller: _note,
          label: l10n.visitNote,
          hint: l10n.visitNoteHint,
          maxLines: 3,
        ),
        const SizedBox(height: 18),
        SpInkButton(
          key: const Key('visit-submit'),
          label: l10n.visitSubmit,
          icon: Icons.event_available,
          expand: true,
          onPressed: () => _submit(expert, address),
        ),
        const SizedBox(height: 6),
        Text(
          ar
              ? 'سيؤكد المهندس الموعد وسيصلك إشعار بذلك. الحجز مجاني.'
              : 'The engineer confirms and you get a notification.',
          textAlign: TextAlign.center,
          style: SpTypography.labelSm.copyWith(color: SpPal.muted),
        ),
      ],
    );
  }
}

/// The engineer being booked, when it was chosen before opening.
class _ExpertLine extends StatelessWidget {
  const _ExpertLine({required this.expert});

  final Expert expert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kSpLine),
      ),
      child: Row(
        children: [
          ExpertAvatar(expert: expert, size: 44),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expert.name.of(context),
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '${specialtyLabel(l10n, expert.specialty)} · '
                  '${expert.city.of(context)}',
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
              ],
            ),
          ),
          AvailabilityDot(available: expert.available),
        ],
      ),
    );
  }
}

/// One engineer to choose in the panel.
class _ExpertChip extends StatelessWidget {
  const _ExpertChip({
    super.key,
    required this.expert,
    required this.selected,
    required this.onTap,
  });

  final Expert expert;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        width: 210,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? SpPal.green.withValues(alpha: 0.1) : SpPal.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? SpPal.green : kSpLine,
            width: selected ? 2 : 1.2,
          ),
        ),
        child: Row(
          children: [
            ExpertAvatar(expert: expert, size: 44),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expert.name.of(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    specialtyLabel(l10n, expert.specialty),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelSm.copyWith(color: SpPal.red),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 13, color: SpPal.amber),
                      Text(
                        ' ${expert.rating} · ${expert.city.of(context)}',
                        style:
                            SpTypography.labelSm.copyWith(color: SpPal.muted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: SpPal.green, size: 20),
          ],
        ),
      ),
    );
  }
}
