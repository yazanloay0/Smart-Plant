import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/sp_language_button.dart';
import '../../../core/widgets/sp_motion.dart';
import '../../../core/widgets/sp_tatreez.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../notifications/application/notifications_controller.dart';
import '../../notifications/notifications_screen.dart';
import '../../orders/cart_screen.dart';
import '../../orders/orders_sheet.dart';
import '../../profile/application/account_controllers.dart';
import '../../store/application/store_controller.dart';
import '../application/shell_tab_provider.dart';
import '../../auth/presentation/account_gate.dart';
import '../../../core/session/session_provider.dart';
import '../../experts/application/chat_controller.dart';
import '../../experts/messages_panel.dart';
import '../quick_panels.dart';

/// The bar at the top of every customer page: language, notifications,
/// my orders, the cart and the profile initials. Each opens as a quick
/// panel over the page; the initials go to the profile.
class SpTopActionsBar extends StatelessWidget {
  const SpTopActionsBar({super.key, this.showLanguage = true});

  /// The plant doctor has its own language button.
  final bool showLanguage;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SpPal.paper,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: kSpLine)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: SpTopActions(showLanguage: showLanguage),
        ),
      ),
    );
  }
}

/// The buttons themselves, on the left side of the page (as on the home
/// page), in both languages.
class SpTopActions extends ConsumerWidget {
  const SpTopActions({super.key, this.showLanguage = true});

