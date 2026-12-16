import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import 'sp_tatreez.dart';

/// Shows an AI reply written in simple Markdown: "#" headings, "**bold**",
/// "-"/"*" bullets and "---" rules. Anything else is plain text.
class SpRichReply extends StatelessWidget {
  const SpRichReply(this.text, {super.key, this.color = SpPal.ink});

  final String text;
  final Color color;

  List<TextSpan> _inline(String line, TextStyle base) {
    final spans = <TextSpan>[];
    final parts = line.split('**');
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      spans.add(
        TextSpan(
          text: parts[i].replaceAll('`', ''),
          style: i.isOdd ? base.copyWith(fontWeight: FontWeight.w800) : base,
        ),
      );
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final base = SpTypography.bodyMd.copyWith(color: color, height: 1.55);
    final children = <Widget>[];

    for (final raw in text.trim().split('\n')) {
      final line = raw.trimRight();
      final t = line.trimLeft();
      if (t.isEmpty) {
        children.add(const SizedBox(height: 6));
      } else if (RegExp(r'^(-{3,}|\*{3,}|_{3,})$').hasMatch(t)) {
        children.add(
          Divider(height: 14, color: color.withValues(alpha: 0.3)),
        );
      } else if (t.startsWith('#')) {
        final title = t.replaceFirst(RegExp(r'^#+\s*'), '');
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 2),
            child: Text.rich(
              TextSpan(
                children: _inline(
                  title,
                  base.copyWith(fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ),
            ),
          ),
        );
      } else if (RegExp(r'^([-*•]|\d+[.)])\s+').hasMatch(t)) {
        final m = RegExp(r'^([-*•]|\d+[.)])\s+').firstMatch(t)!;
        final marker = m.group(1)!;
        final body = t.substring(m.end);
        final indent = (line.length - t.length).clamp(0, 8) * 4.0;
        children.add(
          Padding(
            padding: EdgeInsetsDirectional.only(start: indent, top: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  RegExp(r'\d').hasMatch(marker) ? '$marker ' : '• ',
                  style: base.copyWith(
                    color: SpPal.red,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Expanded(
                  child: Text.rich(TextSpan(children: _inline(body, base))),
                ),
              ],
            ),
          ),
        );
      } else {
        children.add(Text.rich(TextSpan(children: _inline(t, base))));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
