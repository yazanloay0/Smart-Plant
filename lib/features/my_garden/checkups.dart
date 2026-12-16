import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../ai_doctor/ai_doctor_controller.dart';
import 'my_garden_controller.dart';
import '../../core/widgets/sp_motion.dart';

// A plant's photo check-ups: the plant doctor saves the photo and the result
// (POST /garden/:id/checkups), and the plant page shows them as a timeline,
// so you can see the plant get better week after week.

class Checkup {
  const Checkup({
    required this.id,
    required this.date,
    required this.summary,
    this.imagePath,
    this.healthy,
    this.confidence,
  });

  final String id;
  final DateTime date;
  final String summary;
  final String? imagePath;
  final bool? healthy;

  /// How sure the check was about [healthy] (0..1).
  final double? confidence;

  /// 0..1, higher is healthier: the chance the plant is healthy.
  double? get healthScore => healthy == null || confidence == null
      ? null
      : (healthy! ? confidence! : 1 - confidence!);

  factory Checkup.fromJson(Map<String, dynamic> j) => Checkup(
        id: j['id'] as String,
        date: DateTime.parse(j['createdAt'] as String).toLocal(),
        summary: j['summary'] as String,
        imagePath: j['imagePath'] as String?,
        healthy: j['healthy'] as bool?,
        confidence: (j['confidence'] as num?)?.toDouble(),
      );
}

/// Check-ups of one garden plant, newest first.
final checkupsProvider =
    FutureProvider.family<List<Checkup>, String>((ref, plantId) async {
  final token = ref.watch(sessionProvider).token;
  if (token == null) return const [];
  final rows = await apiSend('GET', '/garden/$plantId/checkups', token: token);
  return [
    for (final r in (rows as List).cast<Map<String, dynamic>>())
      Checkup.fromJson(r),
  ];
});

/// Saves a doctor result with its photo to [plantId]. Without the server it
/// only adds a line to the plant's history. Returns an error code or null.
Future<String?> saveCheckup(
  WidgetRef ref,
  String plantId,
  PlantDiagnosis d,
  String summary,
  Uint8List? photo,
) async {
  final token = ref.read(sessionProvider).token;
  final garden = ref.read(gardenProvider.notifier);
  if (token == null || !garden.fromServer) {
    garden.addEvent(plantId, GardenEventKind.diagnosis, summary);
    return null;
  }
  try {
    final imagePath = photo == null ? null : await apiUploadPhoto(token, photo);
    await apiSend('POST', '/garden/$plantId/checkups', token: token, body: {
      'imagePath': imagePath,
      'healthy': d.healthy,
      'confidence': d.healthConfidence,
      'summary': summary,
      'diseases': [
        for (final x in d.diseases)
          {'name': x.name, 'probability': x.probability},
      ],
    });
    ref.invalidate(checkupsProvider(plantId));
    await garden.load(); // the history line the server added
    return null;
  } on ApiException catch (e) {
    return e.code;
  }
}

/// Timeline of check-ups on the plant page.
class CheckupTimeline extends ConsumerWidget {
  const CheckupTimeline({super.key, required this.plantId});

  final String plantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final async = ref.watch(checkupsProvider(plantId));
    final list = async.valueOrNull ?? const <Checkup>[];

    // Better or worse since the check-up before?
    String? trend;
    Color trendColor = SpPal.muted;
    if (list.length >= 2) {
      final now = list[0].healthScore, before = list[1].healthScore;
      if (now != null && before != null) {
        final diff = ((now - before) * 100).round();
        if (diff >= 5) {
          trend = ar
              ? 'تحسّنت $diff% منذ آخر فحص'
              : '$diff% better than last check';
          trendColor = SpPal.green;
        } else if (diff <= -5) {
          trend = ar
              ? 'تراجعت ${-diff}% منذ آخر فحص'
              : '${-diff}% worse than last check';
          trendColor = SpPal.red;
        } else {
          trend =
              ar ? 'مماثلة تقريباً لآخر فحص' : 'About the same as last check';
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(
          title: ar ? 'سجل الفحوصات' : 'Check-ups',
          icon: Icons.photo_library_outlined,
          trailing: trend == null
              ? null
              : Text(
                  trend,
                  style: SpTypography.labelMd.copyWith(
                    color: trendColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ),
        const SizedBox(height: 10),
        if (async.isLoading && list.isEmpty)
          const Center(child: CircularProgressIndicator(strokeWidth: 2))
        else if (list.isEmpty)
          Text(
            ar
                ? 'لا توجد فحوصات بعد. افحص النبتة لدى طبيب النباتات واحفظ النتيجة هنا.'
                : 'No check-ups yet. Check the plant in the plant doctor and save the result here.',
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          )
        else
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) => _CheckupCard(checkup: list[i]),
            ),
          ),
      ],
    );
  }
}

class _CheckupCard extends StatelessWidget {
  const _CheckupCard({required this.checkup});

  final Checkup checkup;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final c = checkup;
    final ok = c.healthy == true;
    final score = c.healthScore;
    return SpPress(
        child: Container(
      width: 150,
      decoration: spInkCard(radius: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 100,
            child: c.imagePath == null
                ? const ColoredBox(
                    color: SpPal.stone,
                    child:
                        Icon(Icons.local_florist_outlined, color: SpPal.muted),
                  )
                : spImage(c.imagePath!, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MaterialLocalizations.of(context).formatMediumDate(c.date),
                  style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      c.healthy == null
                          ? Icons.help_outline
                          : ok
                              ? Icons.check_circle
                              : Icons.warning_amber,
                      size: 15,
                      color: c.healthy == null
                          ? SpPal.muted
                          : ok
                              ? SpPal.green
                              : SpPal.red,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        score == null
                            ? (ar ? 'غير معروف' : 'Unknown')
                            : (ar
                                ? 'صحتها ${(score * 100).round()}%'
                                : 'Health ${(score * 100).round()}%'),
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  c.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelSm.copyWith(color: SpPal.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    ));
  }
}
