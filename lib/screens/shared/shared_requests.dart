import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../services/firestore_service.dart';
import '../../../../services/auth_service.dart';
import '../../../../models/models.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/widgets.dart';

// ══════════════════════════════════════════════════════════════
// Shared Requests Screen (Admin/Official view with full controls)
// ══════════════════════════════════════════════════════════════
class SharedRequestsScreen extends StatefulWidget {
  final String role;
  const SharedRequestsScreen({super.key, required this.role});
  @override
  State<SharedRequestsScreen> createState() => _SharedRequestsScreenState();
}

class _SharedRequestsScreenState extends State<SharedRequestsScreen> {
  String _statusFilter = 'All';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(
          title: '📋 Document Requests',
          subtitle: widget.role == 'admin' ? 'All barangay document requests' : 'Requests pending your action',
          trailing: widget.role != 'resident'
              ? PrimaryBtn(label: '+ Issue Document', onTap: () {})
              : null,
        ),
        const SizedBox(height: 20),

        // Filters
        CardContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Expanded(child: TextField(
              onChanged: (v) => setState(() => _search = v),
              style: AppText.dmSans(size: 13),
              decoration: const InputDecoration(hintText: 'Search by name, ref, doc type…', prefixIcon: Icon(Icons.search, size: 16, color: AppColors.muted), isDense: true),
            )),
            const SizedBox(width: 12),
            SizedBox(width: 150, child: DropdownButtonFormField<String>(
              value: _statusFilter, isDense: true, style: AppText.dmSans(size: 12),
              decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
              items: ['All','Pending','Processing','Ready','Released','Rejected']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _statusFilter = v!),
            )),
          ]),
        ),
        const SizedBox(height: 16),

        CardContainer(
          padding: EdgeInsets.zero,
          child: StreamBuilder<List<RequestModel>>(
            stream: FirestoreService.watchAllRequests(),
            builder: (ctx, snap) {
              if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
              var items = snap.data!;
              if (_statusFilter != 'All') items = items.where((r) => r.status == _statusFilter).toList();
              if (_search.isNotEmpty) items = items.where((r) =>
                r.residentName.toLowerCase().contains(_search.toLowerCase()) ||
                r.docType.toLowerCase().contains(_search.toLowerCase()) ||
                r.refNum.toLowerCase().contains(_search.toLowerCase())
              ).toList();

              if (items.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: EmptyState(icon: '📋', message: 'No requests found'));

              return Column(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                  decoration: const BoxDecoration(color: AppColors.slate, borderRadius: BorderRadius.vertical(top: Radius.circular(12)), border: Border(bottom: BorderSide(color: AppColors.border))),
                  child: const Row(children: [
                    Expanded(flex: 2, child: _TH('Ref #')),
                    Expanded(flex: 3, child: _TH('Resident')),
                    Expanded(flex: 3, child: _TH('Document')),
                    Expanded(flex: 2, child: _TH('Purpose')),
                    Expanded(child: _TH('Status')),
                    Expanded(child: _TH('Filed')),
                    SizedBox(width: 90, child: _TH('Actions')),
                  ]),
                ),
                ...items.asMap().entries.map((e) {
                  final r = e.value;
                  final isLast = e.key == items.length - 1;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: isLast ? Colors.transparent : AppColors.border))),
                    child: Row(children: [
                      Expanded(flex: 2, child: Text(r.refNum, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: AppColors.navy))),
                      Expanded(flex: 3, child: Row(children: [
                        AvatarCircle(initials: r.residentName.isNotEmpty ? r.residentName[0] : '?', bg: AppColors.navy3, size: 26, fontSize: 10),
                        const SizedBox(width: 8),
                        Expanded(child: Text(r.residentName, style: AppText.dmSans(size: 12), overflow: TextOverflow.ellipsis)),
                      ])),
                      Expanded(flex: 3, child: Text(r.docType, style: AppText.dmSans(size: 12), overflow: TextOverflow.ellipsis)),
                      Expanded(flex: 2, child: Text(r.purpose, style: AppText.dmSans(size: 11, color: AppColors.muted), overflow: TextOverflow.ellipsis)),
                      Expanded(child: StatusBadge.fromStatus(r.status)),
                      Expanded(child: Text(fmtDate(r.filedAt), style: AppText.dmSans(size: 11, color: AppColors.muted))),
                      SizedBox(width: 90, child: widget.role != 'resident'
                          ? _UpdateStatusBtn(r)
                          : Text('—', style: AppText.dmSans(size: 12, color: AppColors.muted))),
                    ]),
                  );
                }),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class _TH extends StatelessWidget {
  final String text;
  const _TH(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: AppText.dmSans(size: 11, weight: FontWeight.w700, color: AppColors.muted));
}

