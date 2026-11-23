import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/localized_text.dart';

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
  });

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

  Expert copyWith({bool? available, bool? approved}) => Expert(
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
      );
}

/// Demo password for the engineer account.
const String kExpertDemoPassword = 'Engineer@123';

class ExpertsController extends Notifier<List<Expert>> {
  // TODO(data layer): GET /experts.
  @override
  List<Expert> build() => kSeedExperts;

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

  void setAvailable(String id, bool value) =>
      _update(id, (e) => e.copyWith(available: value));

  void setApproved(String id, bool value) =>
      _update(id, (e) => e.copyWith(approved: value));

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
