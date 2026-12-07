import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_popover.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../posts/posts.dart';

/// The latest posts from companies and engineers, on the home page. Hidden
/// when there are none.
class HomePosts extends ConsumerWidget {
  const HomePosts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final posts = ref.watch(feedProvider).value ?? const <Post>[];
    if (posts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ar ? 'آخر المنشورات' : 'Latest posts',
                      style: SpTypography.titleMd.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: SpPal.ink,
                      ),
                    ),
                    Text(
                      ar
                          ? 'من الشركات والمهندسين'
                          : 'From companies and engineers',
                      style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                    ),
                  ],
                ),
              ),
              if (posts.length > 3)
                TextButton(
                  key: const Key('home-all-posts'),
                  onPressed: () => showPageAsPanel(
                    context,
                    title: ar ? 'المنشورات' : 'Posts',
                    icon: Icons.campaign_outlined,
                    page: const FeedPage(),
                  ),
                  style: TextButton.styleFrom(foregroundColor: SpPal.red),
                  child: Text(ar ? 'الكل' : 'All'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          for (final p in posts.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PostCard(post: p),
            ),
        ],
      ),
    );
  }
}