  final bool showLanguage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final unread = ref.watch(unreadNotificationCountProvider);
    final active = ref.watch(activeOrderCountProvider);
    final store = ref.watch(storeControllerProvider);
    final cart = store.cartItemCount;
    final favorites = store.wishlistedIds.length;
    final chats = ref.watch(myUnreadChatsProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    // The smallest phones get a smaller logo and tighter buttons.
    final tiny = MediaQuery.sizeOf(context).width < 400;
    final initials = ref.watch(profileProvider).initials;
    final narrow = MediaQuery.sizeOf(context).width < 480;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: [
          // The logo sits at the end of the home page, not in the bar.
          const Spacer(),
          if (showLanguage && !narrow) const SpLanguageButton(large: true),
          const SizedBox(width: 10),
          // The icons sit together in one rounded dock.
          _Dock(
            compact: narrow,
            children: [
              _IconBtn(
                key: const Key('top-bell'),
                icon: Icons.notifications_outlined,
                label: l10n.notifications,
                small: narrow,
                tiny: tiny,
                dot: unread > 0,
                motion: SpIconMotion.ring,
                onTap: () => showNotifications(context),
              ),
              _IconBtn(
                key: const Key('top-chats'),
                icon: Icons.chat_bubble_outline,
                label: ar ? 'الرسائل' : 'Messages',
                small: narrow,
                tiny: tiny,
                badge: chats > 0 ? '$chats' : null,
                motion: SpIconMotion.bob,
                onTap: () {
                  if (!ensureAccount(context, ref,
                      why: ar
                          ? 'سجّل الدخول لعرض رسائلك مع المهندس والشركات.'
                          : 'Sign in to see your messages.')) {
                    return;
                  }
                  showMessagesPanel(context);
                },
              ),
              // Phones: favourites and orders are on the home shortcuts and
              // the profile, so the bar keeps only what's needed everywhere.
              if (!narrow)
                _IconBtn(
                  key: const Key('top-favorites'),
                  icon: Icons.favorite_border,
                  label: ar ? 'المفضلة' : 'Favorites',
                  small: narrow,
                  tiny: tiny,
                  badge: favorites > 0 ? '$favorites' : null,
                  badgeColor: SpPal.green,
                  motion: SpIconMotion.beat,
                  onTap: () => showFavorites(context),
                ),
              if (!narrow)
                _IconBtn(
                  key: const Key('top-orders'),
                  icon: Icons.receipt_long_outlined,
                  label: l10n.ordersTitle,
                  small: narrow,
                  tiny: tiny,
                  badge: active > 0 ? '$active' : null,
                  motion: SpIconMotion.hop,
                  onTap: () => showMyOrders(context),
                ),
              _IconBtn(
                key: const Key('top-cart'),
                icon: Icons.shopping_bag_outlined,
                label: l10n.shoppingCart,
                small: narrow,
                tiny: tiny,
                badge: cart > 0 ? '$cart' : null,
                motion: SpIconMotion.shake,
                onTap: () => showCartPopover(context),
              ),
            ],
          ),
          const SizedBox(width: 10),
          // A visitor gets "Sign in" here instead of their initials.
          if (!ref.watch(sessionProvider).signedIn)
            SpSignInPill(compact: narrow)
          else
            _Avatar(
              key: const Key('top-avatar'),
              initials: initials,
              size: tiny ? 40 : 46,
              onTap: () {
                ref.read(shellTabProvider.notifier).go(ShellTab.profile);
                context.go(AppRoutes.home);
              },
            ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

/// "Sign in" for a visitor: opens "sign in or create an account".
class SpSignInPill extends StatelessWidget {
  const SpSignInPill({super.key, this.compact = false});

  /// On a phone: the icon alone, so the bar fits.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Material(
      color: SpPal.green,
      shape: const StadiumBorder(),
      child: InkWell(
        key: const Key('top-sign-in'),
        customBorder: const StadiumBorder(),
        onTap: () => showAccountSheet(context),
        child: Padding(
          padding: compact
              ? const EdgeInsets.all(11)
              : const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.login, size: 20, color: Colors.white),
              if (!compact) const SizedBox(width: 6),
              if (!compact)
                Text(
                  ar ? 'تسجيل الدخول' : 'Sign in',
                  style: SpTypography.labelLg.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The rounded capsule the top-bar icons sit in.
class _Dock extends StatelessWidget {
  const _Dock({required this.children, this.compact = false});

  final List<Widget> children;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 2 : 6, vertical: 3),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: kSpLine),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// One top-bar icon: a soft green circle grows behind it under the mouse,
/// the icon plays its own [motion] (on hover and on tap), and the count
/// bubble pops when the number changes.
class _IconBtn extends StatefulWidget {
  const _IconBtn({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.motion,
    this.dot = false,
    this.badge,
    this.small = false,
    this.tiny = false,
    this.badgeColor = SpPal.red,
  });

  final bool small;

  /// The smallest phones: tighter still, so every button fits.
  final bool tiny;
  final Color badgeColor;

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final SpIconMotion motion;
  final bool dot;
  final String? badge;

  @override
  State<_IconBtn> createState() => _IconBtnState();
}

class _IconBtnState extends State<_IconBtn> {
  bool _hover = false;
  bool _down = false;
  int _plays = 0;

  @override
  Widget build(BuildContext context) {
    final box = widget.tiny ? 38.0 : (widget.small ? 44.0 : 50.0);
    final iconSize = widget.tiny ? 22.0 : (widget.small ? 23.0 : 25.0);
    final lit = _hover || _down;
    return Semantics(
      button: true,
      label: widget.label,
      child: Tooltip(
        message: widget.label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() {
            _hover = true;
            _plays++;
          }),
          onExit: (_) => setState(() => _hover = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _down = true),
            onTapCancel: () => setState(() => _down = false),
            onTapUp: (_) => setState(() {
              _down = false;
              _plays++;
            }),
            onTap: widget.onTap,
            child: AnimatedScale(
              scale: _down ? 0.86 : 1,
              duration: Duration(milliseconds: _down ? 80 : 380),
              curve: _down ? Curves.easeOut : Curves.elasticOut,
              child: SizedBox(
                width: box,
                height: box,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Soft circle that grows in behind the icon.
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutBack,
                      width: lit ? box - 6 : 0,
                      height: lit ? box - 6 : 0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: SpPal.green.withValues(alpha: 0.12),
                      ),
                    ),
                    SpIconPlay(
                      trigger: _plays,
                      motion: widget.motion,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          widget.icon,
                          key: ValueKey(lit),
                          size: iconSize,
                          color: lit ? SpPal.green : SpPal.ink,
                        ),
                      ),
                    ),
                    if (widget.dot)
                      Positioned(
                        top: box * 0.2,
                        right: box * 0.22,
                        child: SpPulseRing(
                          color: SpPal.red,
                          size: 9,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: SpPal.red,
                              border: Border.all(color: SpPal.card, width: 1.5),
                            ),
                          ),
                        ),
                      ),
                    if (widget.badge != null)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: SpBadgePop(
                          value: widget.badge!,
                          child: Container(
                            constraints: const BoxConstraints(
                                minWidth: 20, minHeight: 20),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: widget.badgeColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: SpPal.card, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      widget.badgeColor.withValues(alpha: 0.4),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              widget.badge!,
                              style: SpTypography.labelSm.copyWith(
                                color: Colors.white,
                                fontSize: 11,
                                height: 1,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The profile initials in a ring of the app's colours that turns under
/// the mouse.
class _Avatar extends StatefulWidget {
  const _Avatar({
    super.key,
    required this.initials,
    required this.size,
    required this.onTap,
  });

  final String initials;
  final double size;
  final VoidCallback onTap;

  @override
  State<_Avatar> createState() => _AvatarState();
}

class _AvatarState extends State<_Avatar> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _hover = false;

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() => _hover = true);
        _spin.repeat();
      },
      onExit: (_) {
        setState(() => _hover = false);
        _spin.animateTo(1, curve: Curves.easeOut).then((_) => _spin.reset());
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _hover ? 1.08 : 1,
          duration: const Duration(milliseconds: 380),
          curve: Curves.elasticOut,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Turning ring in green, amber and red.
                RotationTransition(
                  turns: _spin,
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(
                        colors: [
                          SpPal.green,
                          SpPal.amber,
                          SpPal.red,
                          SpPal.green,
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: widget.size - 5,
                  height: widget.size - 5,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _hover ? SpPal.green : SpPal.card,
                  ),
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: SpTypography.labelMd.copyWith(
                      color: _hover ? Colors.white : SpPal.green,
                      fontWeight: FontWeight.w900,
                    ),
                    child: Text(widget.initials),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
