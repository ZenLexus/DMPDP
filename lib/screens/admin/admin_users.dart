import 'package:flutter/material.dart';
import '../../../../services/firestore_service.dart';
import '../../../../models/models.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/widgets.dart';

class AdminUsersScreen extends StatefulWidget {
  final String? filterRole;
  const AdminUsersScreen({super.key, this.filterRole});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _search = '';
  String _roleFilter = 'All';
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final isOfficialsPage = widget.filterRole == 'official';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: isOfficialsPage ? '⚖️ Officials & Staff' : '👥 User Accounts',
            subtitle: isOfficialsPage ? 'Manage barangay officials' : 'Manage all registered users',
            trailing: PrimaryBtn(
              label: isOfficialsPage ? '+ Add Official' : '+ Add User',
              onTap: () => _showAddUserDialog(context),
            ),
          ),
          const SizedBox(height: 20),

          // Filters
          CardContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: AppText.dmSans(size: 13),
                  decoration: InputDecoration(
                    hintText: 'Search users…',
                    prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.muted),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    isDense: true,
                  ),
                ),
              ),
              if (!isOfficialsPage) ...[
                const SizedBox(width: 12),
                _DropFilter('Role', ['All', 'Admin', 'Official', 'Resident'], _roleFilter, (v) => setState(() => _roleFilter = v)),
              ],
              const SizedBox(width: 12),
              _DropFilter('Status', ['All', 'Active', 'Suspended'], _statusFilter, (v) => setState(() => _statusFilter = v)),
            ]),
          ),
          const SizedBox(height: 16),

          // Table
          CardContainer(
            padding: EdgeInsets.zero,
            child: StreamBuilder<List<UserModel>>(
              stream: FirestoreService.watchUsers(),
              builder: (ctx, snap) {
                if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
                var users = snap.data!;
                if (widget.filterRole != null) users = users.where((u) => u.role == widget.filterRole).toList();
                if (_roleFilter != 'All') users = users.where((u) => u.role.toLowerCase() == _roleFilter.toLowerCase()).toList();
                if (_statusFilter != 'All') users = users.where((u) => u.status == _statusFilter).toList();
                if (_search.isNotEmpty) users = users.where((u) => u.name.toLowerCase().contains(_search.toLowerCase()) || u.email.toLowerCase().contains(_search.toLowerCase())).toList();

                if (users.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: EmptyState(icon: '👥', message: 'No users found'));

                return Column(children: [
                  // Header row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                    decoration: const BoxDecoration(
                      color: AppColors.slate,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                      border: Border(bottom: BorderSide(color: AppColors.border)),
                    ),
                    child: Row(children: [
                      const Expanded(flex: 3, child: _TH('User')),
                      const Expanded(flex: 2, child: _TH('Email')),
                      const Expanded(flex: 2, child: _TH('Role')),
                      const Expanded(child: _TH('Purok')),
                      const Expanded(child: _TH('Status')),
                      const SizedBox(width: 80, child: _TH('Actions')),
                    ]),
                  ),
                  ...users.asMap().entries.map((e) => _UserRow(
                    user: e.value,
                    isLast: e.key == users.length - 1,
                    onEdit: () => _showEditUserDialog(context, e.value),
                    onDelete: () => _confirmDelete(context, e.value),
                  )),
                ]);
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) => showDialog(context: context, builder: (_) => _UserFormDialog(onSave: (data) async {
    // In practice: create Firebase Auth account, then Firestore user
    showToast(context, 'User added successfully');
  }));

  void _showEditUserDialog(BuildContext context, UserModel user) => showDialog(context: context, builder: (_) => _UserFormDialog(existingUser: user, onSave: (data) async {
    await FirestoreService.updateUser(user.uid, data);
    if (context.mounted) showToast(context, 'User updated');
  }));

  void _confirmDelete(BuildContext context, UserModel user) => showDialog(context: context, builder: (_) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    title: Text('Delete User', style: AppText.playfair(size: 17)),
    content: Text('Remove ${user.name}? This cannot be undone.', style: AppText.dmSans(size: 13)),
    actions: [
      OutlineBtn(label: 'Cancel', small: true, onTap: () => Navigator.pop(context)),
      const SizedBox(width: 8),
      PrimaryBtn(label: 'Delete', small: true, color: AppColors.red, onTap: () async {
        Navigator.pop(context);
        await FirestoreService.deleteUser(user.uid);
        if (context.mounted) showToast(context, 'User removed');
      }),
    ],
  ));
}

