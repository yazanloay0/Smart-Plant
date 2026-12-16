import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/localized_text.dart';
import '../../../core/api/api_client.dart';
import '../../../core/session/session_provider.dart';

/// What kind of help an expert gives.
enum ExpertSpecialty {
  /// Agricultural engineer: diseases, soil, fertilising, plans.
  agronomist,

  /// Plant doctor: pests and diseases.
  pathologist,

  /// Landscape engineer: garden and balcony design.
  landscaper,

  /// Irrigation technician: drip systems, timers, leaks.
  irrigation,

  /// Gardener / technician: pruning, planting, maintenance visits.
  gardener,
}

extension ExpertSpecialtyInfo on ExpertSpecialty {
  IconData get icon => switch (this) {
        ExpertSpecialty.agronomist => Icons.science_outlined,
        ExpertSpecialty.pathologist => Icons.coronavirus_outlined,
        ExpertSpecialty.landscaper => Icons.architecture,
        ExpertSpecialty.irrigation => Icons.water_drop_outlined,
        ExpertSpecialty.gardener => Icons.content_cut,
      };

  /// Words (Arabic and English) that hint a question needs this specialty.
  /// Used to suggest an expert after an AI answer.
  List<String> get keywords => switch (this) {
        ExpertSpecialty.pathologist => [
            'disease',
            'fung',
            'pest',
            'insect',
            'spot',
            'mildew',
            'rot',
            'aphid',
            'مرض',
            'فطر',
            'حشر',
            'بقع',
            'عفن',
            'من ',
            'آفة',
          ],
        ExpertSpecialty.irrigation => [
            'irrigat',
            'drip',
            'sprinkler',
            'timer',
            'pipe',
            'ري ',
            'تنقيط',
            'رشاش',
            'مواسير',
            'شبكة',
          ],
        ExpertSpecialty.landscaper => [
            'design',
            'landscap',
            'balcony',
            'layout',
            'garden plan',
            'تصميم',
            'تنسيق',
            'بلكونة',
            'حديقة البيت',
            'ديكور',
          ],
        ExpertSpecialty.gardener => [
            'prun',
            'trim',
            'plant a tree',
            'repot',
            'maintenance',
            'تقليم',
            'قص',
            'غرس',
            'تغيير الأصيص',
            'صيانة',
          ],
        ExpertSpecialty.agronomist => [
            'soil',
            'fertil',
            'yellow',
            'nutrient',
            'compost',
            'تربة',
            'سماد',
            'اصفرار',
            'تسميد',
            'مغذيات',
          ],
      };
}

class Expert {
  const Expert({
    required this.id,
    required this.name,
    required this.email,
    required this.specialty,
    required this.city,
    required this.yearsExperience,
    required this.rating,
    required this.reviewCount,
    required this.bio,
    required this.services,
    this.available = true,
    this.approved = true,
    this.photo,
    this.workDays = const [1, 2, 3, 4, 6, 7],
    this.workSlots = const [
      '09:00 – 11:00',
      '11:00 – 13:00',
      '13:00 – 15:00',
      '15:00 – 17:00',
    ],
  });

  /// Weekdays the engineer works ([DateTime.weekday]: 1 Monday ... 7 Sunday).
  final List<int> workDays;

  /// Two-hour windows the engineer takes visits in, earliest first.
  final List<String> workSlots;

  bool worksOn(DateTime day) => workDays.contains(day.weekday);

  /// Profile photo ('/uploads/...'), set by the engineer.
  final String? photo;

  final String id;
  final LocalizedText name;
  final String email;
  final ExpertSpecialty specialty;
  final LocalizedText city;
  final int yearsExperience;
  final double rating;
  final int reviewCount;
  final LocalizedText bio;
  final List<LocalizedText> services;

  /// The expert can switch this from their dashboard.
  final bool available;

  /// The admin approves new experts before users can see them.
  final bool approved;

  String initials(BuildContext context) {
    // Skip titles such as "م." / "د." / "Eng." / "Dr.".
    final parts = name
        .of(context)
        .split(' ')
        .where((p) => p.isNotEmpty && !p.endsWith('.'));
    return parts.take(2).map((p) => p.substring(0, 1)).join();
  }