class _UpdateStatusBtn extends StatelessWidget {
  final RequestModel r;
  const _UpdateStatusBtn(this.r);
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    onSelected: (status) => showDialog(context: context, builder: (_) => _UpdateReqDialog(request: r, newStatus: status)),
    itemBuilder: (_) => ['Pending','Processing','Ready','Released','Rejected']
        .map((s) => PopupMenuItem(value: s, child: Row(children: [StatusBadge.fromStatus(s), const SizedBox(width: 6), Text(s, style: AppText.dmSans(size: 12))])))
        .toList(),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(6)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('Update', style: AppText.dmSans(size: 11, weight: FontWeight.w600)),
        const Icon(Icons.arrow_drop_down, size: 14),
      ]),
    ),
  );
}

class _UpdateReqDialog extends StatefulWidget {
  final RequestModel request;
  final String newStatus;
  const _UpdateReqDialog({required this.request, required this.newStatus});
  @override
  State<_UpdateReqDialog> createState() => _UpdateReqDialogState();
}
class _UpdateReqDialogState extends State<_UpdateReqDialog> {
  final _remarksCtrl = TextEditingController();
  bool _saving = false;
  @override
  Widget build(BuildContext context) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    title: Text('Update to "${widget.newStatus}"', style: AppText.playfair(size: 17)),
    content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Request: ${widget.request.docType}', style: AppText.dmSans(size: 13)),
      Text('Resident: ${widget.request.residentName}', style: AppText.dmSans(size: 12, color: AppColors.muted)),
      const SizedBox(height: 14),
      FormFieldGroup(label: 'Remarks (optional)', child: TextFormField(controller: _remarksCtrl, style: AppText.dmSans(size: 13), maxLines: 2, decoration: const InputDecoration(isDense: true))),
    ]),
    actions: [
      OutlineBtn(label: 'Cancel', small: true, onTap: () => Navigator.pop(context)),
      const SizedBox(width: 8),
      PrimaryBtn(label: _saving ? 'Saving…' : 'Confirm', small: true, onTap: _saving ? null : () async {
        setState(() => _saving = true);
        await FirestoreService.updateRequest(widget.request.id, widget.newStatus, _remarksCtrl.text);
        if (mounted) { Navigator.pop(context); showToast(context, 'Request status updated'); }
      }),
    ],
  );
}

// ══════════════════════════════════════════════════════════════
// Shared Announcements Screen
// ══════════════════════════════════════════════════════════════
class SharedAnnouncementsScreen extends StatefulWidget {
  final String role;
  final void Function(String) onNavigate;
  const SharedAnnouncementsScreen({super.key, required this.role, required this.onNavigate});
  @override
  State<SharedAnnouncementsScreen> createState() => _SharedAnnouncementsScreenState();
}

class _SharedAnnouncementsScreenState extends State<SharedAnnouncementsScreen> {
  String _catFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final canPost = widget.role != 'resident';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(
          title: '📢 Announcements',
          subtitle: 'Barangay news, events and notices',
          trailing: canPost ? PrimaryBtn(label: '+ Post Announcement', onTap: () => _showPostDialog(context)) : null,
        ),
        const SizedBox(height: 20),

        // Category filter tabs
        CardContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: ['All','General','Emergency','Event','Health','Regulatory'].map((c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _catFilter = c),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _catFilter == c ? AppColors.navy : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _catFilter == c ? AppColors.navy : AppColors.border),
                  ),
                  child: Text(c, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: _catFilter == c ? Colors.white : AppColors.muted)),
                ),
              ),
            )).toList()),
          ),
        ),
        const SizedBox(height: 16),

        StreamBuilder<List<AnnouncementModel>>(
          stream: FirestoreService.watchAnnouncements(),
          builder: (ctx, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            var items = snap.data!;
            if (_catFilter != 'All') items = items.where((a) => a.category == _catFilter).toList();
            if (items.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(48), child: EmptyState(icon: '📢', message: 'No announcements found')));
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 2.4),
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (ctx, i) => _AnnouncementCard(items[i], canDelete: canPost, onDelete: () async {
                await FirestoreService.deleteAnnouncement(items[i].id);
                if (context.mounted) showToast(context, 'Announcement deleted');
              }),
            );
          },
        ),
      ]),
    );
  }

  void _showPostDialog(BuildContext context) => showDialog(context: context, builder: (_) => _PostAnnouncementDialog(onSave: (ann) async {
    await FirestoreService.createAnnouncement(ann);
    if (context.mounted) showToast(context, 'Announcement posted!');
  }));
}