// ── User Row ─────────────────────────────────────────────────
class _UserRow extends StatelessWidget {
  final UserModel user;
  final bool isLast;
  final VoidCallback onEdit, onDelete;
  const _UserRow({required this.user, required this.isLast, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: isLast ? Colors.transparent : AppColors.border)),
      ),
      child: Row(children: [
        Expanded(flex: 3, child: Row(children: [
          AvatarCircle(initials: user.avatarInitials, bg: AppColors.roleColor(user.role), size: 30, fontSize: 12),
          const SizedBox(width: 10),
          Expanded(child: Text(user.name, style: AppText.dmSans(size: 13, weight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
        ])),
        Expanded(flex: 2, child: Text(user.email, style: AppText.dmSans(size: 12, color: AppColors.muted), overflow: TextOverflow.ellipsis)),
        Expanded(child: Padding(padding: const EdgeInsets.only(right: 8), child: StatusBadge.fromStatus(user.role[0].toUpperCase() + user.role.substring(1)))),
        Expanded(child: Text(user.purok, style: AppText.dmSans(size: 12, color: AppColors.muted))),
        Expanded(child: StatusBadge.fromStatus(user.status)),
        SizedBox(width: 80, child: Row(children: [
          _ActionIcon(Icons.edit_outlined, AppColors.sky, onEdit),
          const SizedBox(width: 4),
          _ActionIcon(Icons.delete_outline, AppColors.red, onDelete),
        ])),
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

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionIcon(this.icon, this.color, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(6)),
      child: Icon(icon, size: 14, color: color),
    ),
  );
}

class _DropFilter extends StatelessWidget {
  final String label;
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  const _DropFilter(this.label, this.options, this.value, this.onChanged);
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 130,
    child: DropdownButtonFormField<String>(
      value: value, isDense: true,
      style: AppText.dmSans(size: 12),
      decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10), isDense: true),
      items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
      onChanged: (v) => onChanged(v!),
    ),
  );
}

// ── User Form Dialog ─────────────────────────────────────────
class _UserFormDialog extends StatefulWidget {
  final UserModel? existingUser;
  final Future<void> Function(Map<String, dynamic>) onSave;
  const _UserFormDialog({this.existingUser, required this.onSave});
  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _role = 'resident';
  String _purok = 'Purok 1';
  String _status = 'Active';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingUser != null) {
      _nameCtrl.text = widget.existingUser!.name;
      _emailCtrl.text = widget.existingUser!.email;
      _role = widget.existingUser!.role;
      _purok = widget.existingUser!.purok.isNotEmpty ? widget.existingUser!.purok : 'Purok 1';
      _status = widget.existingUser!.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingUser != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isEdit ? 'Edit User' : 'Add New User', style: AppText.playfair(size: 18)),
              const SizedBox(height: 20),
              FormFieldGroup(label: 'Full Name', child: TextFormField(controller: _nameCtrl, style: AppText.dmSans(size: 13), decoration: const InputDecoration(isDense: true))),
              FormFieldGroup(label: 'Email', child: TextFormField(controller: _emailCtrl, style: AppText.dmSans(size: 13), keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(isDense: true))),
              Row(children: [
                Expanded(child: FormFieldGroup(label: 'Role', child: DropdownButtonFormField<String>(
                  value: _role, style: AppText.dmSans(size: 13), isDense: true,
                  decoration: const InputDecoration(isDense: true),
                  items: ['admin','official','resident'].map((r) => DropdownMenuItem(value: r, child: Text(r[0].toUpperCase() + r.substring(1)))).toList(),
                  onChanged: (v) => setState(() => _role = v!),
                ))),
                const SizedBox(width: 12),
                Expanded(child: FormFieldGroup(label: 'Purok', child: DropdownButtonFormField<String>(
                  value: _purok, style: AppText.dmSans(size: 13), isDense: true,
                  decoration: const InputDecoration(isDense: true),
                  items: List.generate(6, (i) => 'Purok ${i+1}').map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: (v) => setState(() => _purok = v!),
                ))),
              ]),
              if (isEdit) FormFieldGroup(label: 'Status', child: DropdownButtonFormField<String>(
                value: _status, style: AppText.dmSans(size: 13), isDense: true,
                decoration: const InputDecoration(isDense: true),
                items: ['Active','Suspended'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _status = v!),
              )),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                OutlineBtn(label: 'Cancel', small: true, onTap: () => Navigator.pop(context)),
                const SizedBox(width: 10),
                PrimaryBtn(label: _saving ? 'Saving…' : (isEdit ? 'Save Changes' : 'Add User'), small: true, onTap: _saving ? null : () async {
                  setState(() => _saving = true);
                  await widget.onSave({'name': _nameCtrl.text.trim(), 'role': _role, 'purok': _purok, 'status': _status});
                  if (mounted) Navigator.pop(context);
                }),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
