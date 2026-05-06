import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../services/firestore_service.dart';
import '../../../../services/auth_service.dart';
import '../../../../models/models.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/widgets.dart';

// ══════════════════════════════════════════════════════════════
// Resident Dashboard
// ══════════════════════════════════════════════════════════════
class ResidentDashboardScreen extends StatelessWidget {
  final void Function(String) onNavigate;
  const ResidentDashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Welcome hero
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.navy, AppColors.navy3]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Welcome back,', style: AppText.dmSans(size: 13, color: Colors.white60)),
              const SizedBox(height: 4),
              Text(user?.name ?? 'Resident', style: AppText.playfair(size: 22, color: Colors.white)),
              const SizedBox(height: 8),
              Text('${user?.purok ?? ''} · Barangay 123', style: AppText.dmSans(size: 12, color: Colors.white54)),
              const SizedBox(height: 18),
              Row(children: [
                GoldBtn(label: '📄 Request Document', onTap: () => onNavigate('services')),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () => onNavigate('myRequests'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white30),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('My Requests', style: AppText.dmSans(size: 13, color: Colors.white)),
                ),
              ]),
            ])),
            const SizedBox(width: 24),
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: AppColors.gold2.withValues(alpha: .2),
                shape: BoxShape.circle,
              ),
              child: Center(child: Text(
                user?.avatarInitials ?? '?',
                style: AppText.playfair(size: 36, weight: FontWeight.w700, color: Colors.white),
              )),
            ),
          ]),
        ),
        const SizedBox(height: 22),

        // Service shortcuts
        Text('Available Services', style: AppText.playfair(size: 15)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4, crossAxisSpacing: 12, mainAxisSpacing: 12,
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.7,
          children: [
            _ServiceCard('📋', 'Barangay Clearance', AppColors.navy, () => onNavigate('services')),
            _ServiceCard('🏠', 'Residency Cert.', AppColors.teal, () => onNavigate('services')),
            _ServiceCard('💙', 'Indigency Cert.', AppColors.sky, () => onNavigate('services')),
            _ServiceCard('🏢', 'Business Permit', AppColors.amber, () => onNavigate('services')),
          ],
        ),
        const SizedBox(height: 22),

        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // My recent requests
          Expanded(flex: 3, child: CardContainer(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SectionHeader(title: '📋 My Recent Requests', linkLabel: 'View All →', onLink: () => onNavigate('myRequests')),
              const SizedBox(height: 14),
              StreamBuilder<List<RequestModel>>(
                stream: user != null ? FirestoreService.watchRequestsByResident(user.uid) : const Stream.empty(),
                builder: (ctx, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  final items = snap.data!.take(4).toList();
                  if (items.isEmpty) return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(children: [
                      const EmptyState(icon: '📋', message: "You haven't made any requests yet"),
                      const SizedBox(height: 12),
                      GoldBtn(label: '+ Make a Request', small: true, onTap: () => onNavigate('services')),
                    ]),
                  );
                  return Column(children: items.map((r) => Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: .07), borderRadius: BorderRadius.circular(8)),
                        child: const Text('📄', style: TextStyle(fontSize: 18)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.docType, style: AppText.dmSans(size: 13, weight: FontWeight.w600)),
                        Text('Ref: ${r.refNum} · ${fmtDate(r.filedAt)}', style: AppText.dmSans(size: 11, color: AppColors.muted)),
                      ])),
                      StatusBadge.fromStatus(r.status),
                    ]),
                  )).toList());
                },
              ),
            ]),
          )),
          const SizedBox(width: 16),

          // Announcements sidebar
          Expanded(flex: 2, child: CardContainer(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SectionHeader(title: '📢 Announcements', linkLabel: 'View All →', onLink: () => onNavigate('announcements')),
              const SizedBox(height: 12),
              StreamBuilder<List<AnnouncementModel>>(
                stream: FirestoreService.watchAnnouncements(),
                builder: (ctx, snap) {
                  final items = (snap.data ?? []).take(4).toList();
                  if (items.isEmpty) return const EmptyState(icon: '📢', message: 'No announcements');
                  return Column(children: items.map((a) => AnnouncementTile(
                    title: a.title,
                    meta: '${a.category} · ${fmtDateShort(a.postedAt)}',
                    dotColor: a.dotColor,
                  )).toList());
                },
              ),
            ]),
          )),
        ]),
      ]),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String icon, label;
  final Color color;
  final VoidCallback onTap;
  const _ServiceCard(this.icon, this.label, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .2), width: 1.5),
      ),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(8)),
          child: Text(icon, style: const TextStyle(fontSize: 18))),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: color))),
      ]),
    ),
  );
}

