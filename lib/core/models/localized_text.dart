import 'package:flutter/widgets.dart';

/// Text that comes with the data in both languages (product descriptions,
/// plant facts). The backend is expected to send the same two fields.
class LocalizedText {
  const LocalizedText({required this.en, required this.ar});

  final String en;
  final String ar;

  LocalizedText copyWith({String? en, String? ar}) =>
      LocalizedText(en: en ?? this.en, ar: ar ?? this.ar);

  String of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;
}