class _AnnouncementCard extends StatelessWidget {
  final AnnouncementModel a;
  final bool canDelete;
  final VoidCallback onDelete;
  const _AnnouncementCard(this.a, {required this.canDelete, required this.onDelete});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: cardDecoration(),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: a.dotColor, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(a.category, style: AppText.dmSans(size: 11, weight: FontWeight.w700, color: a.dotColor)),
        const Spacer(),
        Text(fmtDateShort(a.postedAt), style: AppText.dmSans(size: 11, color: AppColors.muted)),
        if (canDelete) ...[
          const SizedBox(width: 8),
          GestureDetector(onTap: onDelete, child: const Icon(Icons.delete_outline, size: 15, color: AppColors.muted)),
        ],
      ]),
      const SizedBox(height: 8),
      Text(a.title, style: AppText.dmSans(size: 13, weight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 6),
      Expanded(child: Text(a.message, style: AppText.dmSans(size: 12, color: AppColors.muted), maxLines: 3, overflow: TextOverflow.ellipsis)),
      const SizedBox(height: 8),
      Text('Audience: ${a.audience}', style: AppText.dmSans(size: 10, color: AppColors.muted)),
    ]),
  );
}

class _PostAnnouncementDialog extends StatefulWidget {
  final Future<void> Function(AnnouncementModel) onSave;
  const _PostAnnouncementDialog({required this.onSave});
  @override
  State<_PostAnnouncementDialog> createState() => _PostAnnouncementDialogState();
}
class _PostAnnouncementDialogState extends State<_PostAnnouncementDialog> {
  final _titleCtrl   = TextEditingController();
  final _messageCtrl = TextEditingController();
  String _category = 'General';
  String _audience = 'All Residents';
  bool _saving = false;

  @override
  Widget build(BuildContext context) => Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Post Announcement', style: AppText.playfair(size: 18)),
          const SizedBox(height: 20),
          FormFieldGroup(label: 'Title', child: TextFormField(controller: _titleCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true))),
          Row(children: [
            Expanded(child: FormFieldGroup(label: 'Category', child: DropdownButtonFormField<String>(
              value: _category, style: AppText.dmSans(size: 13), isDense: true, decoration: const InputDecoration(isDense: true),
              items: ['General','Emergency','Event','Health','Regulatory'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ))),
            const SizedBox(width: 12),
            Expanded(child: FormFieldGroup(label: 'Audience', child: DropdownButtonFormField<String>(
              value: _audience, style: AppText.dmSans(size: 13), isDense: true, decoration: const InputDecoration(isDense: true),
              items: ['All Residents','Purok 1','Purok 2','Purok 3','Purok 4','Purok 5','Purok 6'].map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
              onChanged: (v) => setState(() => _audience = v!),
            ))),
          ]),
          FormFieldGroup(label: 'Message', child: TextFormField(controller: _messageCtrl, style: AppText.dmSans(size: 13), maxLines: 4, decoration: const InputDecoration(isDense: true))),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            OutlineBtn(label: 'Cancel', small: true, onTap: () => Navigator.pop(context)),
            const SizedBox(width: 10),
            PrimaryBtn(label: _saving ? 'Posting…' : 'Post Now', small: true, onTap: _saving ? null : () async {
              if (_titleCtrl.text.isEmpty || _messageCtrl.text.isEmpty) return;
              setState(() => _saving = true);
              final user = context.read<AppState>().currentUser;
              await widget.onSave(AnnouncementModel(id: '', title: _titleCtrl.text.trim(), category: _category, message: _messageCtrl.text.trim(), audience: _audience, postedAt: DateTime.now(), postedBy: user?.name ?? 'Admin'));
              if (mounted) Navigator.pop(context);
            }),
          ]),
        ]),
      ),
    ),
  );
}

// ══════════════════════════════════════════════════════════════
// Shared Disclosure Screen
// ══════════════════════════════════════════════════════════════
class SharedDisclosureScreen extends StatefulWidget {
  final String role;
  const SharedDisclosureScreen({super.key, required this.role});
  @override
  State<SharedDisclosureScreen> createState() => _SharedDisclosureScreenState();
}

class _SharedDisclosureScreenState extends State<SharedDisclosureScreen> {
  String _catFilter = 'All';

  final _categories = const ['All','Budget & Finance','Ordinances & Resolutions','Officials & Attendance','Project Updates','Health & Social'];

