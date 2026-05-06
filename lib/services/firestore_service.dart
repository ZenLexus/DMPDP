import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/models.dart';

class FirestoreService {
  static final _db = FirebaseFirestore.instance;

  // ── Collections ──────────────────────────────────────────
  static CollectionReference get users        => _db.collection('users');
  static CollectionReference get requests     => _db.collection('requests');
  static CollectionReference get announcements => _db.collection('announcements');
  static CollectionReference get blotter      => _db.collection('blotter');
  static CollectionReference get disclosures  => _db.collection('disclosures');
  static CollectionReference get auditLogs    => _db.collection('audit_logs');

  // ── Users ────────────────────────────────────────────────
  static Stream<List<UserModel>> watchUsers() =>
      users.orderBy('createdAt', descending: true).snapshots().map(
        (s) => s.docs.map(UserModel.fromDoc).toList());

  static Future<UserModel?> getUser(String uid) async {
    final doc = await users.doc(uid).get();
    return doc.exists ? UserModel.fromDoc(doc) : null;
  }

  static Future<void> createUser(UserModel user) =>
      users.doc(user.uid).set(user.toMap());

  static Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      users.doc(uid).update({...data, 'updatedAt': FieldValue.serverTimestamp()});

  static Future<void> deleteUser(String uid) => users.doc(uid).delete();

  // ── Requests ─────────────────────────────────────────────
  static Stream<List<RequestModel>> watchAllRequests() =>
      requests.orderBy('filedAt', descending: true).snapshots().map(
        (s) => s.docs.map(RequestModel.fromDoc).toList());

  static Stream<List<RequestModel>> watchRequestsByResident(String residentId) =>
      requests
          .where('residentId', isEqualTo: residentId)
          .orderBy('filedAt', descending: true)
          .snapshots()
          .map((s) => s.docs.map(RequestModel.fromDoc).toList());

  static Stream<List<RequestModel>> watchPendingRequests() =>
      requests
          .where('status', whereIn: ['Pending', 'Processing'])
          .orderBy('filedAt', descending: true)
          .snapshots()
          .map((s) => s.docs.map(RequestModel.fromDoc).toList());

  static Future<String> createRequest(RequestModel req) async {
    final ref = await requests.add(req.toMap());
    return ref.id;
  }

