import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../profile/application/account_controllers.dart';

// Live weather for the customer's default address, from Open-Meteo
// (free, no API key). It turns the forecast into one plant-care tip.

class DayForecast {
  const DayForecast({
    required this.date,
    required this.code,
    required this.max,
    required this.min,
    required this.rainChance,
  });

  final DateTime date;
  final int code;
  final double max;
  final double min;
  final int rainChance;
}

class Weather {
  const Weather({
    required this.city,
    required this.temp,
    required this.code,
    required this.humidity,
    required this.wind,
    required this.isDay,
    required this.uv,
    required this.days,
  });

  final String city;
  final double temp;
  final int code;
  final int humidity;
  final double wind;
  final bool isDay;
  final double uv;
  final List<DayForecast> days;

  DayForecast get today => days.first;
}

/// Where the weather is for: the default address, else Nablus.
final _weatherPlaceProvider = Provider<({String city, LatLng point})>((ref) {
  final a = ref.watch(addressesProvider).defaultAddress;
  return a == null
      ? (city: 'Nablus', point: const LatLng(32.2211, 35.2544))
      : (city: a.city, point: a.point);
});

final weatherProvider = FutureProvider<Weather>((ref) async {
  final place = ref.watch(_weatherPlaceProvider);
  final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': place.point.latitude.toStringAsFixed(4),
    'longitude': place.point.longitude.toStringAsFixed(4),
    'current':
        'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,is_day',
    'daily': 'weather_code,temperature_2m_max,temperature_2m_min,'
        'precipitation_probability_max,uv_index_max',
    'timezone': 'auto',
    'forecast_days': '4',
  });

  final res = await http.get(uri).timeout(const Duration(seconds: 12));
  if (res.statusCode != 200) {
    throw Exception('weather HTTP ${res.statusCode}');
  }
  final j = jsonDecode(res.body) as Map<String, dynamic>;
  final cur = j['current'] as Map<String, dynamic>;
  final d = j['daily'] as Map<String, dynamic>;
  double n(dynamic v) => (v as num?)?.toDouble() ?? 0;

  final times = (d['time'] as List).cast<String>();
  return Weather(
    city: place.city,
    temp: n(cur['temperature_2m']),
    code: (cur['weather_code'] as num).toInt(),
    humidity: n(cur['relative_humidity_2m']).round(),
    wind: n(cur['wind_speed_10m']),
    isDay: cur['is_day'] == 1,
    uv: n((d['uv_index_max'] as List).first),
    days: [
      for (var i = 0; i < times.length; i++)
        DayForecast(
          date: DateTime.parse(times[i]),
          code: ((d['weather_code'] as List)[i] as num).toInt(),
          max: n((d['temperature_2m_max'] as List)[i]),
          min: n((d['temperature_2m_min'] as List)[i]),
          rainChance:
              n((d['precipitation_probability_max'] as List)[i]).round(),
        ),
    ],
  );
});

// ───────────────────────────── Labels ─────────────────────────────

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

const Map<String, String> _kCityAr = {
  'Nablus': 'نابلس',
  'Ramallah': 'رام الله',
  'Jenin': 'جنين',
  'Tulkarm': 'طولكرم',
  'Qalqilya': 'قلقيلية',
  'Tubas': 'طوباس',
  'Hebron': 'الخليل',
  'Bethlehem': 'بيت لحم',
  'Jericho': 'أريحا',
  'Salfit': 'سلفيت',
  'Asira ash-Shamaliya': 'عصيرة الشمالية',
};

String _city(BuildContext c, String city) =>
    _ar(c) ? (_kCityAr[city] ?? city) : city;

