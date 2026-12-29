import 'package:flutter/material.dart';

String arCount(
    int n, String one, String two, String few, String many, String hundred) {
  if (n == 1) return one;
  if (n == 2) return two;
  final r = n % 100;
  if (r >= 3 && r <= 10) return '$n $few';
  if (r >= 11) return '$n $many';
  return '$n $hundred';
}

String arOrders(int n) =>
    arCount(n, 'طلب واحد', 'طلبان', 'طلبات', 'طلباً', 'طلب');

String arProducts(int n) =>
    arCount(n, 'منتج واحد', 'منتجان', 'منتجات', 'منتجاً', 'منتج');

String arPosts(int n) =>
    arCount(n, 'منشور واحد', 'منشوران', 'منشورات', 'منشوراً', 'منشور');

/// After "كل", "منذ" and the like: "يوم", "يومين", "5 أيام", "12 يوماً".
String arDays(int n) => arCount(n, 'يوم', 'يومين', 'أيام', 'يوماً', 'يوم');

/// "1 order", "3 orders".
String enCount(int n, String one, [String? many]) =>
    '$n ${n == 1 ? one : many ?? '${one}s'}';

String agoText(BuildContext context, DateTime t, {int maxDays = 30}) {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return ar ? 'الآن' : 'now';
  if (d.inHours < 1) {
    final n = d.inMinutes;
    return ar
        ? 'منذ ${arCount(n, 'دقيقة', 'دقيقتين', 'دقائق', 'دقيقة', 'دقيقة')}'
        : '$n min ago';
  }
  if (d.inDays < 1) {
    final n = d.inHours;
    return ar
        ? 'منذ ${arCount(n, 'ساعة', 'ساعتين', 'ساعات', 'ساعة', 'ساعة')}'
        : '$n h ago';
  }
  if (d.inDays < maxDays) {
    return ar ? 'منذ ${arDays(d.inDays)}' : '${d.inDays} d ago';
  }
  return MaterialLocalizations.of(context).formatMediumDate(t);
}
