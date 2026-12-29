import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/server_status.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/sp_sub_page.dart';
import '../../../core/widgets/sp_tatreez.dart';
import '../../delivery/application/couriers_controller.dart';
import '../../experts/application/chat_controller.dart';
import '../../experts/application/expert_reviews.dart';
import '../../experts/application/experts_controller.dart';
import '../../experts/application/visits_controller.dart';
import '../../home/presentation/widgets/home_showcase.dart';
import '../../my_garden/my_garden_controller.dart';
import '../../orders/application/coupons.dart';
import '../../orders/application/orders_controller.dart';
import '../../posts/companies_section.dart' as public;
import '../../posts/posts.dart';
import '../../profile/application/account_controllers.dart';
import '../../store/application/reviews_controller.dart';
import '../../store/application/store_controller.dart';
import '../../vendors/application/vendors_controller.dart';

/// Loads everything from the server again.
void reloadFromServer(WidgetRef ref) {
  clearServerTrouble();
  ref.read(storeControllerProvider.notifier).load();
  ref.read(reviewsProvider.notifier).load();
  ref.read(couponsProvider.notifier).load();
  ref.read(expertsProvider.notifier).load();
  ref.read(expertReviewsProvider.notifier).load();
  ref.read(ordersProvider.notifier).load();
  ref.read(gardenProvider.notifier).load();
  ref.read(visitsProvider.notifier).load();
  ref.read(chatProvider.notifier).load();
  ref.read(addressesProvider.notifier).load();
  ref.read(couriersProvider.notifier).load();
  ref.read(companiesProvider.notifier).load();
  ref.invalidate(bestSellersProvider);
  ref.invalidate(landNewsProvider);
  ref.invalidate(public.companiesProvider);
  ref.invalidate(feedProvider);
}

class ServerNotice extends ConsumerWidget {
  const ServerNotice({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return ValueListenableBuilder<ServerTrouble?>(
      valueListenable: serverTrouble,
      child: child,
      builder: (context, trouble, child) => Column(
        children: [
          if (trouble != null)
            Material(
              key: const Key('server-notice'),
              color: SpPal.red,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          trouble == ServerTrouble.saving
                              ? (ar
                                  ? 'لم يُحفظ آخر تغيير.'
                                  : 'Your last change was not saved.')
                              : (ar
                                  ? 'تعذّر تحميل بعض البيانات من الخادم.'
                                  : 'Some data could not be loaded.'),
                          style: SpTypography.labelMd
                              .copyWith(color: Colors.white),
                        ),
                      ),
                      TextButton(
                        onPressed: () => reloadFromServer(ref),
                        child: Text(
                          ar ? 'تحديث' : 'Reload',
                          style: SpTypography.labelMd.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: trouble != null,
              child: child!,
            ),
          ),
        ],
      ),
    );
  }
}

class LoadingOrRetry extends ConsumerWidget {
  const LoadingOrRetry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return ValueListenableBuilder<ServerTrouble?>(
      valueListenable: serverTrouble,
      builder: (context, trouble, _) => trouble == null
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: CircularProgressIndicator(color: SpPal.green),
              ),
            )
          : SpEmptyState(
              icon: Icons.cloud_off_rounded,
              title: ar ? 'تعذّر الاتصال بالخادم' : 'Could not reach the server',
              body: ar
                  ? 'تحقق من الإنترنت ثم حاول مرة أخرى.'
                  : 'Check your connection, then try again.',
              action: SpInkButton(
                label: ar ? 'إعادة المحاولة' : 'Try again',
                icon: Icons.refresh_rounded,
                onPressed: () => reloadFromServer(ref),
              ),
            ),
    );
  }
}
