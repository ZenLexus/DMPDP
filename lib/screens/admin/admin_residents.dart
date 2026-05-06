import 'package:flutter/material.dart';
import '../../../../services/firestore_service.dart';
import '../../../../models/models.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/widgets.dart';

// ══════════════════════════════════════════════════════════════
// Residents Screen
// ══════════════════════════════════════════════════════════════
class AdminResidentsScreen extends StatefulWidget {
  const AdminResidentsScreen({super.key});
  @override
  State<AdminResidentsScreen> createState() => _AdminResidentsScreenState();
}

class _AdminResidentsScreenState extends State<AdminResidentsScreen> {
  String _search = '';
  String _purokFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: '🏘️ Resident Registry',
            subtitle: 'All registered barangay residents',
            trailing: PrimaryBtn(label: '+ Register Resident', onTap: () => _showRegisterDialog(context)),
          ),
          const SizedBox(height: 20),
          CardContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Expanded(child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: AppText.dmSans(size: 13),
                decoration: const InputDecoration(hintText: 'Search residents…', prefixIcon: Icon(Icons.search, size: 16, color: AppColors.muted), isDense: true),
              )),
              const SizedBox(width: 12),
              SizedBox(width: 140, child: DropdownButtonFormField<String>(
                value: _purokFilter, isDense: true,
                style: AppText.dmSans(size: 12),
                decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                items: ['All', 'Purok 1', 'Purok 2', 'Purok 3', 'Purok 4', 'Purok 5', 'Purok 6']
                    .map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                onChanged: (v) => setState(() => _purokFilter = v!),
              )),
            ]),
          ),
          const SizedBox(height: 16),
          CardContainer(
            padding: EdgeInsets.zero,
            child: StreamBuilder<List<UserModel>>(
              stream: FirestoreService.watchUsers(),
              builder: (ctx, snap) {
                if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
                var users = snap.data!.where((u) => u.role == 'resident').toList();
                if (_purokFilter != 'All') users = users.where((u) => u.purok == _purokFilter).toList();
                if (_search.isNotEmpty) users = users.where((u) => u.name.toLowerCase().contains(_search.toLowerCase())).toList();

                if (users.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: EmptyState(icon: '🏘️', message: 'No residents found'));

                return Column(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                    decoration: const BoxDecoration(color: AppColors.slate, borderRadius: BorderRadius.vertical(top: Radius.circular(12)), border: Border(bottom: BorderSide(color: AppColors.border))),
                    child: const Row(children: [
                      Expanded(flex: 3, child: _TH('Name')),
                      Expanded(flex: 2, child: _TH('Contact')),
                      Expanded(flex: 2, child: _TH('Address')),
                      Expanded(child: _TH('Purok')),
                      Expanded(child: _TH('Status')),
                    ]),
                  ),
                  ...users.asMap().entries.map((e) {
                    final u = e.value;
                    final isLast = e.key == users.length - 1;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: isLast ? Colors.transparent : AppColors.border))),
                      child: Row(children: [
                        Expanded(flex: 3, child: Row(children: [
                          AvatarCircle(initials: u.avatarInitials, bg: AppColors.green, size: 28, fontSize: 11),
                          const SizedBox(width: 10),
                          Expanded(child: Text(u.name, style: AppText.dmSans(size: 13, weight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                        ])),
                        Expanded(flex: 2, child: Text(u.contactNum.isEmpty ? '—' : u.contactNum, style: AppText.dmSans(size: 12, color: AppColors.muted))),
                        Expanded(flex: 2, child: Text(u.address.isEmpty ? '—' : u.address, style: AppText.dmSans(size: 12, color: AppColors.muted), overflow: TextOverflow.ellipsis)),
                        Expanded(child: Text(u.purok, style: AppText.dmSans(size: 12))),
                        Expanded(child: StatusBadge.fromStatus(u.status)),
                      ]),
                    );
                  }),
                ]);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showRegisterDialog(BuildContext ctx) => showDialog(context: ctx, builder: (_) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    title: Text('Register Resident', style: AppText.playfair(size: 17)),
    content: Text('Direct registration form — in production, use the resident self-registration flow.', style: AppText.dmSans(size: 13)),
    actions: [OutlineBtn(label: 'Close', small: true, onTap: () => Navigator.pop(ctx))],
  ));
}

// ══════════════════════════════════════════════════════════════
// Blotter Screen
// ══════════════════════════════════════════════════════════════
class AdminBlotterScreen extends StatefulWidget {
  const AdminBlotterScreen({super.key});
  @override
  State<AdminBlotterScreen> createState() => _AdminBlotterScreenState();
}