  Expert copyWith({
    bool? available,
    bool? approved,
    List<int>? workDays,
    List<String>? workSlots,
  }) =>
      Expert(
        photo: photo,
        id: id,
        name: name,
        email: email,
        specialty: specialty,
        city: city,
        yearsExperience: yearsExperience,
        rating: rating,
        reviewCount: reviewCount,
        bio: bio,
        services: services,
        available: available ?? this.available,
        approved: approved ?? this.approved,
        workDays: workDays ?? this.workDays,
        workSlots: workSlots ?? this.workSlots,
      );
}

/// Demo password for the engineer account.
const String kExpertDemoPassword = 'Engineer@123';

class ExpertsController extends Notifier<List<Expert>> {
  /// True once the engineers came from the server (/experts).
  bool fromServer = false;

  /// The app's id ('e1') -> users.id on the server.
  final Map<String, String> _serverIds = {};

  String? serverIdOf(String appId) => _serverIds[appId];

  /// App id for a server engineer: the built-in id when the email matches
  /// (so signing in as the engineer keeps working), else 'e<server id>'.
  String appIdFor(String serverId) {
    for (final e in _serverIds.entries) {
      if (e.value == serverId) return e.key;
    }
    return 'e$serverId';
  }

  @override
  List<Expert> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) load();
    });
    Future.microtask(load);
    return kSeedExperts;
  }

  Future<void>? _loading;

  /// Waits for the engineer list, so chats, visits and reviews can match
  /// server ids to the app's ids. Loads it once if it isn't there yet.
  Future<void> ready() => fromServer ? Future.value() : (_loading ??= load());

  Future<void> load() async {
    try {
      final rows = await apiSend('GET', '/experts',
          token: ref.read(sessionProvider).token) as List;
      final list = <Expert>[];
      for (final j in rows.cast<Map<String, dynamic>>()) {
        final email = j['email'] as String;
        final seeded = kSeedExperts.where((e) => e.email == email);
        final appId = seeded.isEmpty ? 'e${j['id']}' : seeded.first.id;
        _serverIds[appId] = j['id'] as String;
        LocalizedText text(Object? m) => LocalizedText(
              en: (m as Map)['en'] as String,
              ar: m['ar'] as String,
            );
        list.add(Expert(
          id: appId,
          name: text(j['name']),
          email: email,
          specialty: ExpertSpecialty.values
                  .where((s) => s.name == j['specialty'])
                  .firstOrNull ??
              ExpertSpecialty.agronomist,
          city: text(j['city']),
          yearsExperience: (j['yearsExperience'] as num).toInt(),
          rating: (j['rating'] as num).toDouble(),
          reviewCount: (j['reviewCount'] as num).toInt(),
          bio: text(j['bio']),
          services: [for (final s in j['services'] as List) text(s)],
          available: j['available'] as bool,
          approved: j['approved'] as bool,
          photo: j['photo'] as String?,
          workDays: [
            for (final d in (j['workDays'] as List? ?? const []))
              (d as num).toInt(),
          ],
          workSlots: (j['workSlots'] as List? ?? const []).cast<String>(),
        ));
      }
      fromServer = true;
      state = list;
    } on ApiException catch (e) {
      debugPrint('Engineers: using built-in list (${e.code}).');
    }
  }

  Future<void> _patch(String id, Map<String, dynamic> body) async {
    final sid = _serverIds[id];
    final token = ref.read(sessionProvider).token;
    if (!fromServer || sid == null || token == null) return;
    try {
      await apiSend('PATCH', '/experts/$sid', token: token, body: body);
    } on ApiException catch (e) {
      debugPrint('Engineers: not saved (${e.code}), reloading.');
      await load();
    }
  }

  Expert? byId(String id) {
    for (final e in state) {
      if (e.id == id) return e;
    }
    return null;
  }

  Expert? byEmail(String email) {
    final e = email.trim().toLowerCase();
    for (final x in state) {
      if (x.email == e) return x;
    }
    return null;
  }

  void _update(String id, Expert Function(Expert) change) => state = [
        for (final e in state)
          if (e.id == id) change(e) else e,
      ];

  void setAvailable(String id, bool value) {
    _update(id, (e) => e.copyWith(available: value));
    _patch(id, {'available': value});
  }

  /// The signed-in engineer saves their working hours (PUT /experts/me/hours).
  /// Returns the server's error code, or null when saved.
  Future<String?> saveMyHours(
      String id, List<int> days, List<String> slots) async {
    final token = ref.read(sessionProvider).token;
    if (token == null) return 'unauthorized';
    try {
      final r = await apiSend('PUT', '/experts/me/hours',
          token: token, body: {'days': days, 'slots': slots}) as Map;
      _update(
        id,
        (e) => e.copyWith(
          workDays: [for (final d in r['workDays'] as List) (d as num).toInt()],
          workSlots: (r['workSlots'] as List).cast<String>(),
        ),
      );
      return null;
    } on ApiException catch (e) {
      return e.code;
    }
  }

  void setApproved(String id, bool value) {
    _update(id, (e) => e.copyWith(approved: value));
    _patch(id, {'approved': value});
  }

  /// The signed-in engineer saves their page (PATCH /experts/me). Returns
  /// the server's error code, or null when saved.
  Future<String?> saveMyProfile({
    required String name,
    required ExpertSpecialty specialty,
    required String city,
    required int yearsExperience,
    required String bio,
    required List<String> services,
    String? photoUrl,
    bool photoChanged = false,
  }) async {
    final token = ref.read(sessionProvider).token;
    if (token == null) return 'unauthorized';
    try {
      await apiSend('PATCH', '/experts/me', token: token, body: {
        'name': name,
        'specialty': specialty.name,
        'city': city,
        'yearsExperience': yearsExperience,
        'bio': bio,
        'services': services,
        if (photoChanged) 'photoUrl': photoUrl,
      });
      await load();
      return null;
    } on ApiException catch (e) {
      return e.code;
    }
  }

  void add(Expert expert) => state = [...state, expert];

  void remove(String id) => state = [
        for (final e in state)
          if (e.id != id) e,
      ];
}