  static Future<void> updateRequest(String id, String status, String remarks) =>
      requests.doc(id).update({
        'status': status,
        'remarks': remarks,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  // ── Announcements ────────────────────────────────────────
  static Stream<List<AnnouncementModel>> watchAnnouncements() =>
      announcements.orderBy('postedAt', descending: true).snapshots().map(
        (s) => s.docs.map(AnnouncementModel.fromDoc).toList());

  static Future<void> createAnnouncement(AnnouncementModel ann) =>
      announcements.add(ann.toMap());

  static Future<void> deleteAnnouncement(String id) =>
      announcements.doc(id).delete();

  // ── Blotter ───────────────────────────────────────────────
  static Stream<List<BlotterModel>> watchBlotter() =>
      blotter.orderBy('filedAt', descending: true).snapshots().map(
        (s) => s.docs.map(BlotterModel.fromDoc).toList());

  static Future<void> createBlotter(BlotterModel b) =>
      blotter.add(b.toMap());

  static Future<void> updateBlotterStatus(String id, String status) =>
      blotter.doc(id).update({'status': status, 'updatedAt': FieldValue.serverTimestamp()});

  // ── Disclosures ───────────────────────────────────────────
  static Stream<List<DisclosureModel>> watchDisclosures() =>
      disclosures.orderBy('uploadedAt', descending: true).snapshots().map(
        (s) => s.docs.map(DisclosureModel.fromDoc).toList());

  static Future<void> createDisclosure(DisclosureModel d) =>
      disclosures.add(d.toMap());

  static Future<void> incrementDownload(String id) =>
      disclosures.doc(id).update({'downloadCount': FieldValue.increment(1)});

  // ── Audit Logs ────────────────────────────────────────────
  static Stream<List<AuditLogModel>> watchAuditLogs() =>
      auditLogs.orderBy('timestamp', descending: true).limit(100).snapshots().map(
        (s) => s.docs.map(AuditLogModel.fromDoc).toList());

  static Future<void> logAction({
    required String action,
    required String performedBy,
    required String performedByRole,
    String targetId = '',
    required String module,
  }) =>
      auditLogs.add({
        'action': action,
        'performedBy': performedBy,
        'performedByRole': performedByRole,
        'targetId': targetId,
        'module': module,
        'timestamp': FieldValue.serverTimestamp(),
      });

  // ── Dashboard Aggregates ──────────────────────────────────
  static Future<Map<String, int>> getDashboardCounts() async {
    final results = await Future.wait([
      requests.where('status', isEqualTo: 'Pending').count().get(),
      requests.where('status', isEqualTo: 'Released').count().get(),
      users.where('role', isEqualTo: 'resident').count().get(),
      blotter.count().get(),
    ]);
    return {
      'pending': results[0].count ?? 0,
      'issued': results[1].count ?? 0,
      'residents': results[2].count ?? 0,
      'blotter': results[3].count ?? 0,
    };
  }

  // ── Seed sample data (call once to populate) ──────────────
  static Future<void> seedSampleData(String adminUid) async {
    final batch = _db.batch();
    final now = Timestamp.now();

    // Sample requests
    final reqData = [
      {'refNum':'REQ-001','residentName':'Maria Santos','docType':'Barangay Clearance','purpose':'Employment','status':'Pending'},
      {'refNum':'REQ-002','residentName':'Pedro Bautista','docType':'Cert. of Residency','purpose':'Scholarship','status':'Processing'},
      {'refNum':'REQ-003','residentName':'Ana Reyes','docType':'Cert. of Indigency','purpose':'Medical Aid','status':'Ready'},
      {'refNum':'REQ-004','residentName':'Jose Lim','docType':'Business Permit Clearance','purpose':'Business','status':'Released'},
      {'refNum':'REQ-005','residentName':'Rosa Garcia','docType':'Barangay Clearance','purpose':'Travel','status':'Rejected'},
    ];
    for (final r in reqData) {
      batch.set(requests.doc(), {...r, 'residentId': '', 'remarks': '', 'filedAt': now});
    }

    // Sample announcements
    final annData = [
      {'title':'🚨 Water Interruption Apr 24','category':'Emergency','message':'Water service will be interrupted in Purok 1-3 on April 24, 2026 from 8AM to 5PM for maintenance.','audience':'Purok 1','postedBy':adminUid},
      {'title':'📢 Quarterly Assembly Apr 28','category':'General','message':'All residents are invited to the Quarterly Barangay Assembly on April 28 at the covered court.','audience':'All Residents','postedBy':adminUid},
      {'title':'💉 Free Medical Mission Apr 25','category':'Health','message':'Free medical mission and laboratory services at the covered court on April 25, 2026.','audience':'All Residents','postedBy':adminUid},
    ];
    for (final a in annData) {
      batch.set(announcements.doc(), {...a, 'postedAt': now});
    }

    // Sample blotter
    final blotterData = [
      {'complainant':'Mang Andoy','incidentType':'Noise Complaint','location':'Purok 3','description':'Loud music past midnight.','status':'Pending'},
      {'complainant':'Aling Nena','incidentType':'Property Dispute','location':'Purok 1','description':'Fence encroachment dispute.','status':'Under Review'},
      {'complainant':'Lito M.','incidentType':'Domestic Incident','location':'Purok 5','description':'Disturbance reported.','status':'Resolved'},
    ];
    for (final b in blotterData) {
      batch.set(blotter.doc(), {...b, 'filedAt': now});
    }

    // Sample disclosures
    final discData = [
      {'title':'Annual Budget 2026','category':'Budget & Finance','fileUrl':'','fileSizeLabel':'PDF · 2.4 MB','downloadCount':142},
      {'title':'Q1 Financial Report 2026','category':'Budget & Finance','fileUrl':'','fileSizeLabel':'PDF · 1.8 MB','downloadCount':98},
      {'title':'Barangay Ordinance No. 2026-01','category':'Ordinances & Resolutions','fileUrl':'','fileSizeLabel':'PDF · 450 KB','downloadCount':61},
      {'title':'Officials List 2025–2028','category':'Officials & Attendance','fileUrl':'','fileSizeLabel':'PDF · 210 KB','downloadCount':215},
    ];
    for (final d in discData) {
      batch.set(disclosures.doc(), {...d, 'uploadedAt': now});
    }

    await batch.commit();
  }
}
