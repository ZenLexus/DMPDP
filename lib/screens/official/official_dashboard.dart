import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../services/firestore_service.dart';
import '../../../../services/auth_service.dart';
import '../../../../models/models.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/widgets.dart';

// ══════════════════════════════════════════════════════════════
// Official Dashboard
// ══════════════════════════════════════════════════════════════
class OfficialDashboardScreen extends StatelessWidget {
  final void Function(String) onNavigate;
  const OfficialDashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(
          title: '📊 Official Dashboard',
          subtitle: 'Welcome, ${user?.name ?? 'Official'}',
          trailing: GoldBtn(label: '+ Issue Clearance', small: true, onTap: () => onNavigate('clearance')),
        ),
        const SizedBox(height: 22),

        // Stats
        FutureBuilder<Map<String, int>>(
          future: FirestoreService.getDashboardCounts(),
          builder: (ctx, snap) {
            final d = snap.data ?? {};
            return GridView.count(
              crossAxisCount: 4, crossAxisSpacing: 16, mainAxisSpacing: 16,
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 2.0,
              children: [
                StatCard(icon: '📋', value: '${d['pending'] ?? 0}', label: 'Pending Requests', iconBg: const Color(0xFFFFFBEB)),
                StatCard(icon: '✅', value: '${d['issued'] ?? 0}', label: 'Issued Today', iconBg: const Color(0xFFECFDF5)),
                StatCard(icon: '🚨', value: '${d['blotter'] ?? 0}', label: 'Active Cases', iconBg: const Color(0xFFFEF2F2)),
                StatCard(icon: '🏘️', value: '${d['residents'] ?? 0}', label: 'Residents Served', iconBg: const Color(0xFFE0F2FE)),
              ],
            );
          },
        ),
        const SizedBox(height: 24),

        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: CardContainer(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SectionHeader(title: '⚡ Pending for Action', linkLabel: 'All Requests →', onLink: () => onNavigate('requests')),
              const SizedBox(height: 14),
              StreamBuilder<List<RequestModel>>(
                stream: FirestoreService.watchPendingRequests(),
                builder: (ctx, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final items = snap.data!.take(6).toList();
                  if (items.isEmpty) return const EmptyState(icon: '✅', message: 'No pending requests');
                  return Column(children: items.map((r) => _PendingRow(r, onNavigate: onNavigate)).toList());
                },
              ),
            ]),
          )),
          const SizedBox(width: 16),
          Expanded(flex: 2, child: Column(children: [
            CardContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionHeader(title: '🕐 Quick Actions'),
              const SizedBox(height: 14),
              _QuickBtn('📜 Issue Clearance', AppColors.navy, () => onNavigate('clearance')),
              const SizedBox(height: 8),
              _QuickBtn('🚨 File Blotter', AppColors.red, () => onNavigate('blotter')),
              const SizedBox(height: 8),
              _QuickBtn('📢 Post Announcement', AppColors.sky, () => onNavigate('announcements')),
            ])),
            const SizedBox(height: 16),
            StreamBuilder<List<AnnouncementModel>>(
              stream: FirestoreService.watchAnnouncements(),
              builder: (ctx, snap) {
                final items = (snap.data ?? []).take(3).toList();
                return CardContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SectionHeader(title: '📢 Recent Announcements', linkLabel: 'View All →', onLink: () => onNavigate('announcements')),
                  const SizedBox(height: 12),
                  ...items.map((a) => AnnouncementTile(title: a.title, meta: fmtDateShort(a.postedAt), dotColor: a.dotColor)),
                  if (items.isEmpty) const EmptyState(icon: '📢', message: 'No announcements'),
                ]));
              },
            ),
          ])),
        ]),
      ]),
    );
  }
}

class _PendingRow extends StatelessWidget {
  final RequestModel r;
  final void Function(String) onNavigate;
  const _PendingRow(this.r, {required this.onNavigate});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
    child: Row(children: [
      AvatarCircle(initials: r.residentName.isNotEmpty ? r.residentName[0] : '?', bg: AppColors.teal, size: 28, fontSize: 11),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(r.residentName, style: AppText.dmSans(size: 12, weight: FontWeight.w600)),
        Text(r.docType, style: AppText.dmSans(size: 11, color: AppColors.muted)),
      ])),
      StatusBadge.fromStatus(r.status),
      const SizedBox(width: 8),
      GoldBtn(label: 'Process', small: true, onTap: () => onNavigate('requests')),
    ]),
  );
}

class _QuickBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickBtn(this.label, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: .08),
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: .25)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        padding: const EdgeInsets.symmetric(vertical: 12),
        elevation: 0,
      ),
      child: Text(label, style: AppText.dmSans(size: 13, weight: FontWeight.w600, color: color)),
    ),
  );
}

// ══════════════════════════════════════════════════════════════
// Official Clearance / Issue Document Screen
// ══════════════════════════════════════════════════════════════
class OfficialClearanceScreen extends StatefulWidget {
  const OfficialClearanceScreen({super.key});
  @override
  State<OfficialClearanceScreen> createState() => _OfficialClearanceScreenState();
}

