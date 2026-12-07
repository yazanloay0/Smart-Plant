import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_auto_grid.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_popover.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../store/application/store_controller.dart';
import 'application/expert_reviews.dart';
import 'application/experts_controller.dart';
import 'application/visits_controller.dart';
import 'book_visit_sheet.dart';
import 'visit_screens.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Start and end hour of a slot ('09:00 – 11:00' -> 9, 11).
(int, int) _slotHours(String slot) {
  final m = RegExp(r'(\d{1,2}):\d{2}\D+(\d{1,2}):\d{2}').firstMatch(slot);
  if (m == null) return (0, 0);
  return (int.parse(m.group(1)!), int.parse(m.group(2)!));
}

/// "Today", "Tomorrow" or the weekday and date.
String _dayWord(BuildContext context, DateTime day) {
  final today = _dateOnly(DateTime.now());
  final diff = _dateOnly(day).difference(today).inDays;
  if (diff == 0) return _t(context, 'Today', 'اليوم');
  if (diff == 1) return _t(context, 'Tomorrow', 'غداً');
  if (diff == -1) return _t(context, 'Yesterday', 'أمس');
  return MaterialLocalizations.of(context).formatMediumDate(day);
}

Future<void> _call(String phone) =>
    launchUrl(Uri(scheme: 'tel', path: phone.replaceAll(' ', '')));

/// Google Maps directions through the given visits, in order.
Future<void> openVisitsRoute(List<Visit> stops) async {
  if (stops.isEmpty) return;
  String at(Visit v) =>
      '${v.address.point.latitude},${v.address.point.longitude}';
  final last = stops.last;
  final via = stops.take(stops.length - 1).map(at).join('|');
  final uri = Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': at(last),
    if (via.isNotEmpty) 'waypoints': via,
    'travelmode': 'driving',
  });
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

// ───────────────────────────── Today ─────────────────────────────

/// The engineer's day at a glance: the four working slots as a timeline
/// (what's booked, closed or free, and where "now" is), the next visit with
/// a countdown, and one tap to the route through today's gardens.
class ExpertTodayCard extends ConsumerWidget {
  const ExpertTodayCard({super.key, required this.expert});

  final Expert expert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final today = _dateOnly(now);
    final visits = [
      for (final v in ref.watch(myVisitsProvider))
        if (_sameDay(v.day, today) && v.status != VisitStatus.declined) v,
    ];
    final busy = ref.watch(expertBusyProvider(expert.id)).value ?? const {};
    final todayKey = visitDayKey(today);

    Visit? at(String slot) {
      Visit? found;
      for (final v in visits) {
        if (v.slot == slot) found = v;
      }
      return found;
    }

    final upcoming = [
      for (final s in expert.workSlots)
        if (at(s) case final v?)
          if (v.status == VisitStatus.accepted && _slotHours(s).$2 > now.hour)
            v,
    ];
    final next = upcoming.isEmpty ? null : upcoming.first;
    final booked = visits.where((v) => v.status != VisitStatus.pending).length;