class _AdminBlotterScreenState extends State<AdminBlotterScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: '🚨 Blotter Records',
            subtitle: 'Incident reports and case management',
            trailing: PrimaryBtn(label: '+ File Blotter', onTap: () => _showBlotterForm(context)),
          ),
          const SizedBox(height: 22),
          CardContainer(
            padding: EdgeInsets.zero,
            child: StreamBuilder<List<BlotterModel>>(
              stream: FirestoreService.watchBlotter(),
              builder: (ctx, snap) {
                if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
                final items = snap.data!;
                if (items.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: EmptyState(icon: '🚨', message: 'No blotter records'));
                return Column(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                    decoration: const BoxDecoration(color: AppColors.slate, borderRadius: BorderRadius.vertical(top: Radius.circular(12)), border: Border(bottom: BorderSide(color: AppColors.border))),
                    child: const Row(children: [
                      Expanded(flex: 2, child: _TH('Complainant')),
                      Expanded(flex: 2, child: _TH('Type')),
                      Expanded(flex: 2, child: _TH('Location')),
                      Expanded(child: _TH('Status')),
                      Expanded(child: _TH('Filed')),
                      SizedBox(width: 72, child: _TH('Action')),
                    ]),
                  ),
                  ...items.asMap().entries.map((e) {
                    final b = e.value;
                    final isLast = e.key == items.length - 1;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: isLast ? Colors.transparent : AppColors.border))),
                      child: Row(children: [
                        Expanded(flex: 2, child: Text(b.complainant, style: AppText.dmSans(size: 13, weight: FontWeight.w600))),
                        Expanded(flex: 2, child: Text(b.incidentType, style: AppText.dmSans(size: 12))),
                        Expanded(flex: 2, child: Text(b.location, style: AppText.dmSans(size: 12, color: AppColors.muted))),
                        Expanded(child: StatusBadge.fromStatus(b.status)),
                        Expanded(child: Text(fmtDate(b.filedAt), style: AppText.dmSans(size: 11, color: AppColors.muted))),
                        SizedBox(width: 72, child: _StatusDropBtn(b)),
                      ]),
                    );
                  }),
                ]);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showBlotterForm(BuildContext context) => showDialog(context: context, builder: (_) => _BlotterFormDialog(onSave: (b) async {
    await FirestoreService.createBlotter(b);
    if (context.mounted) showToast(context, 'Blotter filed successfully');
  }));
}

class _StatusDropBtn extends StatelessWidget {
  final BlotterModel blotter;
  const _StatusDropBtn(this.blotter);
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    onSelected: (status) => FirestoreService.updateBlotterStatus(blotter.id, status),
    itemBuilder: (_) => ['Pending','Under Review','Resolved'].map((s) => PopupMenuItem(value: s, child: Text(s, style: AppText.dmSans(size: 12)))).toList(),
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

class _BlotterFormDialog extends StatefulWidget {
  final Future<void> Function(BlotterModel) onSave;
  const _BlotterFormDialog({required this.onSave});
  @override
  State<_BlotterFormDialog> createState() => _BlotterFormDialogState();
}

class _BlotterFormDialogState extends State<_BlotterFormDialog> {
  final _complainantCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _incidentType = 'Noise Complaint';
  bool _saving = false;

  @override
  Widget build(BuildContext context) => Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('File Blotter Report', style: AppText.playfair(size: 18)),
          const SizedBox(height: 20),
          FormFieldGroup(label: 'Complainant', child: TextFormField(controller: _complainantCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true))),
          FormFieldGroup(label: 'Incident Type', child: DropdownButtonFormField<String>(
            value: _incidentType, style: AppText.dmSans(size: 13), isDense: true,
            decoration: const InputDecoration(isDense: true),
            items: ['Noise Complaint','Property Dispute','Domestic Incident','Theft','Assault','Others']
                .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
            onChanged: (v) => setState(() => _incidentType = v!),
          )),
          const SizedBox(height: 14),
          FormFieldGroup(label: 'Location', child: TextFormField(controller: _locationCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true))),
          FormFieldGroup(label: 'Description', child: TextFormField(controller: _descCtrl, style: AppText.dmSans(size: 13), maxLines: 3, decoration: const InputDecoration(isDense: true))),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            OutlineBtn(label: 'Cancel', small: true, onTap: () => Navigator.pop(context)),
            const SizedBox(width: 10),
            PrimaryBtn(label: _saving ? 'Filing…' : 'File Report', small: true, color: AppColors.red, onTap: _saving ? null : () async {
              setState(() => _saving = true);
              await widget.onSave(BlotterModel(id: '', complainant: _complainantCtrl.text.trim(), incidentType: _incidentType, location: _locationCtrl.text.trim(), description: _descCtrl.text.trim(), status: 'Pending', filedAt: DateTime.now()));
              if (mounted) Navigator.pop(context);
            }),
          ]),
        ]),
      ),
    ),
  );
}