final expertsProvider =
    NotifierProvider<ExpertsController, List<Expert>>(ExpertsController.new);

/// Experts users may see and contact.
final visibleExpertsProvider = Provider<List<Expert>>(
  (ref) => [
    for (final e in ref.watch(expertsProvider))
      if (e.approved) e,
  ],
);

/// Expert to suggest for a question, or null if it isn't about a topic
/// an expert handles. Prefers a matching specialty, then the best rated.
Expert? suggestExpertFor(String text, List<Expert> experts) {
  final t = text.toLowerCase();
  final available = [
    for (final e in experts)
      if (e.available) e,
  ]..sort((a, b) => b.rating.compareTo(a.rating));
  if (available.isEmpty) return null;
  for (final specialty in ExpertSpecialty.values) {
    if (specialty.keywords.any(t.contains)) {
      for (final e in available) {
        if (e.specialty == specialty) return e;
      }
      return available.first;
    }
  }
  return null;
}

const List<Expert> kSeedExperts = [
  Expert(
    id: 'e1',
    name: LocalizedText(en: 'Eng. Mahmoud Yaseen', ar: 'م. محمود ياسين'),
    email: 'engineer@smartplant.com',
    specialty: ExpertSpecialty.agronomist,
    city: LocalizedText(en: 'Asira ash-Shamaliya', ar: 'عصيرة الشمالية'),
    yearsExperience: 10,
    rating: 4.9,
    reviewCount: 58,
    bio: LocalizedText(
      en: 'Agricultural engineer from Asira ash-Shamaliya. Plant diseases '
          'and pests, soil and fertilising, olive and fruit trees, '
          'irrigation and home gardens.',
      ar: 'مهندس زراعي من عصيرة الشمالية. أمراض النبات والآفات، التربة '
          'والتسميد، أشجار الزيتون والأشجار المثمرة، الري والحدائق '
          'المنزلية.',
    ),
    services: [
      LocalizedText(en: 'Plant disease diagnosis', ar: 'تشخيص أمراض النبات'),
      LocalizedText(en: 'Soil and fertiliser plan', ar: 'التربة وخطة التسميد'),
      LocalizedText(
          en: 'Olive and fruit trees', ar: 'الزيتون والأشجار المثمرة'),
      LocalizedText(en: 'Irrigation advice', ar: 'نصائح الري'),
      LocalizedText(en: 'Home garden consultation', ar: 'استشارة حديقة منزلية'),
    ],
  ),
];