  @override
  Widget build(BuildContext context) {
    final canUpload = widget.role != 'resident';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(
          title: '📂 Public Disclosure',
          subtitle: 'Official barangay documents and transparency reports',
          trailing: canUpload ? PrimaryBtn(label: '⬆ Upload Document', onTap: () => _showUploadDialog(context)) : null,
        ),
        const SizedBox(height: 20),

        // Category tabs
        CardContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: _categories.map((c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _catFilter = c),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _catFilter == c ? AppColors.navy : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _catFilter == c ? AppColors.navy : AppColors.border),
                  ),
                  child: Text(c, style: AppText.dmSans(size: 12, weight: FontWeight.w600, color: _catFilter == c ? Colors.white : AppColors.muted)),
                ),
              ),
            )).toList()),
          ),
        ),
        const SizedBox(height: 16),

        StreamBuilder<List<DisclosureModel>>(
          stream: FirestoreService.watchDisclosures(),
          builder: (ctx, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            var items = snap.data!;
            if (_catFilter != 'All') items = items.where((d) => d.category == _catFilter).toList();
            if (items.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(48), child: EmptyState(icon: '📂', message: 'No documents in this category')));
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 2.1),
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (ctx, i) => _DisclosureCard(items[i]),
            );
          },
        ),
      ]),
    );
  }

  void _showUploadDialog(BuildContext context) => showDialog(context: context, builder: (_) => _UploadDialog(onSave: (d) async {
    await FirestoreService.createDisclosure(d);
    if (context.mounted) showToast(context, 'Document uploaded');
  }));
}

class _DisclosureCard extends StatelessWidget {
  final DisclosureModel d;
  const _DisclosureCard(this.d);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: cardDecoration(),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(color: AppColors.red.withValues(alpha: .1), borderRadius: BorderRadius.circular(9)),
          child: const Center(child: Text('📄', style: TextStyle(fontSize: 18))),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(d.fileSizeLabel, style: AppText.dmSans(size: 10, color: AppColors.muted)),
          Text('${d.downloadCount} downloads', style: AppText.dmSans(size: 10, color: AppColors.muted)),
        ])),
      ]),
      const SizedBox(height: 10),
      Text(d.title, style: AppText.dmSans(size: 13, weight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 4),
      Text(d.category, style: AppText.dmSans(size: 11, color: AppColors.muted)),
      const Spacer(),
      Row(children: [
        Text(fmtDate(d.uploadedAt), style: AppText.dmSans(size: 10, color: AppColors.muted)),
        const Spacer(),
        GestureDetector(
          onTap: () => FirestoreService.incrementDownload(d.id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: .07), borderRadius: BorderRadius.circular(6)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.download, size: 12, color: AppColors.navy),
              const SizedBox(width: 4),
              Text('Download', style: AppText.dmSans(size: 10, weight: FontWeight.w600, color: AppColors.navy)),
            ]),
          ),
        ),
      ]),
    ]),
  );
}

class _UploadDialog extends StatefulWidget {
  final Future<void> Function(DisclosureModel) onSave;
  const _UploadDialog({required this.onSave});
  @override
  State<_UploadDialog> createState() => _UploadDialogState();
}
class _UploadDialogState extends State<_UploadDialog> {
  final _titleCtrl = TextEditingController();
  String _category = 'Budget & Finance';
  bool _saving = false;
  @override
  Widget build(BuildContext context) => Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Upload Document', style: AppText.playfair(size: 18)),
          const SizedBox(height: 20),
          FormFieldGroup(label: 'Document Title', child: TextFormField(controller: _titleCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true))),
          FormFieldGroup(label: 'Category', child: DropdownButtonFormField<String>(
            value: _category, style: AppText.dmSans(size: 13), isDense: true, decoration: const InputDecoration(isDense: true),
            items: ['Budget & Finance','Ordinances & Resolutions','Officials & Attendance','Project Updates','Health & Social']
                .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _category = v!),
          )),
          Container(
            width: double.infinity, padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.slate, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border, width: 2, style: BorderStyle.solid),
            ),
            child: Column(children: [
              const Text('📎', style: TextStyle(fontSize: 28)),
              const SizedBox(height: 8),
              Text('Drag & drop or click to upload', style: AppText.dmSans(size: 13, weight: FontWeight.w600)),
              Text('PDF, XLSX, DOCX up to 10MB', style: AppText.dmSans(size: 11, color: AppColors.muted)),
            ]),
          ),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            OutlineBtn(label: 'Cancel', small: true, onTap: () => Navigator.pop(context)),
            const SizedBox(width: 10),
            PrimaryBtn(label: _saving ? 'Uploading…' : 'Upload', small: true, onTap: _saving ? null : () async {
              if (_titleCtrl.text.isEmpty) return;
              setState(() => _saving = true);
              await widget.onSave(DisclosureModel(id: '', title: _titleCtrl.text.trim(), category: _category, fileUrl: '', fileSizeLabel: 'PDF · — KB', uploadedAt: DateTime.now()));
              if (mounted) Navigator.pop(context);
            }),
          ]),
        ]),
      ),
    ),
  );
}