// ══════════════════════════════════════════════════════════════
// Settings Screen
// ══════════════════════════════════════════════════════════════
class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const PageHeader(title: '⚙️ System Settings', subtitle: 'Configure barangay portal settings'),
        const SizedBox(height: 24),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _SettingsSection('🏛️ Barangay Information', [
            _SettingField('Barangay Name', 'Barangay 123'),
            _SettingField('District', 'District 4'),
            _SettingField('City / Municipality', 'Quezon City'),
            _SettingField('Province', 'Metro Manila'),
            _SettingField('Contact Number', '+63 2 8XXX XXXX'),
            _SettingField('Email Address', 'barangay123@qc.gov.ph'),
          ])),
          const SizedBox(width: 16),
          Expanded(child: Column(children: [
            _SettingsSection('📄 Document Settings', [
              _SettingField('Clearance Processing Days', '2–3 working days'),
              _SettingField('Certificate Fee', 'PHP 50.00'),
              _SettingField('Official Receipt Prefix', 'OR-2026-'),
            ]),
            const SizedBox(height: 16),
            _SettingsSection('🔔 Notification Settings', [
              _SwitchSetting('Email Notifications', true),
              _SwitchSetting('SMS Alerts for Status Updates', false),
              _SwitchSetting('Announcement Push Notifications', true),
            ]),
          ])),
        ]),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          OutlineBtn(label: 'Reset to Defaults'),
          const SizedBox(width: 12),
          PrimaryBtn(label: '💾 Save Settings', onTap: () => showToast(context, 'Settings saved')),
        ]),
      ]),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsSection(this.title, this.children);
  @override
  Widget build(BuildContext context) => CardContainer(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: AppText.playfair(size: 14)),
      const SizedBox(height: 16),
      ...children,
    ]),
  );
}

class _SettingField extends StatelessWidget {
  final String label, value;
  const _SettingField(this.label, this.value);
  @override
  Widget build(BuildContext context) => FormFieldGroup(
    label: label,
    child: TextFormField(initialValue: value, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true)),
  );
}

class _SwitchSetting extends StatefulWidget {
  final String label;
  final bool initial;
  const _SwitchSetting(this.label, this.initial);
  @override
  State<_SwitchSetting> createState() => _SwitchSettingState();
}
class _SwitchSettingState extends State<_SwitchSetting> {
  late bool _val;
  @override void initState() { super.initState(); _val = widget.initial; }
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Expanded(child: Text(widget.label, style: AppText.dmSans(size: 13))),
      Switch(value: _val, onChanged: (v) => setState(() => _val = v), activeColor: AppColors.navy),
    ]),
  );
}

// ══════════════════════════════════════════════════════════════
// Audit Logs Screen
// ══════════════════════════════════════════════════════════════
class AdminLogsScreen extends StatelessWidget {
  const AdminLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PageHeader(
          title: '🗒️ Audit Logs',
          subtitle: 'All system activity history',
          trailing: OutlineBtn(label: '⬇ Export', small: true),
        ),
        const SizedBox(height: 20),
        CardContainer(
          padding: EdgeInsets.zero,
          child: StreamBuilder<List<AuditLogModel>>(
            stream: FirestoreService.watchAuditLogs(),
            builder: (ctx, snap) {
              if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
              final logs = snap.data!;
              if (logs.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: EmptyState(icon: '🗒️', message: 'No activity logged yet'));
              return Column(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                  decoration: const BoxDecoration(color: AppColors.slate, borderRadius: BorderRadius.vertical(top: Radius.circular(12)), border: Border(bottom: BorderSide(color: AppColors.border))),
                  child: const Row(children: [
                    Expanded(flex: 3, child: _TH('Action')),
                    Expanded(flex: 2, child: _TH('Performed By')),
                    Expanded(child: _TH('Role')),
                    Expanded(child: _TH('Module')),
                    Expanded(child: _TH('Timestamp')),
                  ]),
                ),
                ...logs.asMap().entries.map((e) {
                  final l = e.value;
                  final isLast = e.key == logs.length - 1;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: isLast ? Colors.transparent : AppColors.border))),
                    child: Row(children: [
                      Expanded(flex: 3, child: Text(l.action, style: AppText.dmSans(size: 12))),
                      Expanded(flex: 2, child: Text(l.performedBy, style: AppText.dmSans(size: 12, weight: FontWeight.w600))),
                      Expanded(child: StatusBadge.fromStatus(l.performedByRole[0].toUpperCase() + l.performedByRole.substring(1))),
                      Expanded(child: Text(l.module, style: AppText.dmSans(size: 12, color: AppColors.muted))),
                      Expanded(child: Text(fmtDate(l.timestamp), style: AppText.dmSans(size: 11, color: AppColors.muted))),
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