    String countdown(Visit v) {
      final start =
          DateTime(today.year, today.month, today.day, _slotHours(v.slot).$1);
      final m = start.difference(now).inMinutes;
      if (m <= 0) return _t(context, 'now', 'الآن');
      final h = m ~/ 60, r = m % 60;
      if (_ar(context)) {
        return h == 0
            ? 'بعد $r دقيقة'
            : (r == 0 ? 'بعد $h ساعة' : 'بعد $h ساعة و$r دقيقة');
      }
      return h == 0 ? 'in ${r}m' : 'in ${h}h ${r}m';
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF24543A),
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _t(context, 'Your day', 'يومك'),
                        style: SpTypography.headlineMd.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${MaterialLocalizations.of(context).formatFullDate(today)}'
                        ' · ${expert.worksOn(today) ? _t(context, '$booked of ${expert.workSlots.length} slots booked', '$booked من ${expert.workSlots.length} أوقات محجوزة') : _t(context, 'Day off', 'يوم عطلة')}',
                        style: SpTypography.labelMd
                            .copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                _AvailabilitySwitch(expert: expert),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: LayoutBuilder(
              builder: (context, c) {
                final tiles = [
                  for (final s in expert.workSlots)
                    _SlotTile(
                      slot: s,
                      visit: at(s),
                      blocked: busy['$todayKey|$s'] == 'blocked',
                      now: now,
                    ),
                ];
                if (c.maxWidth < 560) {
                  return Column(
                    children: [
                      for (final t in tiles)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: t,
                        ),
                    ],
                  );
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, t) in tiles.indexed) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(child: t),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 14, 12),
            color: Colors.black.withValues(alpha: 0.16),
            child: Row(
              children: [
                Icon(
                  next == null ? Icons.wb_sunny_outlined : Icons.near_me,
                  color: SpPal.amber,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    next == null
                        ? _t(context, 'No more visits today. Enjoy the calm!',
                            'لا توجد زيارات أخرى اليوم.')
                        : _t(
                            context,
                            'Next: ${next.customerName} in ${next.address.city} · ${countdown(next)}',
                            'التالي: ${next.customerName} في ${next.address.city} · ${countdown(next)}',
                          ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (next != null) ...[
                  _DarkButton(
                    icon: Icons.call_outlined,
                    label: _t(context, 'Call', 'اتصل'),
                    onTap: () => _call(next.address.phone),
                  ),
                  const SizedBox(width: 8),
                  _DarkButton(
                    key: const Key('expert-route'),
                    icon: Icons.route_outlined,
                    label: upcoming.length > 1
                        ? _t(context, 'Route (${upcoming.length})',
                            'المسار (${upcoming.length} زيارات)')
                        : _t(context, 'Directions', 'فتح المسار'),
                    filled: true,
                    onTap: () => openVisitsRoute(upcoming),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailabilitySwitch extends ConsumerWidget {
  const _AvailabilitySwitch({required this.expert});

  final Expert expert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = expert.available;
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      shape: const StadiumBorder(),
      child: InkWell(
        key: const Key('expert-available'),
        customBorder: const StadiumBorder(),
        onTap: () =>
            ref.read(expertsProvider.notifier).setAvailable(expert.id, !on),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                on
                    ? _t(context, 'Taking requests', 'أستقبل الطلبات')
                    : _t(context, 'Busy', 'مشغول'),
                style: SpTypography.labelMd.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 40,
                height: 24,
                padding: const EdgeInsets.all(3),
                alignment: on
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: on ? SpPal.amber : Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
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

class _DarkButton extends StatelessWidget {
  const _DarkButton({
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
    return Material(
      color: filled ? SpPal.amber : Colors.white.withValues(alpha: 0.14),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: filled ? SpPal.ink : Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: SpTypography.labelMd.copyWith(
                  color: filled ? SpPal.ink : Colors.white,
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

/// One working slot of today on the dark card.
class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.slot,
    required this.visit,
    required this.blocked,
    required this.now,
  });

  final String slot;
  final Visit? visit;
  final bool blocked;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final (from, to) = _slotHours(slot);
    final past = now.hour >= to;
    final current = now.hour >= from && now.hour < to;
    final v = visit;

    final (String title, String sub, IconData icon, Color tint) = switch (v) {
      Visit(status: VisitStatus.accepted) => (
          v.customerName,
          v.address.city,
          Icons.home_work_outlined,
          SpPal.amber,
        ),
      Visit(status: VisitStatus.pending) => (
          v.customerName,
          _t(context, 'Waiting for your answer', 'بانتظار ردك'),
          Icons.hourglass_top,
          const Color(0xFFF2C46B),
        ),
      Visit(status: VisitStatus.done) => (
          v.customerName,
          _t(context, 'Done ✓', 'تمت ✓'),
          Icons.check_circle_outline,
          Colors.white60,
        ),
      _ when blocked => (
          _t(context, 'Closed', 'مغلق'),
          _t(context, 'Not taking visits', 'لا أستقبل زيارات'),
          Icons.lock_outline,
          Colors.white54,
        ),
      _ => (
          _t(context, 'Free', 'متاح'),
          past
              ? ''
              : _t(context, 'Customers can book', 'متاح للحجز'),
          Icons.event_available_outlined,
          Colors.white54,
        ),
    };

    return Opacity(
      opacity: past && v?.status != VisitStatus.done ? 0.5 : 1,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: current
              ? Colors.white.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: current ? SpPal.amber : Colors.white12,
            width: current ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  ltr(slot),
                  style: SpTypography.labelSm.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (current)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    decoration: BoxDecoration(
                      color: SpPal.amber,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _t(context, 'NOW', 'الآن'),
                      style: SpTypography.labelSm.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icon, size: 18, color: tint),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            if (sub.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(color: Colors.white60),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── Requests ─────────────────────────────

/// Visit requests waiting for the engineer, as cards to answer in place.
class VisitRequestsGrid extends ConsumerWidget {
  const VisitRequestsGrid({super.key, required this.requests});

  final List<Visit> requests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (requests.isEmpty) {
      return Row(
        children: [
          const Icon(Icons.inbox_outlined, color: SpPal.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _t(context, 'No requests waiting. New ones show up here.',
                  'لا توجد طلبات معلّقة. ستظهر الطلبات الجديدة هنا.'),
              style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            ),
          ),
        ],
      );
    }
    return SpAutoGrid(
      minTile: 340,
      maxColumns: 3,
      children: [for (final v in requests) _RequestCard(visit: v)],
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = visit;
    final all = ref.watch(myVisitsProvider);
    final clash = all.any((o) =>
        o.id != v.id &&
        o.status == VisitStatus.accepted &&
        o.slot == v.slot &&
        _sameDay(o.day, v.day));
    final notifier = ref.read(visitsProvider.notifier);
    final initials = v.customerName.trim().isEmpty
        ? '?'
        : v.customerName
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((w) => w[0])
            .join();
    final waited =
        v.createdAt == null ? null : DateTime.now().difference(v.createdAt!);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SpPal.amber.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFFBF0DC),
                child: Text(
                  initials.toUpperCase(),
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      v.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${_dayWord(context, v.day)} · ${ltr(v.slot)}',
                      style: SpTypography.labelMd.copyWith(
                        color: SpPal.green,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (waited != null)
                Text(
                  waited.inHours < 1
                      ? _t(context, 'new', 'جديد')
                      : _t(context, '${waited.inHours}h ago',
                          'منذ ${waited.inHours} ساعة'),
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 16, color: SpPal.muted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${v.address.street}، ${v.address.city}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                ),
              ),
            ],
          ),
          if (v.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: SpPal.paper,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '«${v.note}»',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
              ),
            ),
          ],
          if (clash) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    size: 16, color: SpPal.red),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _t(context, 'You already accepted a visit at this time.',
                        'لديك زيارة مؤكدة في الوقت نفسه.'),
                    style: SpTypography.labelSm.copyWith(
                      color: SpPal.red,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton.outlined(
                tooltip: _t(context, 'Call', 'اتصل'),
                onPressed: () => _call(v.address.phone),
                icon: const Icon(Icons.call_outlined, size: 18),
                color: SpPal.green,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SpInkButton(
                  label: _t(context, 'Decline', 'اعتذار'),
                  color: SpPal.card,
                  textColor: SpPal.red,
                  expand: true,
                  onPressed: () =>
                      notifier.setStatus(v.id, VisitStatus.declined),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SpInkButton(
                  key: Key('visit-accept-${v.id}'),
                  label: _t(context, 'Accept', 'قبول'),
                  icon: Icons.check,
                  expand: true,
                  onPressed: clash
                      ? () => spSnack(
                          context,
                          _t(context, 'Free that time first.',
                              'افتح هذا الوقت أولاً.'))
                      : () => notifier.setStatus(v.id, VisitStatus.accepted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Impact ─────────────────────────────

/// What the engineer's work added up to: gardens visited, people helped,
/// how often they say yes, and a leaf for every visit this month.
class ExpertImpactCard extends ConsumerWidget {
  const ExpertImpactCard({super.key, required this.expert});

  final Expert expert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visits = ref.watch(myVisitsProvider);
    final done = visits.where((v) => v.status == VisitStatus.done).toList();
    final helped = {for (final v in done) v.customerName}.length;
    final answered = visits.where((v) => v.status != VisitStatus.pending);
    final yes = answered.where((v) => v.status != VisitStatus.declined).length;
    final rate =
        answered.isEmpty ? null : (yes / answered.length * 100).round();
    final now = DateTime.now();
    final month = done
        .where((v) => v.day.year == now.year && v.day.month == now.month)
        .length;
    final (rating, count) = ref.watch(expertRatingProvider(expert.id));

    Widget number(String value, String label, Color color) => Expanded(
          child: Column(
            children: [
              Text(
                value,
                style: SpTypography.headlineMd.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: spInkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              number('${done.length}',
                  _t(context, 'gardens visited', 'حديقة تمت زيارتها'), SpPal.green),
              number('$helped', _t(context, 'people helped', 'شخصاً تمت مساعدته'),
                  SpPal.ink),
              number(
                  rate == null ? '—' : '$rate%',
                  _t(context, 'requests accepted', 'من الطلبات تم قبولها'),
                  SpPal.amber),
              number(count == 0 ? '—' : rating.toStringAsFixed(1),
                  _t(context, 'rating ($count)', 'تقييمك ($count)'), SpPal.red),
            ],
          ),
          const SizedBox(height: 14),
          const SpTatreezBand.subtle(),
          const SizedBox(height: 10),
          Text(
            _t(context, 'This month: a leaf for every visit',
                'هذا الشهر: تقرير عن كل زيارة'),
            style: SpTypography.labelMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 2,
            runSpacing: 2,
            children: [
              for (var i = 0; i < 12; i++)
                Icon(
                  Icons.eco,
                  size: 22,
                  color: i < month ? SpPal.green : kSpLine,
                ),
              if (month > 12)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Text('+${month - 12}',
                      style: SpTypography.labelMd.copyWith(color: SpPal.green)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Week calendar ─────────────────────────────

/// The engineer's week: every day × working slot. Booked visits show who
/// and where; a free slot closes with a tap (customers can't book it) and
/// a closed one opens again. A whole day closes from its header.
class ExpertWeekCalendar extends ConsumerStatefulWidget {
  const ExpertWeekCalendar({super.key, required this.expert});

  final Expert expert;

  @override
  ConsumerState<ExpertWeekCalendar> createState() => _ExpertWeekCalendarState();
}

class _ExpertWeekCalendarState extends ConsumerState<ExpertWeekCalendar> {
  int _week = 0;
  final Set<String> _saving = {};

  Future<void> _toggle(DateTime day, String slot, bool block) async {
    final key = '${visitDayKey(day)}|$slot';
    setState(() => _saving.add(key));
    try {
      await setSlotBlocked(ref, widget.expert.id, day, slot, block);
    } catch (_) {
      if (mounted) {
        spSnack(
            context,
            _t(context, 'Could not save. Try again.',
                'تعذّر الحفظ. يرجى المحاولة مرة أخرى.'));
      }
    } finally {
      if (mounted) setState(() => _saving.remove(key));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final today = _dateOnly(DateTime.now());
    final start = today.add(Duration(days: _week * 7));
    final days = [for (var i = 0; i < 7; i++) start.add(Duration(days: i))];
    final busy =
        ref.watch(expertBusyProvider(widget.expert.id)).value ?? const {};
    final visits = ref.watch(myVisitsProvider);

    Visit? visitAt(DateTime d, String s) {
      Visit? found;
      for (final v in visits) {
        if (v.slot == s &&
            _sameDay(v.day, d) &&
            v.status != VisitStatus.declined) {
          found = v;
        }
      }
      return found;
    }

    final slots = widget.expert.workSlots;

    Widget cell(DateTime d, String s) {
      final key = '${visitDayKey(d)}|$s';
      final v = visitAt(d, s);
      // A day the engineer doesn't work: nothing to open or close.
      if (v == null && !widget.expert.worksOn(d)) {
        return _CalendarCell(
          key: Key('cal-$key'),
          visit: null,
          blocked: false,
          past: true,
          off: true,
          saving: false,
          onTap: null,
        );
      }
      final blocked = busy[key] == 'blocked';
      final past = d.isBefore(today) ||
          (_sameDay(d, today) && DateTime.now().hour >= _slotHours(s).$2);
      return _CalendarCell(
        key: Key('cal-$key'),
        visit: v,
        blocked: blocked,
        past: past,
        saving: _saving.contains(key),
        onTap: v != null
            ? () => showSpPopover<void>(
                  context,
                  title: v.customerName,
                  icon: Icons.event_note_outlined,
                  builder: (_) => _LiveVisitCard(id: v.id),
                )
            : past
                ? null
                : () => _toggle(d, s, !blocked),
      );
    }

    Widget dayHeader(DateTime d) {
      final off = !widget.expert.worksOn(d);
      final free = [
        for (final s in slots)
          if (visitAt(d, s) == null &&
              busy['${visitDayKey(d)}|$s'] != 'blocked')
            s,
      ];
      final closedAll = slots.every((s) =>
          busy['${visitDayKey(d)}|$s'] == 'blocked' || visitAt(d, s) != null);
      final isToday = _sameDay(d, today);
      return Column(
        children: [
          Text(
            loc.narrowWeekdays[d.weekday % 7],
            style: SpTypography.labelSm.copyWith(color: SpPal.muted),
          ),
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday ? SpPal.green : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${d.day}',
              style: SpTypography.labelLg.copyWith(
                color: isToday ? Colors.white : SpPal.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: const Size(0, 28),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: d.isBefore(today) || off
                ? null
                : () async {
                    if (free.isNotEmpty) {
                      for (final s in free) {
                        await _toggle(d, s, true);
                      }
                    } else if (closedAll) {
                      for (final s in slots) {
                        if (busy['${visitDayKey(d)}|$s'] == 'blocked') {
                          await _toggle(d, s, false);
                        }
                      }
                    }
                  },
            child: Text(
              off
                  ? _t(context, 'Day off', 'عطلة')
                  : free.isNotEmpty
                      ? _t(context, 'Close day', 'إغلاق اليوم')
                      : _t(context, 'Open day', 'فتح اليوم'),
              style: SpTypography.labelSm.copyWith(
                color: free.isNotEmpty ? SpPal.red : SpPal.green,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );
    }

    final range =
        '${loc.formatMediumDate(days.first)} – ${loc.formatMediumDate(days.last)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WorkHoursBar(expert: widget.expert),
        const SizedBox(height: 14),
        Row(
          children: [
            IconButton.outlined(
              onPressed: _week == 0 ? null : () => setState(() => _week--),
              icon:
                  Icon(_ar(context) ? Icons.chevron_right : Icons.chevron_left),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                children: [
                  Text(
                    _week == 0
                        ? _t(context, 'This week', 'هذا الأسبوع')
                        : _week == 1
                            ? _t(context, 'Next week', 'الأسبوع القادم')
                            : _t(context, 'In $_week weeks',
                                'بعد $_week أسابيع'),
                    style: SpTypography.titleMd.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(range,
                      style: SpTypography.labelMd.copyWith(color: SpPal.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              onPressed: _week >= 5 ? null : () => setState(() => _week++),
              icon:
                  Icon(_ar(context) ? Icons.chevron_left : Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth < 700) {
              // Phones: one row per day.
              return Column(
                children: [
                  for (final d in days)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: spInkCard(radius: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 74, child: dayHeader(d)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GridView.count(
                              crossAxisCount: 2,
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              childAspectRatio: 2.3,
                              children: [
                                for (final s in slots) cell(d, s),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            }
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: spInkCard(),
              child: Table(
                columnWidths: const {0: FixedColumnWidth(96)},
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    children: [
                      const SizedBox(),
                      for (final d in days)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: dayHeader(d),
                        ),
                    ],
                  ),
                  for (final s in slots)
                    TableRow(
                      children: [
                        Text(
                          ltr(s),
                          style: SpTypography.labelSm.copyWith(
                            color: SpPal.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        for (final d in days)
                          Padding(
                            padding: const EdgeInsets.all(3),
                            child: SizedBox(height: 66, child: cell(d, s)),
                          ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _legend(SpPal.green, _t(context, 'Accepted', 'مؤكدة')),
            _legend(SpPal.amber, _t(context, 'Waiting for you', 'بانتظارك')),
            _legend(SpPal.muted, _t(context, 'Done', 'المنتهية')),
            _legend(SpPal.red, _t(context, 'Closed', 'مغلق')),
            Text(
              _t(context, 'Tap a free slot to close it.',
                  'اضغط على وقت متاح لإغلاقه.'),
              style: SpTypography.labelSm.copyWith(color: SpPal.muted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _legend(Color c, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 5),
          Text(label, style: SpTypography.labelSm.copyWith(color: SpPal.ink)),
        ],
      );
}

/// "You work Sat–Thu, 09:00 – 17:00" with a button to change it.
class _WorkHoursBar extends StatelessWidget {
  const _WorkHoursBar({required this.expert});

  final Expert expert;

  @override
  Widget build(BuildContext context) {
    final days = [
      for (final d in kWeekOrder)
        if (expert.workDays.contains(d)) weekdayName(context, d),
    ].join('، ');
    final slots = expert.workSlots;
    final hours = slots.isEmpty
        ? ''
        : ltr('${slots.first.split(' ').first} – '
            '${slots.last.split(' ').last}');
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: spInkCard(color: SpPal.paper, radius: 12),
      child: Row(
        children: [
          const Icon(Icons.schedule, color: SpPal.green, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t(context, 'Working hours', 'ساعات الدوام'),
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '$days · $hours (${slots.length} ${_t(context, 'slots', 'أوقات')})',
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
              ],
            ),
          ),
          TextButton.icon(
            key: const Key('work-hours-edit'),
            onPressed: () => showSpPopover<void>(
              context,
              title: _t(context, 'Working hours', 'ساعات الدوام'),
              icon: Icons.schedule,
              builder: (ctx) => _WorkHoursForm(
                expert: expert,
                onDone: () => Navigator.of(ctx).pop(),
              ),
            ),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(_t(context, 'Change', 'تعديل')),
          ),
        ],
      ),
    );
  }
}

/// Saturday first, as the week runs here ([DateTime.weekday] numbers).
const List<int> kWeekOrder = [6, 7, 1, 2, 3, 4, 5];

String weekdayName(BuildContext context, int weekday) {
  const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const ar = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد'
  ];
  return (_ar(context) ? ar : en)[weekday - 1];
}

/// Pick the days and the two-hour windows; customers can book only these.
class _WorkHoursForm extends ConsumerStatefulWidget {
  const _WorkHoursForm({required this.expert, required this.onDone});

  final Expert expert;
  final VoidCallback onDone;

  @override
  ConsumerState<_WorkHoursForm> createState() => _WorkHoursFormState();
}

class _WorkHoursFormState extends ConsumerState<_WorkHoursForm> {
  late final Set<int> _days = {...widget.expert.workDays};
  late final Set<String> _slots = {...widget.expert.workSlots};
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    if (_days.isEmpty || _slots.isEmpty) {
      setState(() => _error = _days.isEmpty
          ? _t(context, 'Pick at least one day.', 'اختر يوماً واحداً على الأقل.')
          : _t(
              context, 'Pick at least one time.', 'اختر وقتاً واحداً على الأقل.'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await ref.read(expertsProvider.notifier).saveMyHours(
      widget.expert.id,
      [
        for (final d in kWeekOrder)
          if (_days.contains(d)) d
      ],
      [
        for (final s in kAllVisitSlots)
          if (_slots.contains(s)) s
      ],
    );
    if (!mounted) return;
    if (err == null) {
      ref.invalidate(expertBusyProvider(widget.expert.id));
      spSnack(
          context, _t(context, 'Working hours saved.', 'تم حفظ ساعات الدوام.'));
      widget.onDone();
    } else {
      setState(() {
        _busy = false;
        _error = _t(
            context, 'Could not save. Try again.', 'تعذّر الحفظ. يرجى المحاولة مرة أخرى.');
      });
    }
  }

  Widget _chip(String key, String label, bool on, VoidCallback onTap) =>
      FilterChip(
        key: Key(key),
        label: Text(label),
        selected: on,
        onSelected: _busy ? null : (_) => setState(onTap),
        selectedColor: SpPal.green.withValues(alpha: 0.16),
        checkmarkColor: SpPal.green,
        side: BorderSide(color: on ? SpPal.green : kSpLine),
        labelStyle: SpTypography.labelMd.copyWith(
          color: on ? SpPal.green : SpPal.ink,
          fontWeight: FontWeight.w800,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final label = SpTypography.labelLg.copyWith(
      color: SpPal.ink,
      fontWeight: FontWeight.w900,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t(
              context,
              'Customers can book you only on these days and times. To close one day, use the calendar.',
              'يمكن للعملاء الحجز في هذه الأيام والأوقات فقط. لإغلاق يوم معيّن، أغلقه من الجدول.'),
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        ),
        const SizedBox(height: 14),
        Text(_t(context, 'Days', 'الأيام'), style: label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in kWeekOrder)
              _chip('work-day-$d', weekdayName(context, d), _days.contains(d),
                  () => _days.contains(d) ? _days.remove(d) : _days.add(d)),
          ],
        ),
        const SizedBox(height: 16),
        Text(_t(context, 'Times', 'الأوقات'), style: label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, s) in kAllVisitSlots.indexed)
              _chip('work-slot-$i', ltr(s), _slots.contains(s),
                  () => _slots.contains(s) ? _slots.remove(s) : _slots.add(s)),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: SpTypography.labelMd.copyWith(color: SpPal.red)),
        ],
        const SizedBox(height: 18),
        SpInkButton(
          key: const Key('work-hours-save'),
          label: _busy
              ? _t(context, 'Saving…', 'جارٍ الحفظ…')
              : _t(context, 'Save', 'حفظ'),
          icon: Icons.check,
          expand: true,
          onPressed: _busy ? null : _save,
        ),
      ],
    );
  }
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell({
    super.key,
    required this.visit,
    required this.blocked,
    required this.past,
    required this.saving,
    required this.onTap,
    this.off = false,
  });

  /// A day the engineer doesn't work.
  final bool off;

  final Visit? visit;
  final bool blocked;
  final bool past;
  final bool saving;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final v = visit;
    final Color color = switch (v?.status) {
      VisitStatus.accepted => SpPal.green,
      VisitStatus.pending => SpPal.amber,
      VisitStatus.done => SpPal.muted,
      _ => blocked ? SpPal.red : kSpLine,
    };
    final filled = v != null;
    return Opacity(
      opacity: past && v == null ? 0.4 : 1,
      child: Material(
        color: filled
            ? color.withValues(alpha: 0.12)
            : blocked
                ? SpPal.red.withValues(alpha: 0.06)
                : SpPal.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: filled || blocked ? color.withValues(alpha: 0.6) : kSpLine,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: saving ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: saving
                ? const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : v != null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            v.customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelSm.copyWith(
                              color: SpPal.ink,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            v.address.city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelSm.copyWith(
                              color: color,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Icon(
                          off
                              ? Icons.bedtime_outlined
                              : blocked
                                  ? Icons.lock_outline
                                  : Icons.add,
                          size: 16,
                          color: blocked ? SpPal.red : SpPal.muted,
                        ),
                      ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Visit report ─────────────────────────────

/// Closes a visit with a short report: what was wrong, what to do (one
/// step a line), products from the store and when to come back. The
/// customer sees it on their visit.
Future<void> showVisitReport(BuildContext context, Visit visit) {
  return showSpPopover<void>(
    context,
    title: _t(context, 'Visit report', 'تقرير الزيارة'),
    icon: Icons.assignment_turned_in_outlined,
    builder: (ctx) => _VisitReportForm(
      visit: visit,
      onDone: () => Navigator.of(ctx).pop(),
    ),
  );
}

class _VisitReportForm extends ConsumerStatefulWidget {
  const _VisitReportForm({required this.visit, required this.onDone});

  final Visit visit;
  final VoidCallback onDone;

  @override
  ConsumerState<_VisitReportForm> createState() => _VisitReportFormState();
}

class _VisitReportFormState extends ConsumerState<_VisitReportForm> {
  late final TextEditingController _diagnosis =
      TextEditingController(text: widget.visit.report?.diagnosis ?? '');
  late final TextEditingController _steps =
      TextEditingController(text: widget.visit.report?.steps ?? '');
  final TextEditingController _search = TextEditingController();
  late final List<String> _products = [...?widget.visit.report?.products];
  int? _followWeeks;
  bool _sending = false;

  @override
  void dispose() {
    _diagnosis.dispose();
    _steps.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_diagnosis.text.trim().isEmpty) {
      spSnack(context,
          _t(context, 'Write what you found.', 'اكتب ما لاحظته خلال الزيارة.'));
      return;
    }
    setState(() => _sending = true);
    final w = _followWeeks;
    final report = VisitReport(
      diagnosis: _diagnosis.text,
      steps: _steps.text,
      products: _products,
      followUp: w == null
          ? null
          : _dateOnly(DateTime.now()).add(Duration(days: w * 7)),
    );
    try {
      await ref.read(visitsProvider.notifier).finish(widget.visit.id, report);
      if (!mounted) return;
      spSnack(
          context,
          _t(context, 'Sent to ${widget.visit.customerName}.',
              'تم إرسال التقرير إلى ${widget.visit.customerName}.'));
      widget.onDone();
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      spSnack(
          context,
          _t(context, 'Could not send. Try again.',
              'تعذّر الإرسال. يرجى المحاولة مرة أخرى.'));
    }
  }

  InputDecoration _field(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: SpPal.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kSpLine),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kSpLine),
        ),
      );

  Text _label(String t) => Text(
        t,
        style: SpTypography.labelLg.copyWith(
          color: SpPal.ink,
          fontWeight: FontWeight.w900,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(storeControllerProvider).products;
    final byId = {for (final p in all) p.id: p};
    final q = _search.text.trim().toLowerCase();
    final suggestions = q.isEmpty
        ? const <StoreProduct>[]
        : [
            for (final p in all)
              if (!_products.contains(p.id) &&
                  (p.name.toLowerCase().contains(q) ||
                      p.nameEn.toLowerCase().contains(q)))
                p,
          ].take(6).toList();

    Widget followChip(int? weeks, String label) => ChoiceChip(
          label: Text(label),
          selected: _followWeeks == weeks,
          onSelected: (_) => setState(() => _followWeeks = weeks),
          selectedColor: SpPal.green.withValues(alpha: 0.15),
          side: const BorderSide(color: kSpLine),
          labelStyle: SpTypography.labelMd.copyWith(
            color: SpPal.ink,
            fontWeight: FontWeight.w700,
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${widget.visit.customerName} · ${_dayWord(context, widget.visit.day)}',
          style: SpTypography.labelMd.copyWith(color: SpPal.muted),
        ),
        const SizedBox(height: 14),
        _label(_t(context, 'What did you find?', 'الملاحظات')),
        const SizedBox(height: 6),
        TextField(
          key: const Key('report-diagnosis'),
          controller: _diagnosis,
          minLines: 2,
          maxLines: 4,
          decoration: _field(_t(context, 'e.g. root rot from overwatering',
              'مثال: تعفن الجذور بسبب الإفراط في الري')),
        ),
        const SizedBox(height: 14),
        _label(_t(context, 'What to do — one step a line',
            'الإجراءات المطلوبة (كل خطوة في سطر)')),
        const SizedBox(height: 6),
        TextField(
          key: const Key('report-steps'),
          controller: _steps,
          minLines: 3,
          maxLines: 7,
          decoration: _field(_t(
              context,
              'Cut the soft roots\nRepot in dry soil\nWater once a week',
              'قص الجذور التالفة\nاستبدال التربة بتربة جافة\nالري مرة أسبوعياً')),
        ),
        const SizedBox(height: 14),
        _label(_t(context, 'Products to recommend', 'منتجات موصى بها')),
        const SizedBox(height: 6),
        if (_products.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final id in _products)
                InputChip(
                  avatar: byId[id] == null
                      ? null
                      : CircleAvatar(
                          backgroundColor: SpPal.paper,
                          child: ClipOval(
                            child: SizedBox.expand(
                              child: spImage(byId[id]!.imageAsset,
                                  fit: BoxFit.cover),
                            ),
                          ),
                        ),
                  label: Text(byId[id]?.name ?? id),
                  onDeleted: () => setState(() => _products.remove(id)),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          key: const Key('report-product-search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: _field(_t(context, 'Search the store…', 'ابحث في المتجر…'))
              .copyWith(prefixIcon: const Icon(Icons.search)),
        ),
        for (final p in suggestions)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 36,
                height: 36,
                child: spImage(p.imageAsset, fit: BoxFit.cover),
              ),
            ),
            title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('${formatPrice(p.price)} · ${p.nursery}',
                maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Icons.add_circle_outline, color: SpPal.green),
            onTap: () => setState(() {
              if (_products.length < 8) _products.add(p.id);
              _search.clear();
            }),
          ),
        const SizedBox(height: 14),
        _label(_t(context, 'Come back to check?', 'هل تحتاج إلى زيارة متابعة؟')),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            followChip(null, _t(context, 'No', 'لا')),
            followChip(1, _t(context, 'In a week', 'بعد أسبوع')),
            followChip(2, _t(context, 'In 2 weeks', 'بعد أسبوعين')),
            followChip(4, _t(context, 'In a month', 'بعد شهر')),
          ],
        ),
        const SizedBox(height: 18),
        SpInkButton(
          key: const Key('report-send'),
          label: _sending
              ? _t(context, 'Sending…', 'جارٍ الإرسال…')
              : _t(context, 'Close the visit and send',
                  'إنهاء الزيارة وإرسال التقرير'),
          icon: Icons.send_outlined,
          expand: true,
          onPressed: _sending ? () {} : _send,
        ),
      ],
    );
  }
}

/// The report on a finished visit, for the customer (with the products
/// to add to the cart and a follow-up to book) and the engineer.
class VisitReportView extends ConsumerWidget {
  const VisitReportView({
    super.key,
    required this.visit,
    this.forEngineer = false,
  });

  final Visit visit;
  final bool forEngineer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = visit.report;
    if (r == null) return const SizedBox.shrink();
    final products = ref.watch(storeControllerProvider).products;
    final byId = {for (final p in products) p.id: p};
    final steps = r.stepList;
    final follow = r.followUp;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF5EE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.assignment_turned_in_outlined,
                  size: 18, color: SpPal.green),
              const SizedBox(width: 6),
              Text(
                forEngineer
                    ? _t(context, 'Your report', 'تقريرك')
                    : _t(context, "The engineer's report", 'تقرير المهندس'),
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.green,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          if (r.diagnosis.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              r.diagnosis,
              style: SpTypography.bodyMd.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (steps.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final (i, s) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: SpPal.green,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: SpTypography.labelSm.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(s,
                          style:
                              SpTypography.bodyMd.copyWith(color: SpPal.ink)),
                    ),
                  ],
                ),
              ),
          ],
          if (r.products.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _t(context, 'Recommended', 'موصى به'),
              style: SpTypography.labelMd.copyWith(
                color: SpPal.muted,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            for (final id in r.products)
              if (byId[id] case final p?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: SpPal.card,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () =>
                          spLeavePanel(context).push(AppRoutes.product(p.id)),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: spImage(p.imageAsset, fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SpTypography.labelLg.copyWith(
                                  color: SpPal.ink,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              formatPrice(p.price),
                              style: SpTypography.labelMd.copyWith(
                                color: SpPal.green,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            if (!forEngineer)
                              IconButton(
                                tooltip: _t(context, 'Add to cart', 'إلى السلة'),
                                onPressed: () {
                                  final ok = ref
                                      .read(storeControllerProvider.notifier)
                                      .addToCart(p.id);
                                  spSnack(
                                      context,
                                      ok
                                          ? _t(context, 'Added to your cart.',
                                              'تمت الإضافة إلى السلة.')
                                          : _t(context, 'Not available now.',
                                              'غير متوفر حالياً.'));
                                },
                                icon: const Icon(
                                    Icons.add_shopping_cart_outlined,
                                    color: SpPal.green),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],
          if (follow != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.event_repeat, size: 18, color: SpPal.amber),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _t(
                      context,
                      'Follow-up around ${MaterialLocalizations.of(context).formatMediumDate(follow)}',
                      'متابعة في حدود ${MaterialLocalizations.of(context).formatMediumDate(follow)}',
                    ),
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!forEngineer)
                  TextButton(
                    onPressed: () =>
                        showBookVisit(context, ref, expertId: visit.expertId),
                    child: Text(_t(context, 'Book it', 'احجزها')),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────────── Reviews ─────────────────────────────

/// What customers said about the engineer: the rating with a bar per star,
/// and each review with a place to answer it.
class ExpertReviewsSection extends ConsumerWidget {
  const ExpertReviewsSection({super.key, required this.expert});

  final Expert expert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = [
      for (final r in ref.watch(expertReviewsProvider))
        if (r.expertId == expert.id) r,
    ];
    final (rating, count) = ref.watch(expertRatingProvider(expert.id));
    final perStar = List<int>.filled(6, 0);
    for (final r in reviews) {
      perStar[r.stars.clamp(1, 5)]++;
    }
    final most = perStar.fold(0, (m, v) => v > m ? v : m);

    final summary = Container(
      padding: const EdgeInsets.all(18),
      decoration: spInkCard(),
      child: Column(
        children: [
          Text(
            count == 0 ? '—' : rating.toStringAsFixed(1),
            style: SpTypography.headlineMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
              fontSize: 44,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                Icon(
                  i <= rating.round()
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: SpPal.amber,
                ),
            ],
          ),
          Text(
            _t(context, '$count reviews', '$count تقييم'),
            style: SpTypography.labelMd.copyWith(color: SpPal.muted),
          ),
          const SizedBox(height: 14),
          for (var s = 5; s >= 1; s--)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    child: Text('$s',
                        style: SpTypography.labelMd.copyWith(
                            color: SpPal.ink, fontWeight: FontWeight.w800)),
                  ),
                  const Icon(Icons.star_rounded, size: 14, color: SpPal.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: most == 0 ? 0 : perStar[s] / most,
                        minHeight: 8,
                        backgroundColor: kSpLine,
                        color: s >= 4
                            ? SpPal.green
                            : (s == 3 ? SpPal.amber : SpPal.red),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 20,
                    child: Text('${perStar[s]}',
                        textAlign: TextAlign.end,
                        style:
                            SpTypography.labelSm.copyWith(color: SpPal.muted)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    final list = reviews.isEmpty
        ? Text(
            _t(context, 'No reviews yet. They show up after visits and chats.',
                'لا توجد تقييمات بعد. تصل التقييمات بعد الزيارات والمحادثات.'),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          )
        : Column(
            children: [
              for (final r in reviews)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ReviewTile(review: r),
                ),
            ],
          );

    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 900
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 320, child: summary),
                const SizedBox(width: 16),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [summary, const SizedBox(height: 16), list],
            ),
    );
  }
}

class _ReviewTile extends ConsumerStatefulWidget {
  const _ReviewTile({required this.review});

  final ExpertReview review;

  @override
  ConsumerState<_ReviewTile> createState() => _ReviewTileState();
}

class _ReviewTileState extends ConsumerState<_ReviewTile> {
  bool _editing = false;
  late final TextEditingController _text =
      TextEditingController(text: widget.review.reply ?? '');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      await ref
          .read(expertReviewsProvider.notifier)
          .reply(widget.review, _text.text);
      if (mounted) setState(() => _editing = false);
    } catch (_) {
      if (mounted) {
        spSnack(
            context,
            _t(context, 'Could not save. Try again.',
                'تعذّر الحفظ. يرجى المحاولة مرة أخرى.'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.review;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: spInkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.author,
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              for (var i = 1; i <= 5; i++)
                Icon(
                  i <= r.stars
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 16,
                  color: SpPal.amber,
                ),
              const SizedBox(width: 8),
              Text(
                MaterialLocalizations.of(context).formatMediumDate(r.date),
                style: SpTypography.labelSm.copyWith(color: SpPal.muted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(r.text, style: SpTypography.bodyMd.copyWith(color: SpPal.ink)),
          const SizedBox(height: 8),
          if (_editing) ...[
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                hintText:
                    _t(context, 'Thank them, or explain…', 'اشكر العميل أو وضّح له…'),
                filled: true,
                fillColor: SpPal.paper,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => setState(() => _editing = false),
                  child: Text(_t(context, 'Cancel', 'إلغاء')),
                ),
                const SizedBox(width: 6),
                SpInkButton(
                  label: _t(context, 'Post reply', 'نشر الرد'),
                  onPressed: _save,
                ),
              ],
            ),
          ] else if (r.reply != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF5EE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.reply, size: 16, color: SpPal.green),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      r.reply!,
                      style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                    ),
                  ),
                  InkWell(
                    onTap: () => setState(() => _editing = true),
                    child: const Icon(Icons.edit_outlined,
                        size: 16, color: SpPal.muted),
                  ),
                ],
              ),
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _editing = true),
                icon: const Icon(Icons.reply, size: 18),
                label: Text(_t(context, 'Reply', 'رد')),
              ),
            ),
        ],
      ),
    );
  }
}

/// Opens the engineer's public page (as customers see it).
void openExpertPublicPage(BuildContext context, Expert expert) =>
    context.push(AppRoutes.expert(expert.id));

/// A visit card that follows the visit as it changes (accepted, closed
/// with a report...) while it stays open in a panel.
class _LiveVisitCard extends ConsumerWidget {
  const _LiveVisitCard({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Visit? v;
    for (final x in ref.watch(myVisitsProvider)) {
      if (x.id == id) v = x;
    }
    if (v == null) return const SizedBox.shrink();
    return VisitCard(visit: v, forEngineer: true);
  }
}
