import 'package:flutter/material.dart';

import '../../core/widgets/sp_popover.dart';
import '../../l10n/generated/app_localizations.dart';
import '../experts/visit_screens.dart';
import '../orders/coupon_box.dart';
import '../profile/addresses_screen.dart';
import '../profile/favorites_screen.dart';
import '../profile/settings_screen.dart';
import '../seasonal/seasonal_calendar_screen.dart';

// Small pages that open as a panel over the current screen instead of a
// page of their own. Their routes still work for links.

Future<void> showOffers(BuildContext context) => showPageAsPanel(
      context,
      title: AppLocalizations.of(context)!.offersTitle,
      icon: Icons.local_offer_outlined,
      page: const OffersScreen(),
    );

Future<void> showFavorites(BuildContext context) => showPageAsPanel(
      context,
      title: AppLocalizations.of(context)!.favoritesTitle,
      icon: Icons.favorite_border,
      page: const FavoritesScreen(),
    );

Future<void> showAddresses(BuildContext context) => showPageAsPanel(
      context,
      title: AppLocalizations.of(context)!.addressesTitle,
      icon: Icons.location_on_outlined,
      page: const AddressesScreen(),
    );

Future<void> showSeasonal(BuildContext context) => showPageAsPanel(
      context,
      title: AppLocalizations.of(context)!.seasonTitle,
      icon: Icons.calendar_month,
      page: const SeasonalCalendarScreen(),
    );

Future<void> showMyVisits(BuildContext context) => showPageAsPanel(
      context,
      title: AppLocalizations.of(context)!.visitsTitle,
      icon: Icons.event_outlined,
      page: const MyVisitsScreen(),
    );

Future<void> showSettings(BuildContext context) => showPageAsPanel(
      context,
      title: AppLocalizations.of(context)!.settingsTitle,
      icon: Icons.settings_outlined,
      page: const SettingsScreen(),
    );
