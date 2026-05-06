import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../services/firestore_service.dart';
import '../../../../models/models.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/widgets.dart';

class AdminDashboardScreen extends StatelessWidget {
  final void Function(String) onNavigate;
  const AdminDashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: '📊 Dashboard Overview',
            subtitle: 'Welcome back, Administrator',
            trailing: Row(
              children: [
                OutlineBtn(label: '🔄 Refresh', small: true, onTap: () {}),
                const SizedBox(width: 8),
                GoldBtn(label: '+ New Announcement', small: true, onTap: () => onNavigate('announcements')),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Stat cards
          FutureBuilder<Map<String, int>>(
            future: FirestoreService.getDashboardCounts(),
            builder: (context, snap) {
              final d = snap.data ?? {};
              return GridView.count(
                crossAxisCount: 4,
                crossAxisSpacing: 16, mainAxisSpacing: 16,
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.0,
                children: [
                  StatCard(icon: '📋', value: '${d['pending'] ?? 0}', label: 'Pending Requests', change: '↑ 12% this week', iconBg: const Color(0xFFFFFBEB)),
                  StatCard(icon: '✅', value: '${d['issued'] ?? 0}', label: 'Documents Issued', change: '↑ 8% this month', iconBg: const Color(0xFFECFDF5)),
                  StatCard(icon: '🏘️', value: '${d['residents'] ?? 0}', label: 'Registered Residents', change: '+14 this month', iconBg: const Color(0xFFE0F2FE)),
                  StatCard(icon: '🚨', value: '${d['blotter'] ?? 0}', label: 'Active Blotter Cases', change: '−3 resolved', changePositive: false, iconBg: const Color(0xFFFEF2F2)),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Activity + Announcements row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recent requests
              Expanded(
                flex: 3,
                child: CardContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: '🕐 Recent Requests', linkLabel: 'View All →', onLink: () => onNavigate('requests')),
                      const SizedBox(height: 14),
                      StreamBuilder<List<RequestModel>>(
                        stream: FirestoreService.watchAllRequests(),
                        builder: (ctx, snap) {
                          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                          final items = snap.data!.take(5).toList();
                          if (items.isEmpty) return const EmptyState(icon: '📋', message: 'No requests yet');
                          return Column(
                            children: items.map((r) => _RequestRow(r)).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Announcements
              Expanded(
                flex: 2,
                child: CardContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: '📢 Announcements', linkLabel: 'Manage →', onLink: () => onNavigate('announcements')),
                      const SizedBox(height: 14),
                      StreamBuilder<List<AnnouncementModel>>(
                        stream: FirestoreService.watchAnnouncements(),
                        builder: (ctx, snap) {
                          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                          final items = snap.data!.take(4).toList();
                          if (items.isEmpty) return const EmptyState(icon: '📢', message: 'No announcements');
                          return Column(
                            children: items.map((a) => AnnouncementTile(
                              title: a.title,
                              meta: '${a.category} · ${fmtDateShort(a.postedAt)}',
                              dotColor: a.dotColor,
                            )).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Quick links row
          Row(
            children: [
              _QuickAction('📋', 'New Request', AppColors.amber, () => onNavigate('requests')),
              const SizedBox(width: 12),
              _QuickAction('📢', 'Post Announcement', AppColors.sky, () => onNavigate('announcements')),
              const SizedBox(width: 12),
              _QuickAction('🚨', 'File Blotter', AppColors.red, () => onNavigate('blotter')),
              const SizedBox(width: 12),
              _QuickAction('📂', 'Upload Document', AppColors.teal, () => onNavigate('disclosure')),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestRow extends StatelessWidget {
  final RequestModel r;
  const _RequestRow(this.r);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border, width: 1))),
      child: Row(
        children: [
          AvatarCircle(initials: r.residentName.isNotEmpty ? r.residentName[0] : '?', bg: AppColors.navy3, size: 28, fontSize: 11),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.residentName, style: AppText.dmSans(size: 12, weight: FontWeight.w600)),
                Text(r.docType, style: AppText.dmSans(size: 11, color: AppColors.muted)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusBadge.fromStatus(r.status),
              const SizedBox(height: 2),
              Text(fmtDate(r.filedAt), style: AppText.dmSans(size: 10, color: AppColors.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String icon, label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(this.icon, this.label, this.color, this.onTap);
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: .2), width: 1.5),
          ),
          child: Column(
            children: [
              Text(icon, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 6),
              Text(label, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: color), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