// ══════════════════════════════════════════════════════════════
// Resident Services (Request Document Form)
// ══════════════════════════════════════════════════════════════
class ResidentServicesScreen extends StatefulWidget {
  const ResidentServicesScreen({super.key});
  @override
  State<ResidentServicesScreen> createState() => _ResidentServicesScreenState();
}

class _ResidentServicesScreenState extends State<ResidentServicesScreen> {
  String? _selectedDoc;
  final _purposeCtrl = TextEditingController();
  final _noteCtrl    = TextEditingController();
  bool _saving = false;

  final _docs = const [
    ('📋', 'Barangay Clearance', 'Required for employment, travel, etc.', 'PHP 50.00', '2-3 days'),
    ('🏠', 'Certificate of Residency', 'Proof of residence in the barangay', 'PHP 30.00', '1-2 days'),
    ('💙', 'Certificate of Indigency', 'For scholarship and financial assistance', 'Free', '1-2 days'),
    ('🏢', 'Business Permit Clearance', 'For business registration requirements', 'PHP 100.00', '3-5 days'),
    ('😊', 'Certificate of Good Moral', 'For school and employment requirements', 'PHP 30.00', '1-2 days'),
    ('🪪', 'Barangay ID', 'Official barangay identification card', 'PHP 50.00', '5-7 days'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const PageHeader(title: '📄 Request Documents', subtitle: 'Select a document and fill out the request form'),
        const SizedBox(height: 22),

        if (_selectedDoc == null) ...[
          Text('Choose a Document', style: AppText.playfair(size: 15)),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 3, crossAxisSpacing: 14, mainAxisSpacing: 14,
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 2.2,
            children: _docs.map((d) => _DocOptionCard(d.$1, d.$2, d.$3, d.$4, d.$5, () => setState(() => _selectedDoc = d.$2))).toList(),
          ),
        ] else ...[
          Row(children: [
            TextButton.icon(
              onPressed: () => setState(() => _selectedDoc = null),
              icon: const Icon(Icons.arrow_back_ios, size: 14, color: AppColors.muted),
              label: Text('Back to services', style: AppText.dmSans(size: 13, color: AppColors.muted)),
            ),
          ]),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 3, child: CardContainer(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_selectedDoc!, style: AppText.playfair(size: 16)),
                const SizedBox(height: 6),
                Text('Fill out the form below to submit your request.', style: AppText.dmSans(size: 13, color: AppColors.muted)),
                const Divider(height: 28),
                FormFieldGroup(label: 'Purpose', child: TextFormField(controller: _purposeCtrl, style: AppText.dmSans(size: 13), maxLines: 2, decoration: const InputDecoration(isDense: true, hintText: 'e.g. Employment, Scholarship, Travel'))),
                FormFieldGroup(label: 'Additional Notes (Optional)', child: TextFormField(controller: _noteCtrl, style: AppText.dmSans(size: 13), maxLines: 2, decoration: const InputDecoration(isDense: true))),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.sky.withValues(alpha: .07), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.sky.withValues(alpha: .2))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('📌 Requirements', style: AppText.dmSans(size: 12, weight: FontWeight.w700, color: AppColors.sky)),
                    const SizedBox(height: 8),
                    Text('• Valid government-issued ID\n• Completed request form\n• Barangay residence record', style: AppText.dmSans(size: 12, color: AppColors.ink)),
                  ]),
                ),
                const SizedBox(height: 18),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  OutlineBtn(label: 'Cancel', onTap: () => setState(() => _selectedDoc = null)),
                  const SizedBox(width: 12),
                  GoldBtn(
                    label: _saving ? 'Submitting…' : '📤 Submit Request',
                    onTap: _saving ? null : _submitRequest,
                  ),
                ]),
              ]),
            )),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: Column(children: [
              _InfoCard('⏱️', 'Processing Time', _docs.firstWhere((d) => d.$2 == _selectedDoc, orElse: () => _docs[0]).$5, AppColors.sky),
              const SizedBox(height: 12),
              _InfoCard('💰', 'Fee', _docs.firstWhere((d) => d.$2 == _selectedDoc, orElse: () => _docs[0]).$4, AppColors.gold2),
              const SizedBox(height: 12),
              CardContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('📍 How to Claim', style: AppText.playfair(size: 14)),
                const SizedBox(height: 10),
                Text('Once your document is ready, visit the Barangay Hall and present your valid ID and the reference number sent to your email.', style: AppText.dmSans(size: 12, color: AppColors.muted)),
              ])),
            ])),
          ]),
        ],
      ]),
    );
  }

  Widget _InfoCard(String icon, String label, String value, Color color) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: color.withValues(alpha: .07), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: .2), width: 1.5)),
    child: Row(children: [
      Text(icon, style: const TextStyle(fontSize: 24)),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppText.dmSans(size: 11, color: AppColors.muted)),
        Text(value, style: AppText.playfair(size: 15, weight: FontWeight.w700, color: color)),
      ]),
    ]),
  );

  Future<void> _submitRequest() async {
    if (_purposeCtrl.text.isEmpty) {
      showToast(context, 'Please state your purpose', error: true);
      return;
    }
    setState(() => _saving = true);
    final user = context.read<AppState>().currentUser;
    final req = RequestModel(
      id: '', refNum: 'REQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      residentId: user?.uid ?? '', residentName: user?.name ?? 'Resident',
      docType: _selectedDoc!, purpose: _purposeCtrl.text.trim(),
      filedAt: DateTime.now(), status: 'Pending',
    );
    await FirestoreService.createRequest(req);
    if (mounted) {
      setState(() { _saving = false; _selectedDoc = null; });
      _purposeCtrl.clear(); _noteCtrl.clear();
      showToast(context, 'Request submitted! You will be notified when it\'s ready.');
    }
  }
}

