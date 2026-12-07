import 'package:flutter/material.dart';

/// Layout for a profile page (a company, an engineer). Wide screens: the
/// card ([side]) in a column of its own next to the posts/products ([main]),
/// so the page fills the screen. Phones: one column. [bottom] goes under
/// both, full width.
class SpProfileLayout extends StatelessWidget {
  const SpProfileLayout({
    super.key,
    required this.side,
    required this.main,
    this.bottom = const [],
  });

  final List<Widget> side;
  final List<Widget> main;
  final List<Widget> bottom;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 1000) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [...side, ...main, ...bottom],
            ),
          ),
        );
      }
      final sideW = (c.maxWidth * 0.36).clamp(360.0, 460.0);
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: sideW,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: side,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: main,
                      ),
                    ),
                  ),
                ],
              ),
              ...bottom,
            ],
          ),
        ),
      );
    });
  }
}