/// WMO weather code -> icon and label.
(IconData, String, String) _sky(int code, bool isDay) {
  if (code == 0) {
    return (
      isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
      'Clear',
      'صافٍ'
    );
  }
  if (code <= 2) {
    return (Icons.wb_cloudy_outlined, 'Partly cloudy', 'غائم جزئياً');
  }
  if (code == 3) return (Icons.cloud_outlined, 'Cloudy', 'غائم');
  if (code == 45 || code == 48) return (Icons.foggy, 'Fog', 'ضباب');
  if (code >= 51 && code <= 57) return (Icons.grain, 'Drizzle', 'رذاذ');
  if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) {
    return (Icons.water_drop_outlined, 'Rain', 'ماطر');
  }
  if (code >= 71 && code <= 77) return (Icons.ac_unit, 'Snow', 'ثلج');
  if (code >= 95) {
    return (Icons.thunderstorm_outlined, 'Thunderstorm', 'عاصفة رعدية');
  }
  return (Icons.cloud_outlined, 'Cloudy', 'غائم');
}

/// One practical tip for the plants, most urgent first.
(IconData, String, String) _plantTip(Weather w) {
  final t = w.today;
  if (t.min <= 3) {
    return (
      Icons.ac_unit,
      'Frost risk tonight: bring pots inside or cover them.',
      'احتمال صقيع الليلة: أدخل الأصص إلى الداخل أو غطّها.'
    );
  }
  if (t.rainChance >= 60) {
    return (
      Icons.umbrella_outlined,
      'Rain is likely, so skip watering outdoor plants today.',
      'يُتوقع هطول الأمطار، أجّل ري النباتات الخارجية اليوم.'
    );
  }
  if (t.max >= 32) {
    return (
      Icons.local_fire_department_outlined,
      'Hot day: water early morning or after sunset, not at noon.',
      'يوم حار: اروِ في الصباح الباكر أو بعد المغرب، وتجنّب وقت الظهيرة.'
    );
  }
  if (w.wind >= 35) {
    return (
      Icons.air,
      'Strong wind: move light pots away from the balcony edge.',
      'رياح قوية: أبعد الأصص الخفيفة عن حافة الشرفة.'
    );
  }
  if (w.humidity <= 30) {
    return (
      Icons.water_drop_outlined,
      'Dry air: mist leafy indoor plants once today.',
      'الجو جاف: رشّ أوراق النباتات الداخلية بالماء مرة واحدة اليوم.'
    );
  }
  if (w.uv >= 8) {
    return (
      Icons.wb_sunny_outlined,
      'Strong sun: give seedlings some afternoon shade.',
      'أشعة شمس قوية: ظلّل الشتلات الصغيرة وقت العصر.'
    );
  }
  return (
    Icons.eco_outlined,
    'Mild weather: a good day to repot or plant.',
    'الجو معتدل: يوم مناسب للتشتيل أو تغيير الأصص.'
  );
}

String _deg(double v) => '\u202A${v.round()}°\u202C';

// ───────────────────────────── Card ─────────────────────────────

const Color _kNight = Color(0xFF223047);
const Color _kOnNight = Color(0xFFF4EEE2);

