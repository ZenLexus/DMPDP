import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../screens/admin/admin_dashboard.dart';
import '../../screens/admin/admin_analytics.dart';
import '../../screens/admin/admin_users.dart';
import '../../screens/admin/admin_residents.dart';
// import '../screens/admin/admin_blotter.dart';
// import '../screens/admin/admin_settings.dart';
// import '../screens/admin/admin_logs.dart';
import '../../screens/official/official_dashboard.dart';
import '../../screens/official/official_clearance.dart';
import '../../screens/resident/resident_dashboard.dart';
import '../../screens/resident/resident_services.dart';
import '../../screens/resident/resident_my_requests.dart';
import '../../screens/shared/shared_requests.dart';
import '../../screens/shared/shared_announcements.dart';
import '../../screens/shared/shared_disclosure.dart';
import '../../screens/shared/shared_profile.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String _activePanel = 'dash';
  bool _sidebarCollapsed = false;

  // ── Nav Definitions per Role ─────────────────────────────
  List<_NavSection> _getNav(String role) {
    switch (role) {
      case 'admin':
        return [
          _NavSection('OVERVIEW', [
            _NavItem('dash', '📊', 'Dashboard'),
            _NavItem('analytics', '📈', 'Analytics & Reports'),
          ]),
          _NavSection('USER MANAGEMENT', [
            _NavItem('users', '👥', 'User Accounts', badge: 3),
            _NavItem('officials', '⚖️', 'Officials & Staff'),
            _NavItem('residents', '🏘️', 'Resident Registry'),
          ]),
          _NavSection('OPERATIONS', [
            _NavItem('requests', '📋', 'All Requests', badge: 7),
            _NavItem('disclosure', '📂', 'Public Disclosure'),
            _NavItem('announcements', '📢', 'Announcements'),
            _NavItem('blotter', '🚨', 'Blotter Records'),
          ]),
          _NavSection('SYSTEM', [
            _NavItem('settings', '⚙️', 'System Settings'),
            _NavItem('logs', '🗒️', 'Audit Logs'),
          ]),
        ];
      case 'official':
        return [
          _NavSection('OVERVIEW', [_NavItem('dash', '📊', 'Dashboard')]),
          _NavSection('DOCUMENT SERVICES', [
            _NavItem('requests', '📋', 'Pending Requests', badge: 5),
            _NavItem('clearance', '📜', 'Issue Clearance'),
            _NavItem('blotter', '🚨', 'Blotter'),
          ]),
          _NavSection('RECORDS', [
            _NavItem('residents', '🏘️', 'Resident Records'),
            _NavItem('disclosure', '📂', 'Public Disclosure'),
            _NavItem('announcements', '📢', 'Announcements'),
          ]),
          _NavSection('ACCOUNT', [_NavItem('profile', '👤', 'My Profile')]),
        ];
      case 'resident':
      default:
        return [
          _NavSection('OVERVIEW', [_NavItem('dash', '🏠', 'My Dashboard')]),
          _NavSection('SERVICES', [
            _NavItem('services', '📄', 'Request Documents'),
            _NavItem('myRequests', '📋', 'My Requests', badge: 2),
          ]),
          _NavSection('INFORMATION', [
            _NavItem('announcements', '📢', 'Announcements'),
            _NavItem('disclosure', '📂', 'Public Disclosure'),
          ]),
          _NavSection('ACCOUNT', [_NavItem('profile', '👤', 'My Profile')]),
        ];
    }
  }

  String _panelTitle(String panel) {
    const titles = {
      'dash': 'Dashboard', 'analytics': 'Analytics & Reports',
      'users': 'User Accounts', 'officials': 'Officials & Staff',
      'residents': 'Resident Registry', 'requests': 'Document Requests',
      'disclosure': 'Public Disclosure', 'announcements': 'Announcements',
      'blotter': 'Blotter Records', 'settings': 'System Settings',
      'logs': 'Audit Logs', 'profile': 'My Profile',
      'services': 'Request Documents', 'myRequests': 'My Requests',
      'clearance': 'Issue Clearance',
    };
    return titles[panel] ?? panel;
  }

  Widget _buildPanel(String panel, String role) {
    // Shared panels
    switch (panel) {
      case 'announcements': return SharedAnnouncementsScreen(role: role, onNavigate: _navigate);
      case 'disclosure':    return SharedDisclosureScreen(role: role);
      case 'profile':       return SharedProfileScreen();
      case 'requests':      return SharedRequestsScreen(role: role);
      case 'residents':     return AdminResidentsScreen();
    }
    // Role-specific panels
    if (role == 'admin') {
      switch (panel) {
        case 'dash':      return AdminDashboardScreen(onNavigate: _navigate);
        case 'analytics': return AdminAnalyticsScreen();
        case 'users':     return AdminUsersScreen();
        case 'blotter':   return AdminBlotterScreen();
        case 'settings':  return AdminSettingsScreen();
        case 'logs':      return AdminLogsScreen();
        case 'officials': return AdminUsersScreen(filterRole: 'official');
      }
    }
    if (role == 'official') {
      switch (panel) {
        case 'dash':      return OfficialDashboardScreen(onNavigate: _navigate);
        case 'blotter':   return AdminBlotterScreen();
        case 'clearance': return OfficialClearanceScreen();
      }
    }
    if (role == 'resident') {
      switch (panel) {
        case 'dash':       return ResidentDashboardScreen(onNavigate: _navigate);
        case 'services':   return ResidentServicesScreen();
        case 'myRequests': return ResidentMyRequestsScreen();
      }
    }
    return Center(child: Text('Panel: $panel', style: AppText.playfair(size: 18)));
  }

  void _navigate(String panel) => setState(() => _activePanel = panel);

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    if (user == null) return const SizedBox.shrink();
    final role = user.role;
    final roleColor = AppColors.roleColor(role);
    final nav = _getNav(role);

    return Scaffold(
      body: Row(
        children: [
          // ── Sidebar ────────────────────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOut,
            width: _sidebarCollapsed ? 64 : 260,
            color: AppColors.navy,
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x10FFFFFF)))),
                  child: Row(
                    children: [
                      Container(
                        width: 38, height: 38,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppColors.gold, AppColors.gold3]),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(child: Text('BPS', style: AppText.playfair(size: 10, weight: FontWeight.w900, color: Colors.white))),
                      ),
                      if (!_sidebarCollapsed) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Barangay Portal', style: AppText.playfair(size: 12, weight: FontWeight.w700, color: Colors.white)),
                              Text('MANAGEMENT SYSTEM', style: AppText.dmSans(size: 8, color: Colors.white38)),
                            ],
                          ),
                        ),
                      ],
                      IconButton(
                        icon: Icon(_sidebarCollapsed ? Icons.menu : Icons.menu_open, color: Colors.white38, size: 18),
                        onPressed: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                        padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),

                // Role badge
                if (!_sidebarCollapsed)
                  Container(
                    margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: roleColor.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: roleColor.withValues(alpha: .25)),
                    ),
                    child: Row(
                      children: [
                        Container(width: 7, height: 7, decoration: BoxDecoration(color: roleColor, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Text(role[0].toUpperCase() + role.substring(1), style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: Colors.white70)),
                      ],
                    ),
                  ),

                // Nav items
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    children: [
                      for (final section in nav) ...[
                        if (!_sidebarCollapsed)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                            child: Text(section.label, style: AppText.dmSans(size: 10, weight: FontWeight.w700, color: Colors.white30)),
                          ),
                        for (final item in section.items)
                          _buildNavItem(item),
                      ],
                    ],
                  ),
                ),

                // Footer user
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x10FFFFFF)))),
                  child: Row(
                    children: [
                      AvatarCircle(initials: user.avatarInitials, bg: roleColor, size: 32),
                      if (!_sidebarCollapsed) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.name, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(user.email, style: AppText.dmSans(size: 10, color: Colors.white38), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.white30, size: 16),
                          onPressed: () => context.read<AppState>().signOut(),
                          tooltip: 'Sign Out',
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Main Area ──────────────────────────────────────
          Expanded(
            child: Column(
              children: [
                // Topbar
                Container(
                  height: 62,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Text(_panelTitle(_activePanel), style: AppText.playfair(size: 17)),
                      const Spacer(),
                      // Search
                      Container(
                        width: 220,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.slate,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            const Icon(Icons.search, color: AppColors.muted, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                style: AppText.dmSans(size: 12),
                                decoration: InputDecoration(
                                  hintText: 'Search…',
                                  hintStyle: AppText.dmSans(size: 12, color: AppColors.muted),
                                  border: InputBorder.none,
                                  isDense: true, contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Notification bell
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border, width: 1.5),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Stack(
                          children: [
                            const Center(child: Icon(Icons.notifications_outlined, color: AppColors.muted, size: 18)),
                            Positioned(top: 6, right: 6, child: Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(color: AppColors.red, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                            )),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Role pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: roleColor.withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: roleColor.withValues(alpha: .3)),
                        ),
                        child: Text(
                          role[0].toUpperCase() + role.substring(1),
                          style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: roleColor),
                        ),
                      ),
                    ],
                  ),
                ),

                // Panel content
                Expanded(
                  child: _buildPanel(_activePanel, role),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(_NavItem item) {
    final isActive = _activePanel == item.id;
    return GestureDetector(
      onTap: () => setState(() => _activePanel = item.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 2),
        padding: EdgeInsets.symmetric(horizontal: _sidebarCollapsed ? 14 : 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.gold2.withValues(alpha: .15) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: isActive ? AppColors.gold2.withValues(alpha: .2) : Colors.transparent),
        ),
        child: Row(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: isActive ? AppColors.gold2 : Colors.white.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(child: Text(item.icon, style: const TextStyle(fontSize: 15))),
            ),
            if (!_sidebarCollapsed) ...[
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  item.label,
                  style: AppText.dmSans(size: 13, weight: isActive ? FontWeight.w600 : FontWeight.w500, color: isActive ? Colors.white : Colors.white70),
                ),
              ),
              if (item.badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(20)),
                  child: Text('${item.badge}', style: AppText.dmSans(size: 10, weight: FontWeight.w700, color: Colors.white)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavSection { final String label; final List<_NavItem> items; _NavSection(this.label, this.items); }
class _NavItem {
  final String id, icon, label;
  final int? badge;
  _NavItem(this.id, this.icon, this.label, {this.badge});
}