// ══════════════════════════════════════════════════════════════
// Shared Profile Screen
// ══════════════════════════════════════════════════════════════
class SharedProfileScreen extends StatefulWidget {
  const SharedProfileScreen({super.key});
  @override
  State<SharedProfileScreen> createState() => _SharedProfileScreenState();
}

class _SharedProfileScreenState extends State<SharedProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _contactCtrl;
  late TextEditingController _addressCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().currentUser;
    _nameCtrl    = TextEditingController(text: user?.name ?? '');
    _emailCtrl   = TextEditingController(text: user?.email ?? '');
    _contactCtrl = TextEditingController(text: user?.contactNum ?? '');
    _addressCtrl = TextEditingController(text: user?.address ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    if (user == null) return const Center(child: CircularProgressIndicator());
    final roleColor = AppColors.roleColor(user.role);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Left: Avatar + info card
        SizedBox(width: 260, child: Column(children: [
          CardContainer(
            child: Column(children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [roleColor, roleColor.withValues(alpha: .7)]),
                  shape: BoxShape.circle,
                ),
                child: Center(child: Text(user.avatarInitials, style: AppText.playfair(size: 30, weight: FontWeight.w700, color: Colors.white))),
              ),
              const SizedBox(height: 14),
              Text(user.name, style: AppText.playfair(size: 16)),
              const SizedBox(height: 4),
              StatusBadge.fromStatus(user.role[0].toUpperCase() + user.role.substring(1)),
              const SizedBox(height: 12),
              _ProfileInfoRow('📧', user.email),
              _ProfileInfoRow('📍', user.purok.isEmpty ? '—' : user.purok),
              _ProfileInfoRow('📱', user.contactNum.isEmpty ? 'Not set' : user.contactNum),
              const SizedBox(height: 14),
              SizedBox(width: double.infinity, child: OutlineBtn(label: '🚪 Sign Out', onTap: () => context.read<AppState>().signOut())),
            ]),
          ),
        ])),
        const SizedBox(width: 20),

        // Right: Edit form
        Expanded(child: CardContainer(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const PageHeader(title: '✏️ Edit Profile', subtitle: 'Update your personal information'),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: FormFieldGroup(label: 'Full Name', child: TextFormField(controller: _nameCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true)))),
              const SizedBox(width: 14),
              Expanded(child: FormFieldGroup(label: 'Email', child: TextFormField(controller: _emailCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true)))),
            ]),
            Row(children: [
              Expanded(child: FormFieldGroup(label: 'Contact Number', child: TextFormField(controller: _contactCtrl, style: AppText.dmSans(size: 13), keyboardType: TextInputType.phone, decoration: const InputDecoration(isDense: true)))),
              const SizedBox(width: 14),
              Expanded(child: FormFieldGroup(label: 'Address', child: TextFormField(controller: _addressCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true)))),
            ]),
            const Divider(height: 28),
            Text('🔐 Change Password', style: AppText.playfair(size: 14)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: FormFieldGroup(label: 'Current Password', child: TextFormField(obscureText: true, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true)))),
              const SizedBox(width: 14),
              Expanded(child: FormFieldGroup(label: 'New Password', child: TextFormField(obscureText: true, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true)))),
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              OutlineBtn(label: 'Discard Changes'),
              const SizedBox(width: 12),
              PrimaryBtn(label: _saving ? 'Saving…' : '💾 Save Changes', onTap: _saving ? null : () async {
                setState(() => _saving = true);
                await FirestoreService.updateUser(user.uid, {
                  'name': _nameCtrl.text.trim(),
                  'contactNum': _contactCtrl.text.trim(),
                  'address': _addressCtrl.text.trim(),
                });
                if (mounted) { setState(() => _saving = false); showToast(context, 'Profile updated!'); }
              }),
            ]),
          ]),
        )),
      ]),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final String icon, value;
  const _ProfileInfoRow(this.icon, this.value);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Text(icon, style: const TextStyle(fontSize: 14)),
      const SizedBox(width: 8),
      Expanded(child: Text(value, style: AppText.dmSans(size: 12, color: AppColors.muted), overflow: TextOverflow.ellipsis)),
    ]),
  );
}
