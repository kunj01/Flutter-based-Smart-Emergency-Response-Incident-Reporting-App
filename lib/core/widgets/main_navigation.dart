import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../../features/incident/screens/incident_list_screen.dart';
import '../../features/incident/screens/report_incident_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/search/screens/search_filter_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<_NavItem> _navItems = [
    _NavItem(icon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.add_circle_rounded, label: 'Report'),
    _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard'),
    _NavItem(icon: Icons.search_rounded, label: 'Search'),
  ];

  final List<Widget> _screens = [
    const IncidentListScreen(),
    const ReportIncidentScreen(),
    const AdminDashboardScreen(),
    const SearchFilterScreen(),
  ];

  void _onTabTap(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Sign Out',
            style: AppTheme.titleStyle.copyWith(fontSize: 17)),
        content: Text(
          'Are you sure you want to sign out?',
          style: AppTheme.subtitleStyle,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: AppTheme.bodyStyle
                    .copyWith(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.critical,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryAccent, Color(0xFF6366F1)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.shield_rounded,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text('RespondX',
                style: AppTheme.titleStyle.copyWith(fontSize: 16)),
          ],
        ),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Row(
                children: [
                  // Role badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: auth.isAdmin
                          ? AppTheme.critical.withOpacity(0.15)
                          : AppTheme.primaryAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: auth.isAdmin
                            ? AppTheme.critical.withOpacity(0.5)
                            : AppTheme.primaryAccent.withOpacity(0.5),
                      ),
                    ),
                    child: Text(
                      auth.isAdmin ? '🛡️ Admin' : '👤 User',
                      style: AppTheme.captionStyle.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: auth.isAdmin
                            ? AppTheme.critical
                            : AppTheme.primaryAccent,
                      ),
                    ),
                  ),
                  // Avatar + logout
                  GestureDetector(
                    onTap: () => _showLogoutDialog(context),
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10),
                      child: Tooltip(
                        message: 'Sign out (${user.name})',
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor:
                              AppTheme.primaryAccent.withOpacity(0.2),
                          child: Text(
                            user.initials,
                            style: AppTheme.captionStyle.copyWith(
                              color: AppTheme.primaryAccent,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.02),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        items: _navItems,
        onTap: _onTabTap,
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  _NavItem({required this.icon, required this.label});
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;

  const _BottomNav({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.06)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final isSelected = index == currentIndex;
              final isReport = index == 1;

              return GestureDetector(
                onTap: () => onTap(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.symmetric(
                    horizontal: isReport ? 16 : 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isReport
                        ? (isSelected
                            ? AppTheme.critical
                            : AppTheme.critical.withOpacity(0.15))
                        : (isSelected
                            ? AppTheme.primaryAccent.withOpacity(0.15)
                            : Colors.transparent),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[index].icon,
                        color: isReport
                            ? (isSelected
                                ? Colors.white
                                : AppTheme.critical)
                            : (isSelected
                                ? AppTheme.primaryAccent
                                : AppTheme.textSecondary),
                        size: isReport ? 26 : 22,
                      ),
                      const SizedBox(height: 4),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: AppTheme.captionStyle.copyWith(
                          color: isReport
                              ? (isSelected
                                  ? Colors.white
                                  : AppTheme.critical)
                              : (isSelected
                                  ? AppTheme.primaryAccent
                                  : AppTheme.textSecondary),
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          fontSize: 11,
                        ),
                        child: Text(items[index].label),
                      ),
                    ],
                  ),
                ).animate(target: isSelected ? 1 : 0).scaleXY(
                      begin: 1,
                      end: 1.05,
                      duration: 200.ms,
                    ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