class _OfficialClearanceScreenState extends State<OfficialClearanceScreen> {
  final _nameCtrl    = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  String _docType = 'Barangay Clearance';
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Left: Form
        Expanded(flex: 3, child: CardContainer(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const PageHeader(title: '📜 Issue Document', subtitle: 'Fill out the form to issue a clearance or certificate'),
            const SizedBox(height: 24),
            FormFieldGroup(label: 'Document Type', child: DropdownButtonFormField<String>(
              value: _docType, style: AppText.dmSans(size: 13), isDense: true,
              decoration: const InputDecoration(isDense: true),
              items: ['Barangay Clearance','Certificate of Residency','Certificate of Indigency','Business Permit Clearance','Certificate of Good Moral','Barangay ID']
                  .map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (v) => setState(() => _docType = v!),
            )),
            FormFieldGroup(label: "Resident's Full Name", child: TextFormField(controller: _nameCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true, hintText: 'Juan Dela Cruz'))),
            FormFieldGroup(label: 'Address / Purok', child: TextFormField(controller: _addressCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true, hintText: 'Purok 1, Barangay 123'))),
            FormFieldGroup(label: 'Purpose', child: TextFormField(controller: _purposeCtrl, style: AppText.dmSans(size: 13), maxLines: 2, decoration: const InputDecoration(isDense: true, hintText: 'Employment, Scholarship, Travel…'))),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              OutlineBtn(label: 'Clear Form', onTap: () { _nameCtrl.clear(); _addressCtrl.clear(); _purposeCtrl.clear(); }),
              const SizedBox(width: 12),
              GoldBtn(
                label: _saving ? 'Issuing…' : '📄 Issue Document',
                onTap: _saving ? null : _issueDocument,
              ),
            ]),
          ]),
        )),
        const SizedBox(width: 16),

        // Right: Preview + Recent
        Expanded(flex: 2, child: Column(children: [
          // Preview card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.navy, AppColors.navy3]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: AppColors.gold2.withValues(alpha: .2), borderRadius: BorderRadius.circular(10)),
                  child: const Center(child: Text('🏛️', style: TextStyle(fontSize: 20))),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Republic of the Philippines', style: AppText.dmSans(size: 9, color: Colors.white54)),
                  Text('BARANGAY 123', style: AppText.playfair(size: 13, color: Colors.white)),
                ]),
              ]),
              const SizedBox(height: 20),
              Container(height: 1, color: Colors.white.withValues(alpha: .12)),
              const SizedBox(height: 16),
              Text(_docType.toUpperCase(), style: AppText.playfair(size: 15, weight: FontWeight.w700, color: AppColors.gold3)),
              const SizedBox(height: 12),
              _previewField('Issued to:', _nameCtrl.text.isEmpty ? 'Resident Name' : _nameCtrl.text),
              _previewField('Address:', _addressCtrl.text.isEmpty ? 'Purok / Address' : _addressCtrl.text),
              _previewField('Purpose:', _purposeCtrl.text.isEmpty ? 'Purpose' : _purposeCtrl.text),
              _previewField('Date Issued:', fmtDate(DateTime.now())),
              const SizedBox(height: 16),
              Center(child: Text('THIS DOCUMENT IS COMPUTER GENERATED', style: AppText.dmSans(size: 8, color: Colors.white30))),
            ]),
          ),
          const SizedBox(height: 16),

          // Recently issued
          CardContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionHeader(title: '📋 Recently Issued'),
            const SizedBox(height: 12),
            StreamBuilder<List<RequestModel>>(
              stream: FirestoreService.watchAllRequests(),
              builder: (ctx, snap) {
                final items = (snap.data ?? []).where((r) => r.status == 'Released').take(4).toList();
                if (items.isEmpty) return const EmptyState(icon: '📋', message: 'None issued yet');
                return Column(children: items.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.residentName, style: AppText.dmSans(size: 12, weight: FontWeight.w600)),
                      Text(r.docType, style: AppText.dmSans(size: 11, color: AppColors.muted)),
                    ])),
                    Text(fmtDateShort(r.filedAt), style: AppText.dmSans(size: 11, color: AppColors.muted)),
                  ]),
                )).toList());
              },
            ),
          ])),
        ])),
      ]),
    );
  }

  Widget _previewField(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 80, child: Text(label, style: AppText.dmSans(size: 11, color: Colors.white54))),
      Expanded(child: Text(value, style: AppText.dmSans(size: 11, weight: FontWeight.w600, color: Colors.white))),
    ]),
  );

  Future<void> _issueDocument() async {
    if (_nameCtrl.text.isEmpty) {
      showToast(context, 'Please enter resident name', error: true);
      return;
    }
    setState(() => _saving = true);
    final req = RequestModel(
      id: '', refNum: 'REQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      residentId: '', residentName: _nameCtrl.text.trim(),
      docType: _docType, purpose: _purposeCtrl.text.trim(),
      filedAt: DateTime.now(), status: 'Released',
    );
    await FirestoreService.createRequest(req);
    if (mounted) {
      setState(() => _saving = false);
      showToast(context, 'Document issued successfully!');
      _nameCtrl.clear(); _addressCtrl.clear(); _purposeCtrl.clear();
    }
  }
}