class _DocOptionCard extends StatelessWidget {
  final String icon, title, desc, fee, days;
  final VoidCallback onTap;
  const _DocOptionCard(this.icon, this.title, this.desc, this.fee, this.days, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: .07), borderRadius: BorderRadius.circular(10)),
          child: Text(icon, style: const TextStyle(fontSize: 22))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppText.dmSans(size: 13, weight: FontWeight.w600)),
          Text(desc, style: AppText.dmSans(size: 11, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Row(children: [
            Text(fee, style: AppText.dmSans(size: 11, weight: FontWeight.w600, color: AppColors.gold)),
            Text(' · $days', style: AppText.dmSans(size: 11, color: AppColors.muted)),
          ]),
        ])),
        const Icon(Icons.chevron_right, color: AppColors.muted, size: 18),
      ]),
    ),
  );
}

// ══════════════════════════════════════════════════════════════
// Resident My Requests
// ══════════════════════════════════════════════════════════════
class ResidentMyRequestsScreen extends StatelessWidget {
  const ResidentMyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const PageHeader(title: '📋 My Requests', subtitle: 'Track the status of your document requests'),
        const SizedBox(height: 22),
        StreamBuilder<List<RequestModel>>(
          stream: user != null ? FirestoreService.watchRequestsByResident(user.uid) : const Stream.empty(),
          builder: (ctx, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final items = snap.data!;
            if (items.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(48), child: EmptyState(icon: '📋', message: "You haven't submitted any requests yet")));
            return Column(children: items.map((r) => _ResidentRequestCard(r)).toList());
          },
        ),
      ]),
    );
  }
}

class _ResidentRequestCard extends StatelessWidget {
  final RequestModel r;
  const _ResidentRequestCard(this.r);
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: cardDecoration(),
    child: Row(children: [
      Container(
        width: 46, height: 46,
        decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: .08), borderRadius: BorderRadius.circular(12)),
        child: const Center(child: Text('📄', style: TextStyle(fontSize: 22))),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(r.docType, style: AppText.dmSans(size: 14, weight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text('Ref: ${r.refNum}  ·  Submitted ${fmtDate(r.filedAt)}', style: AppText.dmSans(size: 12, color: AppColors.muted)),
        if (r.remarks.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppColors.amber.withValues(alpha: .08), borderRadius: BorderRadius.circular(6)),
            child: Text('Note: ${r.remarks}', style: AppText.dmSans(size: 11, color: AppColors.amber)),
          ),
        ],
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        StatusBadge.fromStatus(r.status),
        const SizedBox(height: 6),
        if (r.status == 'Ready')
          Text('📍 Ready for pickup!', style: AppText.dmSans(size: 11, weight: FontWeight.w600, color: AppColors.green)),
      ]),
    ]),
  );
}