class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(weatherProvider);
    final ar = _ar(context);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _kNight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          // A large pale star stitched into the corner.
          PositionedDirectional(
            end: -18,
            top: -18,
            child: SpTatreezMotif(
              cell: 11,
              color: _kOnNight.withValues(alpha: 0.07),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: async.when(
              data: (w) => _WeatherBody(w: w),
              loading: () => const SizedBox(
                height: 150,
                child: Center(
                  child: CircularProgressIndicator(
                    color: _kOnNight,
                    strokeWidth: 2,
                  ),
                ),
              ),
              error: (_, __) => SizedBox(
                height: 120,
                child: Row(
                  children: [
                    const Icon(Icons.cloud_off_outlined, color: _kOnNight),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        ar
                            ? 'تعذّر تحميل حالة الطقس. تحقق من اتصالك بالإنترنت.'
                            : 'Could not load the weather. Check your connection.',
                        style: SpTypography.bodyMd.copyWith(color: _kOnNight),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(weatherProvider),
                      child: Text(
                        ar ? 'إعادة' : 'Retry',
                        style: const TextStyle(color: _kOnNight),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherBody extends StatelessWidget {
  const _WeatherBody({required this.w});

  final Weather w;

  @override
  Widget build(BuildContext context) {
    final ar = _ar(context);
    final (skyIcon, skyEn, skyAr) = _sky(w.code, w.isDay);
    final (tipIcon, tipEn, tipAr) = _plantTip(w);
    final muted = _kOnNight.withValues(alpha: 0.7);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.place_outlined, size: 16, color: muted),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                ar
                    ? 'الطقس في ${_city(context, w.city)}'
                    : 'Weather in ${w.city}',
                style: SpTypography.labelMd.copyWith(color: muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(skyIcon, size: 46, color: const Color(0xFFF2C46D)),
            const SizedBox(width: 14),
            Text(
              _deg(w.temp),
              style: SpTypography.headlineLgMobile.copyWith(
                fontSize: 44,
                height: 1,
                fontWeight: FontWeight.w800,
                color: _kOnNight,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ar ? skyAr : skyEn,
                    style: SpTypography.bodyLg.copyWith(
                      color: _kOnNight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${_deg(w.today.max)} / ${_deg(w.today.min)}',
                    style: SpTypography.bodyMd.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _Fact(
              icon: Icons.water_drop_outlined,
              text: ar
                  ? 'الرطوبة \u202A${w.humidity}%\u202C'
                  : 'Humidity ${w.humidity}%',
            ),
            _Fact(
              icon: Icons.air,
              text: ar
                  ? 'الرياح ${w.wind.round()} كم/س'
                  : 'Wind ${w.wind.round()} km/h',
            ),
            _Fact(
              icon: Icons.umbrella_outlined,
              text: ar
                  ? 'المطر \u202A${w.today.rainChance}%\u202C'
                  : 'Rain ${w.today.rainChance}%',
            ),
          ],
        ),
        if (w.days.length > 1) ...[
          const SizedBox(height: 14),
          Divider(color: _kOnNight.withValues(alpha: 0.15), height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in w.days.skip(1))
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        DateFormat.E(locale).format(d.date),
                        style: SpTypography.labelSm.copyWith(color: muted),
                      ),
                      const SizedBox(height: 4),
                      Icon(_sky(d.code, true).$1, size: 20, color: _kOnNight),
                      const SizedBox(height: 4),
                      Text(
                        '${_deg(d.max)} ${_deg(d.min)}',
                        style: SpTypography.labelSm.copyWith(color: _kOnNight),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: _kOnNight.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(tipIcon, size: 18, color: const Color(0xFF9FD3A8)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ar ? tipAr : tipEn,
                  style: SpTypography.bodyMd.copyWith(
                    color: _kOnNight,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = _kOnNight.withValues(alpha: 0.75);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: muted),
        const SizedBox(width: 4),
        Text(text, style: SpTypography.labelMd.copyWith(color: muted)),
      ],
    );
  }
}

/// The weather in one line for the phone home's top card (light text on a
/// dark card): sky, temperature, city and today's plant tip. Tapping it
/// opens the full forecast.
class WeatherStrip extends ConsumerWidget {
  const WeatherStrip({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = _ar(context);
    final w = ref.watch(weatherProvider).value;
    const fg = _kOnNight;
    final muted = fg.withValues(alpha: 0.72);
    if (w == null) {
      return SizedBox(
        height: 40,
        child: Row(
          children: [
            Icon(Icons.cloud_queue, color: muted, size: 20),
            const SizedBox(width: 8),
            Text(
              ar ? 'جارٍ تحميل حالة الطقس…' : 'Getting the weather…',
              style: SpTypography.labelMd.copyWith(color: muted),
            ),
          ],
        ),
      );
    }
    final (skyIcon, skyEn, skyAr) = _sky(w.code, w.isDay);
    final (tipIcon, tipEn, tipAr) = _plantTip(w);
    return InkWell(
      key: const Key('home-weather-strip'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(skyIcon, color: SpPal.amber, size: 26),
              const SizedBox(width: 8),
              Text(
                '${w.temp.round()}°',
                style: SpTypography.headlineMd.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${ar ? skyAr : skyEn} · ${_city(context, w.city)}\n'
                  '${w.today.min.round()}° / ${w.today.max.round()}°',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelMd.copyWith(color: muted),
                ),
              ),
              Icon(
                ar ? Icons.chevron_left : Icons.chevron_right,
                color: muted,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(tipIcon, color: SpPal.amber, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  ar ? tipAr : tipEn,
                  style: SpTypography.labelMd.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
