import 'package:flutter/material.dart';

import '../Admin/profile/Admin_profile_screen.dart';

class HomeAdmin extends StatefulWidget {
  const HomeAdmin({super.key});

  @override
  State<HomeAdmin> createState() => _HomeAdminState();
}

class _HomeAdminState extends State<HomeAdmin> {
  int _selectedIndex = 0;

  static const Color primary = Color(0xFF286749);
  static const Color primaryLight = Color(0xFFE6F2E9);
  static const Color background = Color(0xFFF6F8F5);
  static const Color textDark = Color(0xFF20352A);
  static const Color textMuted = Color(0xFF7A8980);

  final List<AdminDestination> _destinations = const [
    AdminDestination('Dashboard', Icons.grid_view_rounded),
    AdminDestination('Products', Icons.local_florist_outlined),
    AdminDestination('Orders', Icons.shopping_bag_outlined),
    AdminDestination('Users', Icons.people_outline_rounded),
    AdminDestination('Settings', Icons.settings_outlined),
  ];

  String _subtitleFor(int index) {
    switch (index) {
      case 0:
        return 'Welcome back! Here is your store overview.';
      case 1:
        return 'Manage your plants and store products.';
      case 2:
        return 'View and manage customer orders.';
      case 3:
        return 'View your registered customers.';
      default:
        return 'Manage your profile and admin preferences.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850;

        return Scaffold(
          backgroundColor: background,
          body: Row(
            children: [
              if (isDesktop) _buildSidebar(),
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(isDesktop),
                    Expanded(
                      child: _buildSelectedPage(isDesktop),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop ? null : _buildMobileNavigation(),
        );
      },
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 245,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  color: primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SmartPlant',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    Text(
                      'ADMIN PANEL',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.4,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 42),
          const Padding(
            padding: EdgeInsets.only(left: 12, bottom: 12),
            child: Text(
              'MAIN MENU',
              style: TextStyle(
                color: textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          ...List.generate(
            _destinations.length,
            (index) => _buildNavigationItem(index),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.spa_rounded, color: primary, size: 27),
                SizedBox(height: 10),
                Text(
                  'Grow your business',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Manage your plants and orders in one place.',
                  style: TextStyle(
                    color: textMuted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'SmartPlant © 2026',
            style: TextStyle(color: textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationItem(int index) {
    final item = _destinations[index];
    final selected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _selectedIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: selected ? primaryLight : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 21,
                color: selected ? primary : textMuted,
              ),
              const SizedBox(width: 13),
              Text(
                item.label,
                style: TextStyle(
                  color: selected ? primary : textMuted,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (selected)
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDesktop) {
    return Container(
      height: 82,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 18,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFEDF0EC)),
        ),
      ),
      child: Row(
        children: [
          if (!isDesktop) ...[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.eco_rounded,
                color: primary,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _destinations[_selectedIndex].label,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _subtitleFor(_selectedIndex),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: primary,
            ),
          ),
          const SizedBox(width: 12),
          // Tap the avatar to open the admin profile (Settings tab).
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => setState(() => _selectedIndex = 4),
            child: CircleAvatar(
              radius: 21,
              backgroundColor: primaryLight,
              child: const Icon(Icons.person, color: primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileNavigation() {
    return NavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        setState(() => _selectedIndex = index);
      },
      backgroundColor: Colors.white,
      indicatorColor: primaryLight,
      elevation: 8,
      destinations: _destinations.map((item) {
        return NavigationDestination(
          icon: Icon(item.icon),
          selectedIcon: Icon(item.icon, color: primary),
          label: item.label,
        );
      }).toList(),
    );
  }

  Widget _buildSelectedPage(bool isDesktop) {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard(isDesktop);
      case 1:
        return _buildPlaceholder(
          'Products',
          Icons.local_florist_outlined,
          'Manage your plants and store products.',
        );
      case 2:
        return _buildPlaceholder(
          'Orders',
          Icons.shopping_bag_outlined,
          'View and manage customer orders.',
        );
      case 3:
        return _buildPlaceholder(
          'Users',
          Icons.people_outline_rounded,
          'View your registered customers.',
        );
      default:
        return const AdminProfileScreen();
    }
  }

  Widget _buildDashboard(bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 30 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeBanner(),
          const SizedBox(height: 25),
          const Text(
            'Store Overview',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Here is what is happening with your store.',
            style: TextStyle(color: textMuted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width >= 1050
                  ? 4
                  : width >= 570
                      ? 2
                      : 1;
              const spacing = 15.0;
              final cardWidth = (width - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _statCard(
                      'Total Products',
                      '128',
                      Icons.local_florist_rounded,
                      const Color(0xFF287653),
                      '+12 this month',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _statCard(
                      'Total Orders',
                      '56',
                      Icons.shopping_bag_rounded,
                      const Color(0xFF4777C8),
                      '8 pending orders',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _statCard(
                      'Customers',
                      '342',
                      Icons.people_alt_rounded,
                      const Color(0xFF9B65C7),
                      '+24 this month',
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _statCard(
                      'Revenue',
                      '\$2,840',
                      Icons.trending_up_rounded,
                      const Color(0xFFD18B36),
                      'Demo amount',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 760) {
                return Column(
                  children: [
                    _buildRecentOrders(),
                    const SizedBox(height: 20),
                    _buildQuickActions(),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _buildRecentOrders()),
                  const SizedBox(width: 20),
                  Expanded(flex: 2, child: _buildQuickActions()),
                ],
              );
            },
          ),
          const SizedBox(height: 25),
          const Center(
            child: Text(
              'SmartPlant Admin • Growing a greener world',
              style: TextStyle(color: textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF245C40), Color(0xFF39845B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome to SmartPlant 🌿',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Manage your store and help more plants thrive.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _selectedIndex = 1),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Manage Products'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.eco_rounded,
            size: 65,
            color: Color(0x99FFFFFF),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDF0EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Text(
            value,
            style: const TextStyle(
              color: textDark,
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOrders() {
    return _panel(
      title: 'Recent Orders',
      trailing: TextButton(
        onPressed: () => setState(() => _selectedIndex = 2),
        child: const Text(
          'View all',
          style: TextStyle(color: primary),
        ),
      ),
      child: Column(
        children: [
          _orderRow(
            'Monstera Deliciosa',
            '#SP-1024',
            '\$34.00',
            'Delivered',
            const Color(0xFF287653),
          ),
          const Divider(height: 25, color: Color(0xFFEDF0EC)),
          _orderRow(
            'ZZ Plant',
            '#SP-1023',
            '\$28.00',
            'Pending',
            const Color(0xFFD18B36),
          ),
          const Divider(height: 25, color: Color(0xFFEDF0EC)),
          _orderRow(
            'Peace Lily',
            '#SP-1022',
            '\$22.00',
            'Processing',
            const Color(0xFF4777C8),
          ),
        ],
      ),
    );
  }

  Widget _orderRow(
    String product,
    String orderId,
    String price,
    String status,
    Color statusColor,
  ) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.local_florist_outlined,
            color: primary,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                orderId,
                style: const TextStyle(
                  color: textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              price,
              style: const TextStyle(
                color: textDark,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return _panel(
      title: 'Quick Actions',
      child: Column(
        children: [
          _quickAction(
            'Add a product',
            'Add plants to your store',
            Icons.add_box_outlined,
            () => setState(() => _selectedIndex = 1),
          ),
          const SizedBox(height: 12),
          _quickAction(
            'Manage orders',
            'Review customer orders',
            Icons.receipt_long_outlined,
            () => setState(() => _selectedIndex = 2),
          ),
          const SizedBox(height: 12),
          _quickAction(
            'View customers',
            'Manage registered users',
            Icons.people_outline_rounded,
            () => setState(() => _selectedIndex = 3),
          ),
        ],
      ),
    );
  }

  Widget _quickAction(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: textMuted,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDF0EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  Widget _buildPlaceholder(
    String title,
    IconData icon,
    String description,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 450),
          width: double.infinity,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFEDF0EC)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: primaryLight,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(icon, color: primary, size: 38),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'This section is ready for implementation.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminDestination {
  final String label;
  final IconData icon;

  const AdminDestination(this.label, this.icon);
}
